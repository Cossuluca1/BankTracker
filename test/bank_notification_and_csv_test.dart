import 'package:flutter_test/flutter_test.dart';
import 'package:spese_app/models/merchant_rule.dart';
import 'package:spese_app/models/recurring_expense.dart';
import 'package:spese_app/services/bank_notification_parser.dart';
import 'package:spese_app/services/import_export_service.dart';

void main() {
  group('Universal BankNotificationParser', () {
    test('parses BPER card expense notification and sends unknown merchant to Inbox', () {
      final parsed = BankNotificationParser.parse(
        packageName: 'it.bper.smartbanking',
        appName: 'BPER',
        title: 'BPER Banca',
        body: 'Pagamento autorizzato di € 24,90 presso CONAD SUPERSTORE con carta ****1234',
        receivedAt: DateTime(2026, 11, 12, 18, 30),
        rules: const [],
        activeRecurring: const [],
        paidRecurringIdsThisMonth: const {},
      );

      expect(parsed, isNotNull);
      expect(parsed!.amount, closeTo(24.90, 0.001));
      expect(parsed.isExpense, isTrue);
      expect(parsed.merchant, 'Conad Superstore');
      expect(parsed.suggestedCategoryId, 'spesa');
      expect(parsed.sourceApp, 'BPER Banca');
      expect(parsed.shouldAutoSave, isFalse); // unknown -> Inbox
    });

    test('auto-saves when a learned MerchantRule matches', () {
      final rule = MerchantRule(
        id: 'mr1',
        merchantPattern: 'conad',
        displayName: 'Conad',
        categoryId: 'spesa',
        autoSave: true,
      );

      final parsed = BankNotificationParser.parse(
        packageName: 'com.google.android.apps.walletnfcrel',
        appName: 'Wallet',
        title: 'Conad',
        body: 'Hai pagato 32,40 € con Mastercard',
        receivedAt: DateTime(2026, 11, 14, 12, 0),
        rules: [rule],
        activeRecurring: const [],
        paidRecurringIdsThisMonth: const {},
      );

      expect(parsed, isNotNull);
      expect(parsed!.amount, closeTo(32.40, 0.001));
      expect(parsed.merchant, 'Conad');
      expect(parsed.suggestedCategoryId, 'spesa');
      expect(parsed.shouldAutoSave, isTrue);
    });

    test('parses incoming wire transfer from any bank as income', () {
      final parsed = BankNotificationParser.parse(
        packageName: 'com.latuabancaperandroid',
        appName: 'Intesa',
        title: 'Intesa Sanpaolo',
        body: 'Bonifico ricevuto di +1.950,00 EUR da Azienda SRL',
        receivedAt: DateTime(2026, 11, 27, 9, 0),
        rules: const [],
        activeRecurring: const [],
        paidRecurringIdsThisMonth: const {},
      );

      expect(parsed, isNotNull);
      expect(parsed!.isExpense, isFalse);
      expect(parsed.amount, closeTo(1950.0, 0.01));
      expect(parsed.sourceApp, 'Intesa Sanpaolo');
    });

    test('filters out OTP and security notifications', () {
      final parsed = BankNotificationParser.parse(
        packageName: 'it.bper.smartbanking',
        appName: 'BPER',
        title: 'Codice OTP',
        body: 'Usa il codice di sicurezza 482910 per autorizzare € 50,00',
        receivedAt: DateTime(2026, 11, 12),
        rules: const [],
        activeRecurring: const [],
        paidRecurringIdsThisMonth: const {},
      );

      expect(parsed, isNull);
    });

    test('deduplicates and auto-links matching active recurring expense', () {
      final netflix = RecurringExpense(
        id: 'rec_netflix',
        title: 'Netflix',
        merchantPattern: 'netflix',
        amount: 12.99,
        categoryId: 'abbonamenti',
        dayOfMonth: 27,
      );

      final parsed = BankNotificationParser.parse(
        packageName: 'com.revolut.revolut',
        appName: 'Revolut',
        title: 'Netflix.com',
        body: 'Hai speso €12,99 presso Netflix.com',
        receivedAt: DateTime(2026, 11, 27, 8, 10),
        rules: const [],
        activeRecurring: [netflix],
        paidRecurringIdsThisMonth: const {},
      );

      expect(parsed, isNotNull);
      expect(parsed!.matchedRecurringId, 'rec_netflix');
      expect(parsed.shouldAutoSave, isTrue);
      expect(parsed.suggestedCategoryId, 'abbonamenti');
    });
  });

  group('ImportExportService CSV & JSON', () {
    test('parses Italian bank CSV with preamble rows and prevents duplicates', () {
      const sampleCsv = '''
Estratto Conto Bancario
IBAN;IT60X0542811101000000123456
Data Operazione;Data Valuta;Descrizione;Importo
01/11/2026;01/11/2026;Stipendio Mensile;+2.100,00
03/11/2026;03/11/2026;POS CONAD SUPERSTORE;-45,80
03/11/2026;03/11/2026;POS CONAD SUPERSTORE;-45,80
''';

      final preview = ImportExportService.parseBankCsv(
        csvContent: sampleCsv,
        existingHashes: const {},
        rules: const [],
      );

      expect(preview.newTransactions.length, 2);
      expect(preview.duplicateCount, 1);

      final income = preview.newTransactions.firstWhere((t) => t.isIncome);
      final expense = preview.newTransactions.firstWhere((t) => t.isExpense);
      expect(income.amount, closeTo(2100.0, 0.01));
      expect(expense.amount, closeTo(45.80, 0.01));
      expect(expense.categoryId, 'spesa');

      // Re-importing with existing hashes skips all
      final existing = preview.newTransactions
          .map((t) => t.externalHash!)
          .toSet();
      final second = ImportExportService.parseBankCsv(
        csvContent: sampleCsv,
        existingHashes: existing,
        rules: const [],
      );
      expect(second.newTransactions, isEmpty);
      expect(second.duplicateCount, 3);
    });

    test('parses split Dare / Avere CSV columns', () {
      const csv = '''
Data;Causale;Dare;Avere
10/11/2026;Ristorante Pizzeria;35,50;
12/11/2026;Rimborso Spese;;50,00
''';
      final preview = ImportExportService.parseBankCsv(
        csvContent: csv,
        existingHashes: const {},
        rules: const [],
      );
      expect(preview.newTransactions.length, 2);
      expect(preview.newTransactions[0].isExpense, isTrue);
      expect(preview.newTransactions[0].amount, closeTo(35.50, 0.01));
      expect(preview.newTransactions[1].isIncome, isTrue);
      expect(preview.newTransactions[1].amount, closeTo(50.0, 0.01));
    });
  });
}

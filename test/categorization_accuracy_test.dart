import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:spese_app/l10n/generated/app_localizations.dart';
import 'package:spese_app/models/merchant_rule.dart';
import 'package:spese_app/models/recurring_expense.dart';
import 'package:spese_app/models/transaction_item.dart';
import 'package:spese_app/providers/bank_tracker_provider.dart';
import 'package:spese_app/screens/add_transaction_screen.dart';
import 'package:spese_app/services/bank_notification_parser.dart';
import 'package:spese_app/services/database_helper.dart';
import 'package:spese_app/services/import_export_service.dart';
import 'package:spese_app/services/native_bridge_service.dart';
import 'package:spese_app/services/notification_service.dart';
import 'package:spese_app/services/reminder_planner.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _NoopDeliveryAdapter implements NotificationDeliveryAdapter {
  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> schedule(ScheduledReminder reminder) async {}
}

void main() {
  group('Seam 1: BankNotificationParser categorization accuracy', () {
    test('guessCategory uses word boundaries and avoids substring false positives', () {
      // "ip " must NOT match "vip " or "trip " or "clip "
      expect(
        BankNotificationParser.guessCategory('vip lounge milano', isExpense: true),
        'altro',
      );
      expect(
        BankNotificationParser.guessCategory('trip advisor tour', isExpense: true),
        'altro',
      );
      // "luce" must NOT match inside unrelated surname/brand like "studio de luce" -> actually "de luce" has "luce" as a word,
      // while "gluce" / "reluce" should not match; "pam" must not match "spam shop"
      expect(
        BankNotificationParser.guessCategory('spam store', isExpense: true),
        'altro',
      );
      expect(
        BankNotificationParser.guessCategory('barber shop roma', isExpense: true),
        'altro',
      );
      expect(
        BankNotificationParser.guessCategory('timeless watches', isExpense: true),
        'altro',
      );

      // Genuine word matches must still resolve accurately
      expect(
        BankNotificationParser.guessCategory('stazione ip milano', isExpense: true),
        'trasporti',
      );
      expect(
        BankNotificationParser.guessCategory('bar centrale', isExpense: true),
        'ristoranti',
      );
      expect(
        BankNotificationParser.guessCategory('pam local', isExpense: true),
        'spesa',
      );
      expect(
        BankNotificationParser.guessCategory('ricarica tim', isExpense: true),
        'utenze',
      );
    });

    test('parse falls back to notification body hints when merchant extraction is generic', () {
      // Notification without standard prepositions -> merchant falls back to "Pagamento BPER Banca",
      // yet body explicitly mentions "CONAD".
      final parsed = BankNotificationParser.parse(
        packageName: 'it.gruppobper.ams.android.bper',
        appName: 'BPER Banca',
        title: 'BPER Banca',
        body: 'Autorizzazione carta ****1234: 28,50 EUR - CONAD CITY',
        receivedAt: DateTime(2026, 12, 4, 10, 0),
        rules: const [],
        activeRecurring: const [],
        paidRecurringIdsThisMonth: const {},
      );

      expect(parsed, isNotNull);
      expect(parsed!.suggestedCategoryId, 'spesa');
    });

    test('prefers the most specific same-direction MerchantRule with word boundaries and cleans POS prefixes', () {
      final rules = [
        MerchantRule(
          id: 'r-short',
          merchantPattern: 'bar',
          displayName: 'Bar Generico',
          categoryId: 'ristoranti',
          isExpense: true,
        ),
        MerchantRule(
          id: 'r-specific',
          merchantPattern: 'bar rossi',
          displayName: 'Bar Rossi',
          categoryId: 'spesa',
          isExpense: true,
        ),
        MerchantRule(
          id: 'r-amazon-exp',
          merchantPattern: 'amazon',
          displayName: 'Amazon',
          categoryId: 'shopping',
          isExpense: true,
        ),
      ];

      // 1. "SUMUP *BAR ROSSI 042" cleans prefix/branch number and picks the MORE SPECIFIC rule "bar rossi"
      final posParsed = BankNotificationParser.parse(
        packageName: 'it.gruppobper.ams.android.bper',
        appName: 'BPER Banca',
        title: 'BPER Banca',
        body: 'Pagamento autorizzato di € 6,50 presso SUMUP *BAR ROSSI 042',
        receivedAt: DateTime(2026, 12, 4, 8, 30),
        rules: rules,
        activeRecurring: const [],
        paidRecurringIdsThisMonth: const {},
      );
      expect(posParsed, isNotNull);
      expect(posParsed!.merchant, 'Bar Rossi');
      expect(posParsed.suggestedCategoryId, 'spesa');

      // 2. Short rule "bar" must NOT hijack "Barber Shop"
      final barberParsed = BankNotificationParser.parse(
        packageName: 'com.google.android.apps.walletnfcrel',
        appName: 'Google Wallet',
        title: 'Barber Shop Milano',
        body: 'Hai pagato 25,00 € con Mastercard',
        receivedAt: DateTime(2026, 12, 4, 15, 0),
        rules: rules,
        activeRecurring: const [],
        paidRecurringIdsThisMonth: const {},
      );
      expect(barberParsed, isNotNull);
      expect(barberParsed!.merchant, 'Barber Shop Milano');
      expect(barberParsed.suggestedCategoryId, 'altro');

      // 3. Expense rule for "amazon" must NOT apply to an incoming Amazon refund
      final refundParsed = BankNotificationParser.parse(
        packageName: 'com.revolut.revolut',
        appName: 'Revolut',
        title: 'Revolut',
        body: 'Rimborso ricevuto di +49,90 € da Amazon EU',
        receivedAt: DateTime(2026, 12, 4, 16, 0),
        rules: rules,
        activeRecurring: const [],
        paidRecurringIdsThisMonth: const {},
      );
      expect(refundParsed, isNotNull);
      expect(refundParsed!.isExpense, isFalse);
      expect(refundParsed.suggestedCategoryId, 'rimborsi');
    });

    test('does not hijack an unrelated named merchant just because amount and due date match a recurring bill', () {
      final spotify = RecurringExpense(
        id: 'rec-spotify',
        title: 'Spotify',
        merchantPattern: 'spotify',
        amount: 10.99,
        categoryId: 'abbonamenti',
        dayOfMonth: 5,
      );

      // Unrelated named merchant on the exact same due date with identical 10.99€ amount
      final pizza = BankNotificationParser.parse(
        packageName: 'com.google.android.apps.walletnfcrel',
        appName: 'Google Wallet',
        title: 'Pizzeria Da Mario',
        body: 'Hai pagato 10,99 € con Mastercard',
        receivedAt: DateTime(2026, 12, 5, 20, 0),
        rules: const [],
        activeRecurring: [spotify],
        paidRecurringIdsThisMonth: const {},
      );
      expect(pizza, isNotNull);
      expect(pizza!.matchedRecurringId, isNull);
      expect(pizza.merchant, 'Pizzeria Da Mario');
      expect(pizza.suggestedCategoryId, 'ristoranti');

      // Real Spotify charge still links cleanly
      final realSpotify = BankNotificationParser.parse(
        packageName: 'com.revolut.revolut',
        appName: 'Revolut',
        title: 'Spotify AB',
        body: 'Hai speso €10,99 presso Spotify AB',
        receivedAt: DateTime(2026, 12, 5, 8, 0),
        rules: const [],
        activeRecurring: [spotify],
        paidRecurringIdsThisMonth: const {},
      );
      expect(realSpotify, isNotNull);
      expect(realSpotify!.matchedRecurringId, 'rec-spotify');
      expect(realSpotify.suggestedCategoryId, 'abbonamenti');
    });
  });

  group('Seam 2: BankTrackerProvider merchant rule sync & past-expense backfill', () {
    setUp(() async {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      await DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
    });

    test('categorizing a merchant updates all past expenses with the same name, applies to future ones, and avoids duplicate rules', () async {
      final provider = BankTrackerProvider(
        notifications: NotificationService.withAdapter(_NoopDeliveryAdapter()),
        autoInit: false,
      );
      await provider.reloadAll();

      // Past expenses from the same merchant ("Caffe Da Gigi") in category "altro", plus an unrelated merchant
      await provider.addTransaction(
        title: 'Caffe Da Gigi',
        amount: 3.50,
        type: TransactionType.expense,
        categoryId: 'altro',
        date: DateTime(2026, 11, 10),
      );
      await provider.addTransaction(
        title: 'Caffe Da Gigi',
        amount: 4.00,
        type: TransactionType.expense,
        categoryId: 'altro',
        date: DateTime(2026, 12, 1),
      );
      await provider.addTransaction(
        title: 'Libreria Feltrinelli',
        amount: 19.00,
        type: TransactionType.expense,
        categoryId: 'shopping',
        date: DateTime(2026, 12, 2),
      );

      // 1. User categorizes "Caffe Da Gigi" -> "Caffè da Gigi" in "ristoranti"
      await provider.learnMerchantRule(
        rawMerchant: 'Caffe Da Gigi',
        displayName: 'Caffè da Gigi',
        categoryId: 'ristoranti',
        isExpense: true,
      );

      // All past "Caffe Da Gigi" expenses must now be in "ristoranti"; unrelated stays in "shopping"
      final gigiTxs = provider.allTransactions
          .where((t) => t.title == 'Caffe Da Gigi' || t.title == 'Caffè da Gigi')
          .toList();
      expect(gigiTxs.length, 2);
      expect(gigiTxs.every((t) => t.categoryId == 'ristoranti'), isTrue);
      expect(
        provider.allTransactions
            .firstWhere((t) => t.title == 'Libreria Feltrinelli')
            .categoryId,
        'shopping',
      );
      expect(provider.merchantRules.length, 1);

      // 2. Future notification from "CAFFE DA GIGI" automatically gets "Caffè da Gigi" + "ristoranti"
      await provider.ingestRawBankNotification(
        RawBankNotification(
          packageName: 'it.gruppobper.ams.android.bper',
          appName: 'BPER Banca',
          title: 'BPER Banca',
          body: 'Pagamento autorizzato di 5,00 Euro presso CAFFE DA GIGI',
          timestamp: DateTime(2026, 12, 4, 9, 30),
        ),
      );
      final latest = provider.allTransactions.first;
      expect(latest.title, 'Caffè da Gigi');
      expect(latest.categoryId, 'ristoranti');

      // 3. Re-categorizing an already-renamed "Caffè da Gigi" transaction to "spesa"
      // must update the EXISTING rule (no duplicate) AND backfill ALL 3 past expenses!
      await provider.learnMerchantRule(
        rawMerchant: 'Caffè da Gigi',
        displayName: 'Caffè da Gigi',
        categoryId: 'spesa',
        isExpense: true,
      );
      expect(provider.merchantRules.length, 1);
      expect(provider.merchantRules.single.categoryId, 'spesa');

      final allGigiAfter = provider.allTransactions
          .where((t) => t.title == 'Caffe Da Gigi' || t.title == 'Caffè da Gigi')
          .toList();
      expect(allGigiAfter.length, 3);
      expect(allGigiAfter.every((t) => t.categoryId == 'spesa'), isTrue);

      // 4. Editing the rule directly via saveMerchantRule (e.g. from Settings -> Regole esercenti)
      // also backfills all past expenses!
      await provider.saveMerchantRule(
        provider.merchantRules.single.copyWith(categoryId: 'tempo_libero'),
      );
      final allGigiFinal = provider.allTransactions
          .where((t) => t.title == 'Caffe Da Gigi' || t.title == 'Caffè da Gigi')
          .toList();
      expect(allGigiFinal.every((t) => t.categoryId == 'tempo_libero'), isTrue);

      provider.dispose();
    });

    testWidgets('editing a manual expense category backfills past same-name expenses and auto-selects category for future manual entry', (tester) async {
      final provider = BankTrackerProvider(
        notifications: NotificationService.withAdapter(_NoopDeliveryAdapter()),
        autoInit: false,
      );
      await tester.runAsync(() async {
        await provider.reloadAll();
        await provider.setLanguagePreference('it');
        await provider.addTransaction(
          title: 'Panificio Sole',
          amount: 5.00,
          type: TransactionType.expense,
          categoryId: 'altro',
          date: DateTime(2026, 11, 15),
        );
        await provider.addTransaction(
          title: 'Panificio Sole',
          amount: 6.20,
          type: TransactionType.expense,
          categoryId: 'altro',
          date: DateTime(2026, 12, 3),
        );
      });

      final latestTx = provider.allTransactions.first;

      // 1. Open edit screen on a MANUAL expense -> changing category auto-checks remember & backfills past
      await tester.pumpWidget(
        ChangeNotifierProvider<BankTrackerProvider>.value(
          value: provider,
          child: MaterialApp(
            locale: const Locale('it'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: AddTransactionScreen(initialTransaction: latestTx),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CheckboxListTile), findsOneWidget);
      await tester.tap(find.text('Ristoranti & Bar'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
        isTrue,
      );

      await tester.ensureVisible(find.text('Salva modifiche'));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text('Salva modifiche'));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();

      expect(
        provider.allTransactions.every((t) => t.categoryId == 'ristoranti'),
        isTrue,
      );
      expect(provider.merchantRules.length, 1);

      // 2. Opening a NEW expense screen and typing "Panificio Sole" auto-selects "Ristoranti & Bar"
      await tester.pumpWidget(
        ChangeNotifierProvider<BankTrackerProvider>.value(
          value: provider,
          child: const MaterialApp(
            key: ValueKey('new-tx-app'),
            locale: Locale('it'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: AddTransactionScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final titleField = find.widgetWithText(TextFormField, 'Titolo / Esercente *');
      await tester.enterText(titleField, 'Panificio Sole');
      await tester.pumpAndSettle();

      final ristorantiChip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'Ristoranti & Bar'),
      );
      expect(ristorantiChip.selected, isTrue);

      provider.dispose();
    });
  });

  group('Seam 3: ImportExportService.parseBankCsv rule consistency', () {
    test('uses most specific same-direction word-boundary MerchantRule during CSV import', () {
      const csv = '''
Data;Descrizione;Importo
01/12/2026;POS BAR ROSSI;-8,50
02/12/2026;BARBER SHOP MILANO;-25,00
03/12/2026;RIMBORSO AMAZON EU;+49,90
''';
      final rules = [
        MerchantRule(
          id: 'r1',
          merchantPattern: 'bar',
          displayName: 'Bar Generico',
          categoryId: 'ristoranti',
          isExpense: true,
        ),
        MerchantRule(
          id: 'r2',
          merchantPattern: 'bar rossi',
          displayName: 'Bar Rossi',
          categoryId: 'spesa',
          isExpense: true,
        ),
        MerchantRule(
          id: 'r3',
          merchantPattern: 'amazon',
          displayName: 'Amazon',
          categoryId: 'shopping',
          isExpense: true,
        ),
      ];

      final preview = ImportExportService.parseBankCsv(
        csvContent: csv,
        existingHashes: const {},
        rules: rules,
      );

      expect(preview.newTransactions.length, 3);
      final barRossi = preview.newTransactions[0];
      expect(barRossi.title, 'Bar Rossi');
      expect(barRossi.categoryId, 'spesa');

      final barber = preview.newTransactions[1];
      expect(barber.categoryId, 'altro');

      final refund = preview.newTransactions[2];
      expect(refund.isIncome, isTrue);
      expect(refund.categoryId, 'rimborsi');
    });
  });
}

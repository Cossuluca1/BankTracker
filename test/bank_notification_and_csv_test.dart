import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:spese_app/l10n/generated/app_localizations.dart';
import 'package:spese_app/models/bank_source_app.dart';
import 'package:spese_app/models/merchant_rule.dart';
import 'package:spese_app/models/recurring_expense.dart';
import 'package:spese_app/providers/bank_tracker_provider.dart';
import 'package:spese_app/screens/add_transaction_screen.dart';
import 'package:spese_app/screens/settings_screen.dart';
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

class _FakeNativeBridge implements NativeBridgeService {
  bool featureAvailable = true;
  bool listenerGranted = true;
  bool listenerConnected = false;
  int rebindCalls = 0;
  int autostartSettingsCalls = 0;
  Set<String> lastSyncedPackages = {};
  bool? lastSyncedEnabled;
  final List<RawBankNotification> queued = [];
  final StreamController<RawBankNotification> liveController =
      StreamController<RawBankNotification>.broadcast();
  final StreamController<String> widgetActionController =
      StreamController<String>.broadcast();
  final List<Map<String, dynamic>> widgetUpdates = [];
  String? initialWidgetAction;

  @override
  bool get supportsBankNotificationListener => true;

  @override
  bool get supportsApplePayShortcuts => false;

  @override
  bool get supportsAndroidHomeWidget => true;

  @override
  Stream<String> get widgetActions => widgetActionController.stream;

  @override
  Future<String?> consumeInitialWidgetAction() async {
    final a = initialWidgetAction;
    initialWidgetAction = null;
    return a;
  }

  @override
  Future<void> updateHomeWidget({
    required String spendableFormatted,
    required bool isNegative,
    required bool discreetMode,
    bool forceSyncHidden = false,
    String subtitle = 'Spendibile Reale',
  }) async {
    widgetUpdates.add({
      'spendableFormatted': spendableFormatted,
      'isNegative': isNegative,
      'discreetMode': discreetMode,
      'forceSyncHidden': forceSyncHidden,
      'subtitle': subtitle,
    });
  }

  @override
  Future<bool> hasNotificationListenerFeature() async => featureAvailable;

  @override
  Future<bool> isNotificationListenerEnabled() async => listenerGranted;

  @override
  Future<bool> isNotificationListenerConnected() async => listenerConnected;

  @override
  Future<bool> requestNotificationListenerRebind() async {
    rebindCalls++;
    return true;
  }

  @override
  Future<void> openNotificationListenerSettings() async {}

  @override
  Future<void> openAutostartOrAppSettings() async {
    autostartSettingsCalls++;
  }

  @override
  Future<void> syncNotificationConfig({
    required bool enabled,
    required Set<String> monitoredPackages,
    bool promptWhenAmountMissing = true,
    String languageCode = 'it',
  }) async {
    lastSyncedEnabled = enabled;
    lastSyncedPackages = Set<String>.from(monitoredPackages);
  }

  @override
  Future<List<RawBankNotification>> drainPendingNotifications() async {
    final copy = List<RawBankNotification>.from(queued);
    queued.clear();
    return copy;
  }

  @override
  Future<List<NotificationDiagnosticEntry>> getNotificationDiagnosticLog() async => const [];

  @override
  Future<void> clearNotificationDiagnosticLog() async {}

  @override
  Stream<RawBankNotification> get liveNotifications => liveController.stream;

  @override
  Future<List<InstalledAppInfo>> getInstalledApps() async => const [];

  @override
  Future<String?> pickTextFile({String dialogTitle = 'Seleziona file'}) async => null;

  @override
  Future<String?> saveTextFile({
    required String fileName,
    required String mimeType,
    required String content,
  }) async => null;
}

void main() {
  group('Universal BankNotificationParser', () {
    test('parses BPER card expense notification and suggests built-in category', () {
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
    });

    test('applies display name and category when a learned MerchantRule matches', () {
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
      expect(parsed.matchedRuleDisplayName, 'Conad');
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
      expect(parsed.suggestedCategoryId, 'abbonamenti');
    });

    test('includes real BPER Android package (it.gruppobper.ams.android.bper) and Scalapay in defaults', () {
      expect(
        BankSourceApp.defaultMonitoredPackages,
        contains('it.gruppobper.ams.android.bper'),
      );
      expect(
        BankSourceApp.resolveAppName('it.gruppobper.ams.android.bper'),
        'BPER Banca',
      );
      expect(
        BankSourceApp.defaultMonitoredPackages,
        contains('com.scalapay.scalapay_customer_app'),
      );
    });

    test('parses Euro/Eur case-insensitively and does not drop contactless payments mentioning PIN', () {
      final bperEuro = BankNotificationParser.parse(
        packageName: 'it.gruppobper.ams.android.bper',
        appName: 'BPER',
        title: 'BPER Banca',
        body: 'Pagamento contactless senza PIN di 14,50 Euro presso BAR CENTRALE',
        receivedAt: DateTime(2026, 11, 25, 10, 15),
        rules: const [],
        activeRecurring: const [],
        paidRecurringIdsThisMonth: const {},
      );

      expect(bperEuro, isNotNull);
      expect(bperEuro!.amount, closeTo(14.50, 0.001));
      expect(bperEuro.isExpense, isTrue);
      expect(bperEuro.sourceApp, 'BPER Banca');
      expect(bperEuro.merchant, 'Bar Centrale');

      final walletEur = BankNotificationParser.parse(
        packageName: 'com.google.android.apps.walletnfcrel',
        appName: 'Wallet',
        title: 'Esselunga',
        body: 'Eur 29,90 con Mastercard ****1234',
        receivedAt: DateTime(2026, 11, 25, 10, 16),
        rules: const [],
        activeRecurring: const [],
        paidRecurringIdsThisMonth: const {},
      );

      expect(walletEur, isNotNull);
      expect(walletEur!.amount, closeTo(29.90, 0.001));
      expect(walletEur.merchant, 'Esselunga');

      // Real PIN reset / OTP security notification must STILL be filtered out
      final pinNoise = BankNotificationParser.parse(
        packageName: 'it.gruppobper.ams.android.bper',
        appName: 'BPER',
        title: 'Sicurezza carta',
        body: 'Il tuo codice PIN temporaneo per carta 1234',
        receivedAt: DateTime(2026, 11, 25, 10, 17),
        rules: const [],
        activeRecurring: const [],
        paidRecurringIdsThisMonth: const {},
      );
      expect(pinNoise, isNull);
    });

    test('includes unified Poste Italiane (com.posteitaliane.spim) & Samsung Wallet and parses PostePay formats', () {
      expect(
        BankSourceApp.defaultMonitoredPackages,
        containsAll(['com.posteitaliane.spim', 'com.samsung.android.spay']),
      );

      // 1. Standard Poste Italiane / PostePay notification using "su <MERCHANT>"
      final poste = BankNotificationParser.parse(
        packageName: 'com.posteitaliane.spim',
        appName: 'Poste Italiane',
        title: 'Poste Italiane',
        body: 'Operazione di € 15,90 su AMAZON effettuata il 13/12/26 con la tua carta Postepay *1234',
        receivedAt: DateTime(2026, 12, 13, 18, 0),
        rules: const [],
        activeRecurring: const [],
        paidRecurringIdsThisMonth: const {},
      );
      expect(poste, isNotNull);
      expect(poste!.amount, closeTo(15.90, 0.001));
      expect(poste.merchant, 'Amazon');
      expect(poste.suggestedCategoryId, 'shopping');

      // 2. Currencyless payment-verb notification ("importo 12,50")
      final noSymbol = BankNotificationParser.parse(
        packageName: 'com.posteitaliane.spim',
        appName: 'Poste Italiane',
        title: 'Poste Italiane',
        body: 'Pagamento importo 12,50 presso CONAD CITY',
        receivedAt: DateTime(2026, 12, 13, 19, 0),
        rules: const [],
        activeRecurring: const [],
        paidRecurringIdsThisMonth: const {},
      );
      expect(noSymbol, isNotNull);
      expect(noSymbol!.amount, closeTo(12.50, 0.001));
      expect(noSymbol.merchant, 'Conad City');
      expect(noSymbol.suggestedCategoryId, 'spesa');

      // 3. Declined PostePay operation must be ignored
      final declined = BankNotificationParser.parse(
        packageName: 'com.posteitaliane.spim',
        appName: 'Poste Italiane',
        title: 'Poste Italiane',
        body: 'Gentile cliente, l\'operazione di € 20,00 su AMAZON non è andata a buon fine per saldo insufficiente.',
        receivedAt: DateTime(2026, 12, 13, 19, 5),
        rules: const [],
        activeRecurring: const [],
        paidRecurringIdsThisMonth: const {},
      );
      expect(declined, isNull);

      // 4. Android 15 redacted sensitive notification detection
      expect(
        BankNotificationParser.isRedactedSensitiveNotification(
          'Poste Italiane — Contenuto sensibile nascosto',
        ),
        isTrue,
      );
      expect(
        BankNotificationParser.isRedactedSensitiveNotification(
          'Sensitive notification content hidden',
        ),
        isTrue,
      );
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

  group('Seam 2: BankTrackerProvider notification ingestion, rebind & package migration', () {
    setUp(() async {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      await DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
    });

    test('detects disconnected listener and requests rebind on init and resume', () async {
      final native = _FakeNativeBridge()
        ..listenerGranted = true
        ..listenerConnected = false;
      final provider = BankTrackerProvider(
        notifications: NotificationService.withAdapter(_NoopDeliveryAdapter()),
        native: native,
        autoInit: false,
      );

      await provider.init();
      expect(provider.androidListenerGranted, isTrue);
      expect(provider.androidListenerConnected, isFalse);
      expect(native.rebindCalls, 1);

      // On resume while still disconnected, requests rebind again
      await provider.onAppResumed();
      expect(native.rebindCalls, 2);

      // Once system binds listener, status flips to connected and stops rebinding
      native.listenerConnected = true;
      await provider.onAppResumed();
      expect(provider.androidListenerConnected, isTrue);
      expect(native.rebindCalls, 2);

      provider.dispose();
      await native.liveController.close();
    });

    test('drains queued background notifications and deduplicates live + resume delivery', () async {
      final native = _FakeNativeBridge()..listenerConnected = true;
      final provider = BankTrackerProvider(
        notifications: NotificationService.withAdapter(_NoopDeliveryAdapter()),
        native: native,
        autoInit: false,
      );

      final purchaseTime = DateTime(2026, 11, 25, 11, 15);
      final bperNotif = RawBankNotification(
        packageName: 'it.gruppobper.ams.android.bper',
        appName: 'BPER',
        title: 'BPER Banca',
        body: 'Pagamento autorizzato di 18,90 Euro presso CONAD SUPERSTORE',
        timestamp: purchaseTime,
      );

      // Simulate native service always persisting to queue BEFORE emitting live signal
      native.queued.add(bperNotif);
      await provider.init();

      expect(provider.allTransactions.length, 1);
      expect(provider.allTransactions.first.amount, closeTo(18.90, 0.001));
      expect(provider.allTransactions.first.sourceApp, 'BPER Banca');
      expect(provider.allTransactions.first.title, 'Conad Superstore');
      expect(provider.allTransactions.first.categoryId, 'spesa');

      // Simulate duplicate delivery of the exact same notification via live stream
      native.liveController.add(bperNotif);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(provider.allTransactions.length, 1);

      // Simulate a new Google Wallet notification queued + live-signaled while running
      final walletNotif = RawBankNotification(
        packageName: 'com.google.android.apps.walletnfcrel',
        appName: 'Wallet',
        title: 'Bar Centrale',
        body: 'Hai pagato 3,50 € con Mastercard',
        timestamp: DateTime(2026, 11, 25, 11, 20),
      );
      native.queued.add(walletNotif);
      native.liveController.add(walletNotif);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await provider.onAppResumed();

      expect(provider.allTransactions.length, 2);

      provider.dispose();
      await native.liveController.close();
    });

    test('drains recovered active notification on app resume and deduplicates repeat delivery by postTime', () async {
      final native = _FakeNativeBridge()..listenerConnected = false;
      final provider = BankTrackerProvider(
        notifications: NotificationService.withAdapter(_NoopDeliveryAdapter()),
        native: native,
        autoInit: false,
      );
      await provider.init();

      final postTime = DateTime(2026, 12, 4, 21, 4, 9);
      final caughtUpBper = RawBankNotification(
        packageName: 'it.gruppobper.ams.android.bper',
        appName: 'BPER Banca',
        title: 'BPER Banca',
        body: 'Pagamento autorizzato di -5,00 € presso AYAD SUPER MARKET DI MIA PISA',
        timestamp: postTime,
      );

      // Simulate notification recovered from activeNotifications when app resumes after background kill
      native.queued.add(caughtUpBper);
      await provider.onAppResumed();

      expect(provider.allTransactions.length, 1);
      final saved = provider.allTransactions.single;
      expect(saved.amount, closeTo(5.0, 0.001));
      expect(saved.date, postTime);
      expect(saved.sourceApp, 'BPER Banca');

      // Re-delivering the exact same notification with same postTime must NOT duplicate in SQLite
      native.queued.add(caughtUpBper);
      await provider.onAppResumed();
      expect(provider.allTransactions.length, 1);

      // An empty reconnect wake-up signal on liveNotifications drains new items without creating garbage
      final secondPostTime = DateTime(2026, 12, 5, 11, 47, 20);
      native.queued.add(
        RawBankNotification(
          packageName: 'it.gruppobper.ams.android.bper',
          appName: 'BPER Banca',
          title: 'BPER Banca',
          body: 'Pagamento autorizzato di 19,90 € presso AMAZON',
          timestamp: secondPostTime,
        ),
      );
      native.liveController.add(
        RawBankNotification(
          packageName: '',
          appName: '',
          title: '',
          body: '',
          timestamp: secondPostTime,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(provider.allTransactions.length, 2);

      provider.dispose();
      await native.liveController.close();
      await native.widgetActionController.close();
    });

    test('auto-merges real BPER package into existing saved monitored_packages', () async {
      await DatabaseHelper.instance.setSetting(
        'monitored_packages',
        jsonEncode(['it.bper.smartbanking', 'com.google.android.apps.walletnfcrel']),
      );

      final native = _FakeNativeBridge()..listenerConnected = true;
      final provider = BankTrackerProvider(
        notifications: NotificationService.withAdapter(_NoopDeliveryAdapter()),
        native: native,
        autoInit: false,
      );

      await provider.init();

      expect(
        provider.monitoredPackages,
        contains('it.gruppobper.ams.android.bper'),
      );
      expect(
        native.lastSyncedPackages,
        contains('it.gruppobper.ams.android.bper'),
      );

      provider.dispose();
      await native.liveController.close();
    });

    test('deduplicates cross-app notification within 60s when first was auto-saved (even across minute boundary)', () async {
      final native = _FakeNativeBridge()..listenerConnected = true;
      final provider = BankTrackerProvider(
        notifications: NotificationService.withAdapter(_NoopDeliveryAdapter()),
        native: native,
        autoInit: false,
      );
      await provider.init();
      await provider.saveMerchantRule(
        MerchantRule(
          id: '',
          merchantPattern: 'conad',
          displayName: 'Conad',
          categoryId: 'spesa',
          autoSave: true,
        ),
        isNew: true,
      );

      // Wallet arrives at 12:00:55 and auto-saves
      await provider.ingestRawBankNotification(
        RawBankNotification(
          packageName: 'com.google.android.apps.walletnfcrel',
          appName: 'Google Wallet',
          title: 'Conad',
          body: 'Hai pagato 24,90 € con Mastercard',
          timestamp: DateTime(2026, 11, 25, 12, 0, 55),
        ),
      );
      expect(provider.allTransactions.length, 1);

      // BPER arrives 15 seconds later at 12:01:10 (different clock minute, <= 60s)
      final secondAccepted = await provider.ingestRawBankNotification(
        RawBankNotification(
          packageName: 'it.gruppobper.ams.android.bper',
          appName: 'BPER Banca',
          title: 'BPER Banca',
          body: 'Pagamento autorizzato di 24,90 Euro presso CONAD SUPERSTORE',
          timestamp: DateTime(2026, 11, 25, 12, 1, 10),
        ),
      );

      expect(secondAccepted, isFalse);
      expect(provider.allTransactions.length, 1);

      provider.dispose();
      await native.liveController.close();
    });

    test('deduplicates cross-app notifications within 60s and enriches generic merchant name in place', () async {
      final native = _FakeNativeBridge()..listenerConnected = true;
      final provider = BankTrackerProvider(
        notifications: NotificationService.withAdapter(_NoopDeliveryAdapter()),
        native: native,
        autoInit: false,
      );
      await provider.init();

      // 1. Wallet arrives with generic title -> auto-saved as "Pagamento Google Wallet"
      await provider.ingestRawBankNotification(
        RawBankNotification(
          packageName: 'com.google.android.apps.walletnfcrel',
          appName: 'Google Wallet',
          title: 'Google Wallet',
          body: 'Pagamento effettuato di 24,90 €',
          timestamp: DateTime(2026, 11, 25, 12, 0, 10),
        ),
      );
      expect(provider.allTransactions.length, 1);
      expect(provider.allTransactions.first.title, 'Pagamento Google Wallet');

      // 2. BPER arrives 15s later with real merchant "CONAD SUPERSTORE" -> enriches saved tx in place, no duplicate
      await provider.ingestRawBankNotification(
        RawBankNotification(
          packageName: 'it.gruppobper.ams.android.bper',
          appName: 'BPER Banca',
          title: 'BPER Banca',
          body: 'Pagamento autorizzato di 24,90 Euro presso CONAD SUPERSTORE',
          timestamp: DateTime(2026, 11, 25, 12, 0, 25),
        ),
      );
      expect(provider.allTransactions.length, 1);
      expect(provider.allTransactions.first.title, 'Conad Superstore');
      expect(provider.allTransactions.first.categoryId, 'spesa');

      // 3. Another purchase > 60s later (70s after first) is NOT deduplicated
      await provider.ingestRawBankNotification(
        RawBankNotification(
          packageName: 'com.paypal.android.p2pmobile',
          appName: 'PayPal',
          title: 'PayPal',
          body: 'Hai pagato 24,90 € presso Amazon',
          timestamp: DateTime(2026, 11, 25, 12, 1, 20),
        ),
      );
      expect(provider.allTransactions.length, 2);

      provider.dispose();
      await native.liveController.close();
    });

    test('learns merchant rule when user edits an auto-logged notification transaction', () async {
      final native = _FakeNativeBridge()..listenerConnected = true;
      final provider = BankTrackerProvider(
        notifications: NotificationService.withAdapter(_NoopDeliveryAdapter()),
        native: native,
        autoInit: false,
      );
      await provider.init();

      // 1. Unknown merchant arrives and auto-saves under default fallback category "altro"
      await provider.ingestRawBankNotification(
        RawBankNotification(
          packageName: 'it.gruppobper.ams.android.bper',
          appName: 'BPER Banca',
          title: 'BPER Banca',
          body: 'Pagamento autorizzato di 8,50 Euro presso CAFFE DA GIGI',
          timestamp: DateTime(2026, 11, 25, 9, 0),
        ),
      );
      expect(provider.allTransactions.length, 1);
      final firstTx = provider.allTransactions.first;
      expect(firstTx.title, 'Caffe Da Gigi');
      expect(firstTx.categoryId, 'altro');

      // 2. User edits it to "Caffè da Gigi" / "ristoranti" and chooses to remember the rule
      await provider.learnMerchantRule(
        rawMerchant: firstTx.title,
        displayName: 'Caffè da Gigi',
        categoryId: 'ristoranti',
        isExpense: true,
      );
      expect(provider.merchantRules.length, 1);

      // 3. Next purchase from the same merchant uses the learned display name & category automatically
      await provider.ingestRawBankNotification(
        RawBankNotification(
          packageName: 'it.gruppobper.ams.android.bper',
          appName: 'BPER Banca',
          title: 'BPER Banca',
          body: 'Pagamento autorizzato di 4,20 Euro presso CAFFE DA GIGI',
          timestamp: DateTime(2026, 11, 26, 9, 10),
        ),
      );
      expect(provider.allTransactions.length, 2);
      final secondTx = provider.allTransactions.first;
      expect(secondTx.title, 'Caffè da Gigi');
      expect(secondTx.categoryId, 'ristoranti');

      provider.dispose();
      await native.liveController.close();
    });
  });

  group('Seam 3: SettingsScreen disconnected listener warning & MIUI controls', () {
    setUp(() async {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      await DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
    });

    testWidgets('shows disconnected warning with Ricollega & Avvio automatico when granted but not bound', (tester) async {
      final native = _FakeNativeBridge()
        ..listenerGranted = true
        ..listenerConnected = false;
      final provider = BankTrackerProvider(
        notifications: NotificationService.withAdapter(_NoopDeliveryAdapter()),
        native: native,
        autoInit: false,
      );
      await tester.runAsync(() async {
        await provider.init();
      });

      await tester.pumpWidget(
        ChangeNotifierProvider<BankTrackerProvider>.value(
          value: provider,
          child: const MaterialApp(home: SettingsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Servizio notifiche scollegato'), findsOneWidget);
      expect(find.text('Ricollega'), findsOneWidget);
      expect(find.text('Avvio automatico / Batteria'), findsOneWidget);

      await tester.tap(find.text('Ricollega'));
      await tester.pumpAndSettle();
      expect(native.rebindCalls, greaterThanOrEqualTo(2));

      await tester.tap(find.text('Avvio automatico / Batteria'));
      await tester.pumpAndSettle();
      expect(native.autostartSettingsCalls, 1);

      provider.dispose();
      await native.liveController.close();
      await native.widgetActionController.close();
    });

    test('Home widget syncs spendable balance on balance update and forces discreet sync on toggleDiscreetMode', () async {
      await DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
      final native = _FakeNativeBridge();
      final provider = BankTrackerProvider(
        notifications: NotificationService.withAdapter(_NoopDeliveryAdapter()),
        native: native,
        autoInit: false,
      );
      await provider.reloadAll();
      await provider.setLanguagePreference('it');
      native.widgetUpdates.clear();

      await provider.setCurrentMainBalance(1250.50);
      expect(native.widgetUpdates, isNotEmpty);
      expect(native.widgetUpdates.last['spendableFormatted'], contains('1.250,50'));
      expect(native.widgetUpdates.last['isNegative'], isFalse);
      expect(native.widgetUpdates.last['forceSyncHidden'], isFalse);

      await provider.toggleDiscreetMode();
      expect(native.widgetUpdates.last['discreetMode'], isTrue);
      expect(native.widgetUpdates.last['forceSyncHidden'], isTrue);

      provider.dispose();
      await native.liveController.close();
      await native.widgetActionController.close();
    });

    testWidgets('editing an auto-logged notification transaction lets user learn a merchant rule', (tester) async {
      final native = _FakeNativeBridge()..listenerConnected = true;
      final provider = BankTrackerProvider(
        notifications: NotificationService.withAdapter(_NoopDeliveryAdapter()),
        native: native,
        autoInit: false,
      );
      await tester.runAsync(() async {
        await provider.init();
        await provider.setLanguagePreference('it');
        await provider.ingestRawBankNotification(
          RawBankNotification(
            packageName: 'it.gruppobper.ams.android.bper',
            appName: 'BPER Banca',
            title: 'BPER Banca',
            body: 'Pagamento autorizzato di 11,50 Euro presso PANIFICIO ROMA',
            timestamp: DateTime(2026, 11, 25, 10, 30),
          ),
        );
      });

      final autoTx = provider.allTransactions.first;
      expect(autoTx.title, 'Panificio Roma');
      expect(autoTx.categoryId, 'altro');

      await tester.pumpWidget(
        ChangeNotifierProvider<BankTrackerProvider>.value(
          value: provider,
          child: MaterialApp(
            locale: const Locale('it'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: AddTransactionScreen(initialTransaction: autoTx),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final checkboxFinder = find.byType(CheckboxListTile);
      expect(checkboxFinder, findsOneWidget);
      expect(tester.widget<CheckboxListTile>(checkboxFinder).value, isFalse);

      // Selecting a new category auto-checks "Ricorda categoria e nome per questo esercente"
      await tester.tap(find.text('Spesa & Alimentari'));
      await tester.pumpAndSettle();
      expect(tester.widget<CheckboxListTile>(checkboxFinder).value, isTrue);

      await tester.ensureVisible(find.text('Salva modifiche'));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text('Salva modifiche'));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();

      expect(provider.merchantRules.length, 1);
      expect(provider.merchantRules.first.merchantPattern, 'panificio roma');
      expect(provider.merchantRules.first.categoryId, 'spesa');
      expect(provider.allTransactions.first.categoryId, 'spesa');

      provider.dispose();
      await native.liveController.close();
      await native.widgetActionController.close();
    });

    testWidgets('allows editing a merchant rule category from Settings -> Merchant Rules', (tester) async {
      final native = _FakeNativeBridge()..listenerConnected = true;
      final provider = BankTrackerProvider(
        notifications: NotificationService.withAdapter(_NoopDeliveryAdapter()),
        native: native,
        autoInit: false,
      );
      await tester.runAsync(() async {
        await provider.init();
        await provider.setLanguagePreference('it');
        await provider.learnMerchantRule(
          rawMerchant: 'Bar Centrale',
          displayName: 'Bar Centrale',
          categoryId: 'altro',
          isExpense: true,
        );
      });

      await tester.pumpWidget(
        ChangeNotifierProvider<BankTrackerProvider>.value(
          value: provider,
          child: const MaterialApp(
            locale: Locale('it'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Regole esercenti apprese'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Regole esercenti apprese'));
      await tester.pumpAndSettle();

      expect(find.text('Bar Centrale'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ristoranti & Bar'));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text('Salva'));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();

      expect(provider.merchantRules.single.categoryId, 'ristoranti');
      expect(find.textContaining('Ristoranti & Bar'), findsOneWidget);

      provider.dispose();
      await native.liveController.close();
      await native.widgetActionController.close();
    });
  });
}

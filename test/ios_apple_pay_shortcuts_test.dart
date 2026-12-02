import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:spese_app/l10n/generated/app_localizations.dart';
import 'package:spese_app/models/account_item.dart';
import 'package:spese_app/models/bank_source_app.dart';
import 'package:spese_app/models/merchant_rule.dart';
import 'package:spese_app/models/recurring_expense.dart';
import 'package:spese_app/providers/bank_tracker_provider.dart';
import 'package:spese_app/screens/settings_screen.dart';
import 'package:spese_app/services/bank_notification_parser.dart';
import 'package:spese_app/services/database_helper.dart';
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

class _FakeIosApplePayBridge implements NativeBridgeService {
  final List<RawBankNotification> queued = [];
  final StreamController<RawBankNotification> liveController =
      StreamController<RawBankNotification>.broadcast();

  @override
  bool get supportsBankNotificationListener => false;

  @override
  bool get supportsApplePayShortcuts => true;

  @override
  bool get supportsAndroidHomeWidget => false;

  @override
  Stream<String> get widgetActions => const Stream.empty();

  @override
  Future<String?> consumeInitialWidgetAction() async => null;

  @override
  Future<void> updateHomeWidget({
    required String spendableFormatted,
    required bool isNegative,
    required bool discreetMode,
    bool forceSyncHidden = false,
    String subtitle = 'Spendibile Reale',
  }) async {}

  @override
  Stream<RawBankNotification> get liveNotifications => liveController.stream;

  @override
  Future<bool> hasNotificationListenerFeature() async => false;

  @override
  Future<bool> isNotificationListenerEnabled() async => false;

  @override
  Future<bool> isNotificationListenerConnected() async => false;

  @override
  Future<bool> requestNotificationListenerRebind() async => false;

  @override
  Future<void> openNotificationListenerSettings() async {}

  @override
  Future<void> openAutostartOrAppSettings() async {}

  @override
  Future<void> syncNotificationConfig({
    required bool enabled,
    required Set<String> monitoredPackages,
  }) async {}

  @override
  Future<List<RawBankNotification>> drainPendingNotifications() async {
    final copy = List<RawBankNotification>.from(queued);
    queued.clear();
    return copy;
  }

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
  group('Seam 1: Apple Pay Shortcuts payload & amount parsing', () {
    test('parseStructuredAmount parses EU, US, currency-prefixed, and plain numbers and rejects invalid values', () {
      expect(BankNotificationParser.parseStructuredAmount('12,50'), 12.50);
      expect(BankNotificationParser.parseStructuredAmount('€ 12,50'), 12.50);
      expect(BankNotificationParser.parseStructuredAmount('1.250,75 €'), 1250.75);
      expect(BankNotificationParser.parseStructuredAmount(r'$1,250.50'), 1250.50);
      expect(BankNotificationParser.parseStructuredAmount('CHF 42.90'), 42.90);
      expect(BankNotificationParser.parseStructuredAmount('£8'), 8.0);
      expect(BankNotificationParser.parseStructuredAmount('19.99'), 19.99);

      expect(BankNotificationParser.parseStructuredAmount('0'), isNull);
      expect(BankNotificationParser.parseStructuredAmount('0,00'), isNull);
      expect(BankNotificationParser.parseStructuredAmount('-5.00'), isNull);
      expect(BankNotificationParser.parseStructuredAmount(''), isNull);
      expect(BankNotificationParser.parseStructuredAmount('non un numero'), isNull);
    });

    test('RawBankNotification.fromMap decodes structured Apple Pay payload fields', () {
      final raw = RawBankNotification.fromMap({
        'packageName': 'com.apple.Passbook',
        'appName': 'Apple Pay',
        'title': 'Apple Pay',
        'body': 'Esselunga · € 14,90',
        'timestamp': DateTime(2026, 12, 2, 18, 30).millisecondsSinceEpoch,
        'structuredAmount': '€ 14,90',
        'structuredMerchant': 'Esselunga',
        'cardName': 'Revolut Visa',
      });

      expect(raw.packageName, 'com.apple.Passbook');
      expect(raw.structuredAmount, 14.90);
      expect(raw.structuredMerchant, 'Esselunga');
      expect(raw.cardName, 'Revolut Visa');
      expect(raw.isStructuredApplePay, isTrue);
    });

    test('parseApplePay suggests category for unknown merchant and auto-saves when a learned rule matches', () {
      final unknown = BankNotificationParser.parseApplePay(
        amount: 24.80,
        merchant: 'Esselunga Milano',
        cardName: 'Revolut Visa',
        receivedAt: DateTime(2026, 12, 2, 12, 0),
        rules: const [],
        activeRecurring: const [],
        paidRecurringIdsThisMonth: const {},
      );
      expect(unknown, isNotNull);
      expect(unknown!.amount, 24.80);
      expect(unknown.merchant, 'Esselunga Milano');
      expect(unknown.isExpense, isTrue);
      expect(unknown.suggestedCategoryId, 'spesa');
      expect(unknown.shouldAutoSave, isFalse);
      expect(unknown.sourceApp, 'Apple Pay · Revolut Visa');

      final learned = BankNotificationParser.parseApplePay(
        amount: 24.80,
        merchant: 'Esselunga Milano',
        cardName: null,
        receivedAt: DateTime(2026, 12, 2, 12, 0),
        rules: [
          MerchantRule(
            id: 'r1',
            merchantPattern: 'esselunga',
            displayName: 'Esselunga',
            categoryId: 'spesa',
            autoSave: true,
          ),
        ],
        activeRecurring: const [],
        paidRecurringIdsThisMonth: const {},
      );
      expect(learned, isNotNull);
      expect(learned!.merchant, 'Esselunga');
      expect(learned.shouldAutoSave, isTrue);
      expect(learned.sourceApp, 'Apple Pay');
    });

    test('parseApplePay links matching unpaid recurring expense and rejects non-positive amounts', () {
      final rec = RecurringExpense(
        id: 'rec-netflix',
        title: 'Netflix',
        amount: 12.99,
        categoryId: 'abbonamenti',
        dayOfMonth: 2,
      );

      final parsed = BankNotificationParser.parseApplePay(
        amount: 12.99,
        merchant: 'Netflix.com',
        cardName: 'BPER',
        receivedAt: DateTime(2026, 12, 2, 9, 0),
        rules: const [],
        activeRecurring: [rec],
        paidRecurringIdsThisMonth: const {},
      );
      expect(parsed, isNotNull);
      expect(parsed!.matchedRecurringId, 'rec-netflix');
      expect(parsed.shouldAutoSave, isTrue);

      final invalid = BankNotificationParser.parseApplePay(
        amount: 0,
        merchant: 'Test',
        cardName: null,
        receivedAt: DateTime(2026, 12, 2, 9, 0),
        rules: const [],
        activeRecurring: const [],
        paidRecurringIdsThisMonth: const {},
      );
      expect(invalid, isNull);
    });
  });

  group('Seam 2: iOS Apple Pay provider pipeline & card-to-account matching', () {
    setUpAll(() async {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      await DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
    });

    tearDownAll(() async {
      await DatabaseHelper.instance.close();
    });

    test('drains iOS Apple Pay queue, matches card to account, uses hybrid Inbox -> auto-save, and deduplicates', () async {
      await DatabaseHelper.instance.resetAllData();
      final bridge = _FakeIosApplePayBridge();
      final provider = BankTrackerProvider(
        notifications: NotificationService.withAdapter(_NoopDeliveryAdapter()),
        native: bridge,
        autoInit: false,
      );
      await provider.reloadAll();

      // Add a second account named "Revolut"
      await provider.saveAccount(
        AccountItem(
          id: 'acc-revolut',
          name: 'Revolut',
          initialBalance: 500.0,
          iconKey: 'credit_card',
          colorValue: Colors.indigo.toARGB32(),
        ),
        isNew: true,
      );
      final revolut = provider.accounts.firstWhere((a) => a.name == 'Revolut');

      expect(provider.resolveAccountIdForCardName('Revolut Visa'), revolut.id);
      expect(provider.resolveAccountIdForCardName('Carta Sconosciuta'), provider.defaultAccount.id);
      expect(provider.resolveAccountIdForCardName(null), provider.defaultAccount.id);

      // 1. Unknown merchant from Apple Pay -> queued in Inbox with matched account suggestion
      final t1 = DateTime(2026, 12, 2, 10, 15);
      bridge.queued.add(
        RawBankNotification(
          packageName: 'com.apple.Passbook',
          appName: 'Apple Pay',
          title: 'Apple Pay',
          body: 'Bar Centrale · 3.50',
          timestamp: t1,
          structuredAmount: 3.50,
          structuredMerchant: 'Bar Centrale',
          cardName: 'Revolut Visa',
        ),
      );

      final drained = await provider.drainBackgroundBankNotifications();
      expect(drained, 1);
      expect(provider.pendingNotifications.length, 1);
      final pending = provider.pendingNotifications.first;
      expect(pending.parsedMerchant, 'Bar Centrale');
      expect(pending.parsedAmount, 3.50);
      expect(pending.appName, 'Apple Pay · Revolut Visa');
      expect(provider.resolveSuggestedAccountIdForPending(pending), revolut.id);

      // Confirm & learn merchant rule
      await provider.confirmPendingNotification(
        item: pending,
        title: 'Bar Centrale',
        amount: 3.50,
        categoryId: 'ristoranti',
        isExpense: true,
        accountId: provider.resolveSuggestedAccountIdForPending(pending),
        learnRuleForAutoSave: true,
      );
      expect(provider.pendingNotifications, isEmpty);
      expect(provider.allTransactions.length, 1);
      expect(provider.allTransactions.first.accountId, revolut.id);

      // 2. Learned merchant from Apple Pay -> auto-saves directly onto matched account
      final t2 = DateTime(2026, 12, 2, 11, 20);
      bridge.queued.add(
        RawBankNotification(
          packageName: 'com.apple.Passbook',
          appName: 'Apple Pay',
          title: 'Apple Pay',
          body: 'Bar Centrale · 4.20',
          timestamp: t2,
          structuredAmount: 4.20,
          structuredMerchant: 'Bar Centrale',
          cardName: 'Revolut Visa',
        ),
      );
      // Duplicate event within the same minute -> must be deduplicated
      bridge.queued.add(
        RawBankNotification(
          packageName: 'com.apple.Passbook',
          appName: 'Apple Pay',
          title: 'Apple Pay',
          body: 'Bar Centrale · 4.20',
          timestamp: t2.add(const Duration(seconds: 12)),
          structuredAmount: 4.20,
          structuredMerchant: 'Bar Centrale',
          cardName: 'Revolut Visa',
        ),
      );

      final drained2 = await provider.drainBackgroundBankNotifications();
      expect(drained2, 1);
      expect(provider.pendingNotifications, isEmpty);
      expect(provider.allTransactions.length, 2);
      final latestTx = provider.allTransactions.first;
      expect(latestTx.title, 'Bar Centrale');
      expect(latestTx.amount, 4.20);
      expect(latestTx.accountId, revolut.id);

      provider.dispose();
      await bridge.liveController.close();
    });
  });

  group('Seam 3: iOS SettingsScreen Apple Pay automation guide UI', () {
    testWidgets('shows Apple Pay automation tile on iOS and opens step-by-step guide sheet', (tester) async {
      final bridge = _FakeIosApplePayBridge();
      final provider = BankTrackerProvider(
        notifications: NotificationService.withAdapter(_NoopDeliveryAdapter()),
        native: bridge,
        autoInit: false,
      );
      await tester.runAsync(() async {
        await provider.reloadAll();
        await provider.setLanguagePreference('it');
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

      expect(find.text('Automazione Apple Pay (Comandi Rapidi)'), findsOneWidget);
      expect(find.text('Regole esercenti apprese'), findsOneWidget);
      expect(find.text('Edizione Pubblica'), findsNothing);

      await tester.tap(find.text('Automazione Apple Pay (Comandi Rapidi)'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Transazione'), findsWidgets);
      expect(find.textContaining('Registra spesa Apple Pay'), findsWidgets);
      expect(find.textContaining('Esegui immediatamente'), findsWidgets);

      provider.dispose();
      await bridge.liveController.close();
    });
  });

  group('Seam 4: iOS Swift AppDelegate AppIntents & persistent queue contract', () {
    test('AppDelegate.swift exposes background Apple Pay AppIntent, AppShortcutsProvider, and Flutter channels', () {
      final swift = File('ios/Runner/AppDelegate.swift').readAsStringSync();
      expect(swift, contains('import AppIntents'));
      expect(swift, contains('struct LogApplePayExpenseIntent: AppIntent'));
      expect(swift, contains('openAppWhenRun: Bool = false'));
      expect(swift, contains('AppShortcutsProvider'));
      expect(swift, contains(r'\(.applicationName)'));
      expect(swift, contains('com.lucacossu.banktracker/notifications'));
      expect(swift, contains('case "drainPendingNotifications":'));
      expect(swift, contains('"structuredAmount"'));
      expect(swift, contains('"structuredMerchant"'));
      expect(swift, contains('"cardName"'));
    });
  });
}

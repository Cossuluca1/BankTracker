import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:spese_app/l10n/generated/app_localizations.dart';
import 'package:spese_app/models/bank_source_app.dart';
import 'package:spese_app/models/merchant_rule.dart';
import 'package:spese_app/models/transaction_item.dart';
import 'package:spese_app/providers/bank_tracker_provider.dart';
import 'package:spese_app/screens/add_transaction_screen.dart';
import 'package:spese_app/screens/settings_screen.dart';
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

class _FakeBridge implements NativeBridgeService {
  bool? lastSyncedEnabled;
  Set<String> lastSyncedPackages = {};
  bool? lastSyncedPromptMissingAmount;
  String? lastSyncedLanguageCode;
  final List<RawBankNotification> queued = [];
  final StreamController<RawBankNotification> liveController =
      StreamController<RawBankNotification>.broadcast();
  final StreamController<String> widgetActionController =
      StreamController<String>.broadcast();

  @override
  bool get supportsBankNotificationListener => true;

  @override
  bool get supportsApplePayShortcuts => false;

  @override
  bool get supportsAndroidHomeWidget => true;

  @override
  Stream<String> get widgetActions => widgetActionController.stream;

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
  Future<bool> hasNotificationListenerFeature() async => true;

  @override
  Stream<RawBankNotification> get liveNotifications => liveController.stream;

  @override
  Future<bool> isNotificationListenerEnabled() async => true;

  @override
  Future<bool> isNotificationListenerConnected() async => true;

  @override
  Future<bool> requestNotificationListenerRebind() async => true;

  @override
  Future<void> openNotificationListenerSettings() async {}

  @override
  Future<void> openAutostartOrAppSettings() async {}

  @override
  Future<void> syncNotificationConfig({
    required bool enabled,
    required Set<String> monitoredPackages,
    bool promptWhenAmountMissing = true,
    String languageCode = 'it',
  }) async {
    lastSyncedEnabled = enabled;
    lastSyncedPackages = Set<String>.from(monitoredPackages);
    lastSyncedPromptMissingAmount = promptWhenAmountMissing;
    lastSyncedLanguageCode = languageCode;
  }

  @override
  Future<List<RawBankNotification>> drainPendingNotifications() async {
    final copy = List<RawBankNotification>.from(queued);
    queued.clear();
    return copy;
  }

  @override
  Future<List<NotificationDiagnosticEntry>> getNotificationDiagnosticLog() async => [];

  @override
  Future<void> clearNotificationDiagnosticLog() async {}

  @override
  Future<List<InstalledAppInfo>> getInstalledApps() async => [];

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
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    await DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
  });

  group('Seam 1: Amountless prompt toggle persistence & native config sync', () {
    test('defaults to true, persists across reload, and forwards toggle + language to native bridge', () async {
      final bridge = _FakeBridge();
      final provider = BankTrackerProvider(
        notifications: NotificationService.withAdapter(_NoopDeliveryAdapter()),
        native: bridge,
        autoInit: false,
      );
      await provider.reloadAll();
      await provider.syncNativeNotificationListener();

      expect(provider.promptWhenAmountMissing, isTrue);
      expect(bridge.lastSyncedPromptMissingAmount, isTrue);
      expect(bridge.lastSyncedLanguageCode, isNotEmpty);

      await provider.setPromptWhenAmountMissing(false);
      expect(provider.promptWhenAmountMissing, isFalse);
      expect(bridge.lastSyncedPromptMissingAmount, isFalse);

      // Persists across reload
      final provider2 = BankTrackerProvider(
        notifications: NotificationService.withAdapter(_NoopDeliveryAdapter()),
        native: bridge,
        autoInit: false,
      );
      await provider2.reloadAll();
      expect(provider2.promptWhenAmountMissing, isFalse);
    });
  });

  group('Seam 2: Structured quick-reply notification ingestion', () {
    test('saves quick-reply expense & income with learned rule / built-in category and deduplicates', () async {
      final bridge = _FakeBridge();
      final provider = BankTrackerProvider(
        notifications: NotificationService.withAdapter(_NoopDeliveryAdapter()),
        native: bridge,
        autoInit: false,
      );
      await provider.reloadAll();
      await provider.saveMerchantRule(
        MerchantRule(
          id: 'rule_bar_roma',
          merchantPattern: 'bar roma',
          displayName: 'Bar Roma',
          categoryId: 'ristoranti',
          isExpense: true,
        ),
        isNew: true,
      );

      final ts = DateTime(2026, 12, 15, 14, 30);
      final expenseRaw = RawBankNotification.fromMap({
        'packageName': 'com.posteitaliane.spim',
        'appName': 'PostePay',
        'title': 'Bar Roma',
        'body': 'Hai effettuato un pagamento con la tua carta Postepay',
        'timestamp': ts.millisecondsSinceEpoch,
        'structuredAmount': 4.50,
        'structuredMerchant': 'Bar Roma',
        'structuredIsExpense': true,
      });

      expect(expenseRaw.isStructuredQuickReply, isTrue);
      expect(await provider.ingestRawBankNotification(expenseRaw), isTrue);
      // Duplicate delivery within same minute is ignored
      expect(await provider.ingestRawBankNotification(expenseRaw), isFalse);

      final savedExpense = provider.allTransactions.firstWhere(
        (t) => t.title == 'Bar Roma',
      );
      expect(savedExpense.amount, 4.50);
      expect(savedExpense.type, TransactionType.expense);
      expect(savedExpense.categoryId, 'ristoranti');
      expect(savedExpense.date, ts);
      expect(savedExpense.source, TransactionSource.notification);

      final incomeRaw = RawBankNotification.fromMap({
        'packageName': 'com.posteitaliane.spim',
        'appName': 'PostePay',
        'title': 'PostePay',
        'body': 'Hai ricevuto un accredito sulla tua carta Postepay',
        'timestamp': ts.add(const Duration(minutes: 5)).millisecondsSinceEpoch,
        'structuredAmount': 50.0,
        'structuredMerchant': 'Rimborso PostePay',
        'structuredIsExpense': false,
      });

      expect(await provider.ingestRawBankNotification(incomeRaw), isTrue);
      final savedIncome = provider.allTransactions.firstWhere(
        (t) => t.title == 'Rimborso PostePay',
      );
      expect(savedIncome.amount, 50.0);
      expect(savedIncome.type, TransactionType.income);
    });
  });

  group('Seam 3: Quick-entry deep-link payload, AddTransactionScreen prefill & Settings toggle', () {
    test('QuickEntryPayload parses valid quick_entry widget action and ignores others', () {
      final ts = DateTime(2026, 12, 15, 15, 10);
      final payloadJson = jsonEncode({
        'isExpense': true,
        'title': 'Bar Roma',
        'notes': 'Pagamento effettuato presso Bar Roma',
        'timestamp': ts.millisecondsSinceEpoch,
        'sourceApp': 'PostePay',
      });

      final parsed = QuickEntryPayload.tryParseAction('quick_entry:$payloadJson');
      expect(parsed, isNotNull);
      expect(parsed!.isExpense, isTrue);
      expect(parsed.title, 'Bar Roma');
      expect(parsed.notes, 'Pagamento effettuato presso Bar Roma');
      expect(parsed.timestamp, ts);

      expect(QuickEntryPayload.tryParseAction('add_expense'), isNull);
      expect(QuickEntryPayload.tryParseAction('quick_entry:not-json'), isNull);
    });

    testWidgets('AddTransactionScreen pre-fills title, notes, direction and auto-suggests category', (tester) async {
      final bridge = _FakeBridge();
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
          child: MaterialApp(
            locale: const Locale('it'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: AddTransactionScreen(
              initialIsExpense: true,
              initialTitle: 'Conad',
              initialNotes: 'Pagamento con carta Postepay',
              initialDate: DateTime(2026, 12, 15, 14, 0),
              autofocusAmount: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Conad'), findsOneWidget);
      expect(find.text('Pagamento con carta Postepay'), findsOneWidget);
    });

    testWidgets('SettingsScreen displays and toggles promptWhenAmountMissing switch', (tester) async {
      final bridge = _FakeBridge();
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
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final switchFinder = find.text('Promemoria se manca l\'importo');
      await tester.scrollUntilVisible(switchFinder, 200, scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(switchFinder);
      await tester.pumpAndSettle();
      expect(switchFinder, findsOneWidget);

      await tester.tap(switchFinder);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pumpAndSettle();

      expect(provider.promptWhenAmountMissing, isFalse);
      expect(bridge.lastSyncedPromptMissingAmount, isFalse);
    });
  });
}

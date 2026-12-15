import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:spese_app/l10n/l10n_ext.dart';
import 'package:spese_app/main.dart';
import 'package:spese_app/models/account_item.dart';
import 'package:spese_app/models/app_locale_config.dart';
import 'package:spese_app/models/bank_source_app.dart';
import 'package:spese_app/models/category_item.dart';
import 'package:spese_app/models/recurring_expense.dart';
import 'package:spese_app/models/transaction_item.dart';
import 'package:spese_app/providers/bank_tracker_provider.dart';
import 'package:spese_app/services/bank_notification_parser.dart';
import 'package:spese_app/services/database_helper.dart';
import 'package:spese_app/services/finance_engine.dart';
import 'package:spese_app/services/native_bridge_service.dart';
import 'package:spese_app/services/notification_service.dart';
import 'package:spese_app/services/reminder_planner.dart';
import 'package:spese_app/theme/app_theme.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _RecordingDeliveryAdapter implements NotificationDeliveryAdapter {
  int cancelCalls = 0;
  final List<ScheduledReminder> scheduled = [];

  @override
  Future<void> cancelAll() async {
    cancelCalls++;
    scheduled.clear();
  }

  @override
  Future<void> schedule(ScheduledReminder reminder) async {
    scheduled.add(reminder);
  }
}

class _RecordingNativeBridge implements NativeBridgeService {
  final List<Map<String, dynamic>> widgetUpdates = [];

  @override
  bool get supportsBankNotificationListener => false;

  @override
  bool get supportsApplePayShortcuts => false;

  @override
  bool get supportsAndroidHomeWidget => true;

  @override
  Stream<RawBankNotification> get liveNotifications => const Stream.empty();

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
    bool promptWhenAmountMissing = true,
    String languageCode = 'it',
  }) async {}

  @override
  Future<List<RawBankNotification>> drainPendingNotifications() async => const [];

  @override
  Future<List<NotificationDiagnosticEntry>> getNotificationDiagnosticLog() async => const [];

  @override
  Future<void> clearNotificationDiagnosticLog() async {}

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
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });
  group('Seam 1: AppLocaleConfig & MoneyFormatter', () {
    tearDown(() {
      MoneyFormatter.configure(
        localeTag: 'it_IT',
        currency: AppCurrency.eur,
      );
    });

    test('resolves explicit language preference among it, en, es, fr, de', () {
      for (final code in ['it', 'en', 'es', 'fr', 'de']) {
        final resolved = AppLocaleConfig.resolveEffectiveLocale(
          code,
          const Locale('ja'),
        );
        expect(resolved.languageCode, code);
      }
    });

    test('resolves system preference from platform locale and falls back to Italian for unsupported locales', () {
      expect(
        AppLocaleConfig.resolveEffectiveLocale('system', const Locale('en', 'GB')).languageCode,
        'en',
      );
      expect(
        AppLocaleConfig.resolveEffectiveLocale('system', const Locale('es', 'MX')).languageCode,
        'es',
      );
      expect(
        AppLocaleConfig.resolveEffectiveLocale('system', const Locale('fr', 'FR')).languageCode,
        'fr',
      );
      expect(
        AppLocaleConfig.resolveEffectiveLocale('system', const Locale('de', 'AT')).languageCode,
        'de',
      );
      expect(
        AppLocaleConfig.resolveEffectiveLocale('system', const Locale('pt', 'BR')).languageCode,
        'it',
      );
      expect(
        AppLocaleConfig.resolveEffectiveLocale(null, null).languageCode,
        'it',
      );
    });

    test('AppCurrency parses EUR, USD, GBP, CHF with EUR fallback', () {
      expect(AppCurrency.fromCode('EUR'), AppCurrency.eur);
      expect(AppCurrency.fromCode('USD'), AppCurrency.usd);
      expect(AppCurrency.fromCode('GBP'), AppCurrency.gbp);
      expect(AppCurrency.fromCode('CHF'), AppCurrency.chf);
      expect(AppCurrency.fromCode('usd'), AppCurrency.usd);
      expect(AppCurrency.fromCode('UNKNOWN'), AppCurrency.eur);
      expect(AppCurrency.fromCode(null), AppCurrency.eur);
      expect(AppCurrency.eur.symbol, '€');
      expect(AppCurrency.usd.symbol, r'$');
      expect(AppCurrency.gbp.symbol, '£');
      expect(AppCurrency.chf.symbol, 'CHF');
    });

    test('MoneyFormatter formats amounts according to active locale, currency, and discreet mode', () {
      MoneyFormatter.configure(localeTag: 'en_US', currency: AppCurrency.usd);
      expect(MoneyFormatter.format(1250.5), r'$1,250.50');
      expect(MoneyFormatter.format(42.0, showPlus: true), r'+$42.00');
      expect(MoneyFormatter.format(1250.5, discreet: true), r'•••• $');
      expect(MoneyFormatter.compact(1500, discreet: true), '••');
      expect(MoneyFormatter.compact(1500), contains(r'$'));

      MoneyFormatter.configure(localeTag: 'de_DE', currency: AppCurrency.chf);
      final chfFormatted = MoneyFormatter.format(1250.5);
      expect(chfFormatted, contains('1.250,50'));
      expect(chfFormatted, contains('CHF'));
      expect(MoneyFormatter.format(100, discreet: true), '•••• CHF');

      MoneyFormatter.configure(localeTag: 'en_US', currency: AppCurrency.gbp);
      expect(MoneyFormatter.format(99.95), '£99.95');
      expect(MoneyFormatter.format(99.95, discreet: true), '•••• £');
    });
  });

  group('Seam 2: Provider persistence, LAN Sync isolation, Widget/Reminder sync & multi-currency parser', () {
    tearDown(() async {
      MoneyFormatter.configure(localeTag: 'it_IT', currency: AppCurrency.eur);
      await DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
    });

    test('persists language and currency locally, isolates from LAN sync merge, and syncs widget & reminders', () async {
      await DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
      final delivery = _RecordingDeliveryAdapter();
      final native = _RecordingNativeBridge();

      final provider = BankTrackerProvider(
        notifications: NotificationService.withAdapter(delivery),
        native: native,
        autoInit: false,
      );
      await provider.reloadAll();

      expect(provider.languagePreference, AppLocaleConfig.systemCode);
      expect(provider.currency, AppCurrency.eur);

      await provider.setCurrentMainBalance(1500.0);
      await provider.saveRecurringExpense(
        RecurringExpense(
          id: '',
          title: 'Rent',
          amount: 500.0,
          categoryId: 'casa',
          dayOfMonth: 28,
          enableNotification: true,
          notifyDaysBefore: 2,
        ),
        isNew: true,
      );

      native.widgetUpdates.clear();
      delivery.cancelCalls = 0;

      await provider.setLanguagePreference('en');
      await provider.setCurrency(AppCurrency.usd);

      expect(provider.languagePreference, 'en');
      expect(provider.effectiveLocale.languageCode, 'en');
      expect(provider.currency, AppCurrency.usd);
      expect(MoneyFormatter.currentCurrency, AppCurrency.usd);
      expect(MoneyFormatter.currentLocaleTag, 'en_US');

      // Reminders rescheduled and Android Home Widget updated with USD & English subtitle
      expect(delivery.cancelCalls, greaterThanOrEqualTo(2));
      expect(native.widgetUpdates, isNotEmpty);
      expect(native.widgetUpdates.last['spendableFormatted'], r'$1,000.00');
      expect(native.widgetUpdates.last['subtitle'], 'Real Spendable');

      // Reload from SQLite preserves preferences
      await provider.reloadAll();
      expect(provider.languagePreference, 'en');
      expect(provider.currency, AppCurrency.usd);

      provider.dispose();
    });

    test(r'BankNotificationParser parses USD ($), GBP (£), and CHF notifications in addition to EUR (€)', () {
      final usdParsed = BankNotificationParser.parse(
        packageName: 'com.revolut.revolut',
        appName: 'Revolut',
        title: 'Card payment',
        body: r'You spent $1,250.50 at Apple Store',
        receivedAt: DateTime(2026, 12, 1, 14, 0),
        rules: const [],
        activeRecurring: const [],
        paidRecurringIdsThisMonth: const {},
      );
      expect(usdParsed, isNotNull);
      expect(usdParsed!.amount, 1250.50);
      expect(usdParsed.isExpense, isTrue);

      final gbpParsed = BankNotificationParser.parse(
        packageName: 'com.revolut.revolut',
        appName: 'Revolut',
        title: 'Payment',
        body: 'Paid £42.80 at Tesco Express',
        receivedAt: DateTime(2026, 12, 1, 14, 5),
        rules: const [],
        activeRecurring: const [],
        paidRecurringIdsThisMonth: const {},
      );
      expect(gbpParsed, isNotNull);
      expect(gbpParsed!.amount, 42.80);
      expect(gbpParsed.isExpense, isTrue);

      final chfParsed = BankNotificationParser.parse(
        packageName: 'com.transferwise.android',
        appName: 'Wise',
        title: 'Payment',
        body: "Payment of CHF 1'240.00 at Migros",
        receivedAt: DateTime(2026, 12, 1, 14, 10),
        rules: const [],
        activeRecurring: const [],
        paidRecurringIdsThisMonth: const {},
      );
      expect(chfParsed, isNotNull);
      expect(chfParsed!.amount, 1240.00);
      expect(chfParsed.isExpense, isTrue);
    });
  });

  group('Seam 3: Localized ReminderPlanner & FinanceEngine', () {
    test('FinanceEngine.computeMonthlyCashFlows formats month labels according to localeTag', () {
      final enFlows = FinanceEngine.computeMonthlyCashFlows(
        allTransactions: const [],
        initialBalance: 1000,
        currentTotalSavings: 0,
        monthsCount: 3,
        anchorDate: DateTime(2026, 6, 15),
        localeTag: 'en_US',
      );
      expect(enFlows.map((f) => f.label).toList(), ['Apr', 'May', 'Jun']);

      final deFlows = FinanceEngine.computeMonthlyCashFlows(
        allTransactions: const [],
        initialBalance: 1000,
        currentTotalSavings: 0,
        monthsCount: 3,
        anchorDate: DateTime(2026, 5, 15),
        localeTag: 'de_DE',
      );
      expect(deFlows[2].label, 'Mai');
    });

    test('ReminderPlanner.buildSchedule & findDueSoon localize titles, bodies, urgency, and currency symbol across 5 languages', () {
      final rec = RecurringExpense(
        id: 'rec_en',
        title: 'Gym',
        amount: 45.0,
        categoryId: 'salute',
        dayOfMonth: 15,
        enableNotification: true,
        notifyDaysBefore: 2,
      );

      final enScheduled = ReminderPlanner.buildSchedule(
        expenses: [rec],
        paidRecurringIdsInCurrentMonth: const {},
        linkedInstallmentCounts: const {},
        now: DateTime(2026, 12, 10, 8, 0),
        horizonMonths: 1,
        languageCode: 'en',
        currencySymbol: r'$',
      );
      expect(enScheduled.length, 1);
      expect(enScheduled.first.title, 'Upcoming fixed expense');
      expect(enScheduled.first.body, contains('In 2 days'));
      expect(enScheduled.first.body, contains(r'$'));

      final esAlerts = ReminderPlanner.findDueSoon(
        expenses: [rec],
        paidRecurringIdsInCurrentMonth: const {},
        linkedInstallmentCounts: const {},
        now: DateTime(2026, 12, 14),
        languageCode: 'es',
      );
      expect(esAlerts.length, 1);
      expect(esAlerts.first.urgencyLabel, 'Vence mañana');

      final frAlerts = ReminderPlanner.findDueSoon(
        expenses: [rec],
        paidRecurringIdsInCurrentMonth: const {},
        linkedInstallmentCounts: const {},
        now: DateTime(2026, 12, 15),
        languageCode: 'fr',
      );
      expect(frAlerts.first.urgencyLabel, "Échéance aujourd'hui");

      final deAlerts = ReminderPlanner.findDueSoon(
        expenses: [rec],
        paidRecurringIdsInCurrentMonth: const {},
        linkedInstallmentCounts: const {},
        now: DateTime(2026, 12, 13),
        languageCode: 'de',
      );
      expect(deAlerts.first.urgencyLabel, 'Fällig in 2 Tagen');
    });
  });

  group('Seam 4: End-to-end UI language & currency switching across 5 languages', () {
    testWidgets('switching language and currency updates 5 tabs, Home, and Settings live while preserving DB category names', (tester) async {
      tester.view.physicalSize = const Size(520, 1100);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      late BankTrackerProvider provider;
      await tester.runAsync(() async {
        for (final loc in ['it_IT', 'en_US', 'es_ES', 'fr_FR', 'de_DE']) {
          await initializeDateFormatting(loc, null);
        }
        await DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
        provider = BankTrackerProvider(
          notifications: NotificationService.withAdapter(_RecordingDeliveryAdapter()),
          native: _RecordingNativeBridge(),
          autoInit: false,
        );
        await provider.reloadAll();
        await provider.setLanguagePreference('it');
        await provider.setCurrentMainBalance(2000.0);
      });

      final initialCategoryNames = provider.categories.map((c) => c.name).toList();

      await tester.pumpWidget(BankTrackerApp(providerOverride: provider));
      await tester.pumpAndSettle();

      // Starts in Italian with EUR
      expect(find.text('Saldo Spendibile Reale'), findsOneWidget);
      expect(find.text('Fisse'), findsOneWidget);
      expect(find.text('Movimenti'), findsOneWidget);
      expect(find.text('Salvadanai'), findsOneWidget);
      expect(find.text('Analisi'), findsOneWidget);

      // Switch to English + USD
      await tester.runAsync(() async {
        await provider.setLanguagePreference('en');
        await provider.setCurrency(AppCurrency.usd);
      });
      await tester.pumpAndSettle();

      expect(find.text('Real Spendable Balance'), findsOneWidget);
      expect(find.text('Fixed'), findsOneWidget);
      expect(find.text('Activity'), findsOneWidget);
      expect(find.text('Savings'), findsOneWidget);
      expect(find.text('Analytics'), findsOneWidget);
      expect(find.text(r'$2,000.00'), findsWidgets);

      // Switch to Spanish
      await tester.runAsync(() async {
        await provider.setLanguagePreference('es');
      });
      await tester.pumpAndSettle();
      expect(find.text('Saldo Disponible Real'), findsOneWidget);

      // Switch to French
      await tester.runAsync(() async {
        await provider.setLanguagePreference('fr');
      });
      await tester.pumpAndSettle();
      expect(find.text('Solde Disponible Réel'), findsOneWidget);

      // Switch to German
      await tester.runAsync(() async {
        await provider.setLanguagePreference('de');
      });
      await tester.pumpAndSettle();
      expect(find.text('Verfügbares Guthaben'), findsOneWidget);

      // DB category names MUST remain untouched
      expect(provider.categories.map((c) => c.name).toList(), initialCategoryNames);

      // Now open Settings UI and verify interactive Language + Currency controls work via taps
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Italiano'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text('Italiano'));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();

      expect(provider.languagePreference, 'it');
      expect(find.text('Impostazioni'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('£ GBP'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text('£ GBP'));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();
      expect(provider.currency, AppCurrency.gbp);

      await tester.runAsync(() async {
        MoneyFormatter.configure(localeTag: 'it_IT', currency: AppCurrency.eur);
        await DatabaseHelper.instance.close();
      });
    });

    testWidgets('Analytics screen translates headings, charts, budgets, top merchants, and default categories live while preserving custom renames', (tester) async {
      tester.view.physicalSize = const Size(520, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      late BankTrackerProvider provider;
      await tester.runAsync(() async {
        for (final loc in ['it_IT', 'en_US', 'es_ES', 'fr_FR', 'de_DE']) {
          await initializeDateFormatting(loc, null);
        }
        await DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
        provider = BankTrackerProvider(
          notifications: NotificationService.withAdapter(_RecordingDeliveryAdapter()),
          native: _RecordingNativeBridge(),
          autoInit: false,
        );
        await provider.reloadAll();
        await provider.setLanguagePreference('en');
        await provider.setCurrentMainBalance(2000.0);

        final now = DateTime.now();
        await provider.addTransaction(
          title: 'Whole Foods',
          amount: 85.0,
          type: TransactionType.expense,
          categoryId: 'spesa',
          date: now,
        );
        await provider.addTransaction(
          title: 'Bistro Roma',
          amount: 42.0,
          type: TransactionType.expense,
          categoryId: 'ristoranti',
          date: now,
        );

        // User-renamed default category must keep its custom name
        final customCat = provider.categoryById('salute').copyWith(name: 'My Gym');
        await provider.saveCategory(customCat);
        await provider.addTransaction(
          title: 'Gym Club',
          amount: 30.0,
          type: TransactionType.expense,
          categoryId: 'salute',
          date: now,
        );
      });

      await tester.pumpWidget(BankTrackerApp(providerOverride: provider));
      await tester.pumpAndSettle();

      // Default account name translates to English
      expect(find.textContaining('Main Account'), findsWidgets);

      // Navigate to Analytics tab
      await tester.tap(find.text('Analytics'));
      await tester.pumpAndSettle();

      // Top KPI & Charts translated
      expect(find.text('Analytics & Insights'), findsOneWidget);
      expect(find.text('Daily avg'), findsOneWidget);
      expect(find.text('Daily expenses'), findsOneWidget);

      // Scroll to Spending by Category, Top Merchants, and Net Worth Trend
      final listFinder = find.descendant(
        of: find.byType(Scaffold).last,
        matching: find.byType(Scrollable),
      ).first;

      await tester.scrollUntilVisible(
        find.text('Spending by Category'),
        300,
        scrollable: listFinder,
      );
      await tester.pumpAndSettle();
      expect(find.text('Spending by Category'), findsOneWidget);
      expect(find.text('Total Expenses'), findsOneWidget);
      expect(find.text('Groceries & Food'), findsOneWidget);
      expect(find.text('Dining & Bars'), findsOneWidget);
      expect(find.text('My Gym'), findsOneWidget);
      // Old Italian strings must NOT appear in English mode
      expect(find.text('Spese per Categoria'), findsNothing);
      expect(find.text('Spesa & Alimentari'), findsNothing);
      expect(find.text('Ristoranti & Bar'), findsNothing);

      await tester.scrollUntilVisible(
        find.text('Top Merchants of the Month'),
        300,
        scrollable: listFinder,
      );
      await tester.pumpAndSettle();
      expect(find.text('Top Merchants of the Month'), findsOneWidget);
      expect(find.text('1 transaction • Groceries & Food'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Total Net Worth Trend'),
        300,
        scrollable: listFinder,
      );
      await tester.pumpAndSettle();
      expect(find.text('Total Net Worth Trend'), findsOneWidget);
      expect(find.text('Main account + Savings Pots'), findsOneWidget);

      // Switch to German live and confirm Analytics updates immediately
      await tester.runAsync(() async {
        await provider.setLanguagePreference('de');
      });
      await tester.pumpAndSettle();

      expect(find.text('Vermögensentwicklung'), findsOneWidget);
      expect(find.text('Hauptkonto + Spartöpfe'), findsOneWidget);
      expect(find.text('Top Händler des Monats'), findsOneWidget);

      // Unit-check localizedCategoryName & localizedAccountName helper directly across locales
      final l10nFr = lookupAppLocalizations(const Locale('fr'));
      final spesaCat = CategoryItem.defaultCategories.firstWhere((c) => c.id == 'spesa');
      expect(l10nFr.localizedCategoryName(spesaCat), 'Courses & Alimentation');
      expect(l10nFr.localizedCategoryName(spesaCat.copyWith(name: 'Perso')), 'Perso');
      final mainAcc = AccountItem(id: AccountItem.defaultAccountId, name: 'Conto Principale');
      expect(l10nFr.localizedAccountName(mainAcc), 'Compte Principal');
      expect(l10nFr.localizedAccountName(mainAcc.copyWith(name: 'Revolut')), 'Revolut');

      await tester.runAsync(() async {
        MoneyFormatter.configure(localeTag: 'it_IT', currency: AppCurrency.eur);
        await DatabaseHelper.instance.close();
      });
    });
  });
}

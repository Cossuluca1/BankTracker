import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:spese_app/l10n/generated/app_localizations.dart';
import 'package:spese_app/main.dart';
import 'package:spese_app/models/account_item.dart';
import 'package:spese_app/models/analytics_models.dart';
import 'package:spese_app/models/transaction_item.dart';
import 'package:spese_app/providers/bank_tracker_provider.dart';
import 'package:spese_app/screens/settings_screen.dart';
import 'package:spese_app/services/database_helper.dart';
import 'package:spese_app/services/finance_engine.dart';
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
  group('Seam 1: FinanceEngine.computeMonthlyBudgetStatus', () {
    test('counts only current-month expenses up to today across all accounts and respects includeFixed', () {
      final now = DateTime(2026, 12, 10, 14, 30); // 22 days remaining incl. Dec 10 (31 - 10 + 1)
      final txs = [
        // Variable expense today on main account -> included
        TransactionItem(
          id: 't1',
          title: 'Conad',
          amount: 100.0,
          type: TransactionType.expense,
          categoryId: 'spesa',
          date: DateTime(2026, 12, 10, 18, 0),
          accountId: 'main',
          isFixed: false,
        ),
        // Paid fixed expense earlier this month on second account -> included only when includeFixed=true
        TransactionItem(
          id: 't2',
          title: 'Affitto',
          amount: 400.0,
          type: TransactionType.expense,
          categoryId: 'casa',
          date: DateTime(2026, 12, 5, 9, 0),
          accountId: 'revolut',
          isFixed: true,
        ),
        // Future-dated expense later this month -> EXCLUDED
        TransactionItem(
          id: 't3',
          title: 'Regalo Natale',
          amount: 250.0,
          type: TransactionType.expense,
          categoryId: 'shopping',
          date: DateTime(2026, 12, 20, 10, 0),
          accountId: 'main',
          isFixed: false,
        ),
        // Previous month expense -> EXCLUDED
        TransactionItem(
          id: 't4',
          title: 'Novembre',
          amount: 300.0,
          type: TransactionType.expense,
          categoryId: 'spesa',
          date: DateTime(2026, 11, 28, 10, 0),
          accountId: 'main',
          isFixed: false,
        ),
        // Income, savings deposit, and account transfer -> EXCLUDED
        TransactionItem(
          id: 't5',
          title: 'Stipendio',
          amount: 2000.0,
          type: TransactionType.income,
          categoryId: 'stipendio',
          date: DateTime(2026, 12, 1),
          accountId: 'main',
        ),
        TransactionItem(
          id: 't6',
          title: 'Salvadanaio',
          amount: 150.0,
          type: TransactionType.savingsDeposit,
          categoryId: 'risparmi',
          date: DateTime(2026, 12, 3),
          accountId: 'main',
        ),
        TransactionItem(
          id: 't7',
          title: 'Giroconto',
          amount: 200.0,
          type: TransactionType.accountTransfer,
          categoryId: 'altro',
          date: DateTime(2026, 12, 4),
          accountId: 'main',
          targetAccountId: 'revolut',
        ),
      ];

      expect(
        FinanceEngine.computeMonthlyBudgetStatus(
          monthlyBudget: null,
          includeFixed: true,
          allTransactions: txs,
          now: now,
        ),
        isNull,
      );

      final withFixed = FinanceEngine.computeMonthlyBudgetStatus(
        monthlyBudget: 1000.0,
        includeFixed: true,
        allTransactions: txs,
        now: now,
      )!;
      expect(withFixed.spent, closeTo(500.0, 0.001));
      expect(withFixed.remaining, closeTo(500.0, 0.001));
      expect(withFixed.remainingDaysInMonth, 22);
      expect(withFixed.dailyAllowance, closeTo(500.0 / 22, 0.001));
      expect(withFixed.isWarning, isFalse);
      expect(withFixed.isExceeded, isFalse);

      final variableOnly = FinanceEngine.computeMonthlyBudgetStatus(
        monthlyBudget: 1000.0,
        includeFixed: false,
        allTransactions: txs,
        now: now,
      )!;
      expect(variableOnly.spent, closeTo(100.0, 0.001));
      expect(variableOnly.remaining, closeTo(900.0, 0.001));

      final exceeded = FinanceEngine.computeMonthlyBudgetStatus(
        monthlyBudget: 450.0,
        includeFixed: true,
        allTransactions: txs,
        now: now,
      )!;
      expect(exceeded.isExceeded, isTrue);
      expect(exceeded.remaining, closeTo(-50.0, 0.001));
      expect(exceeded.overspent, closeTo(50.0, 0.001));
      expect(exceeded.dailyAllowance, 0.0);
    });
  });

  group('Seam 2: Provider persistence & 80%/100% threshold alerts (OS + in-app)', () {
    setUp(() async {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      await DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
    });

    test('fires 80% and 100% alerts once per threshold per month, resets when budget raised, respects toggle', () async {
      final osAlerts = <(int, String, String)>[];
      final inAppAlerts = <MonthlyBudgetAlertEvent>[];
      final provider = BankTrackerProvider(
        notifications: NotificationService.withAdapter(
          _NoopDeliveryAdapter(),
          onImmediateNotification: ({
            required int id,
            required String title,
            required String body,
          }) async {
            osAlerts.add((id, title, body));
          },
        ),
        autoInit: false,
      );
      await provider.reloadAll();
      await provider.setLanguagePreference('it');
      final sub = provider.budgetAlertEvents.listen(inAppAlerts.add);

      // Default flags
      expect(provider.hasMonthlySpendingBudget, isFalse);
      expect(provider.monthlyBudgetIncludeFixed, isTrue);
      expect(provider.monthlyBudgetAlertsEnabled, isTrue);

      // Set monthly budget = 500€
      await provider.setMonthlySpendingBudget(amount: 500.0);
      expect(provider.hasMonthlySpendingBudget, isTrue);
      expect(osAlerts, isEmpty);

      final today = DateTime.now();

      // Add 410€ (82%) -> triggers 80% warning once
      await provider.addTransaction(
        title: 'Spesa grande',
        amount: 410.0,
        type: TransactionType.expense,
        categoryId: 'spesa',
        date: today,
      );
      expect(osAlerts.length, 1);
      expect(osAlerts.last.$1, 2001);
      expect(inAppAlerts.length, 1);
      expect(inAppAlerts.last.threshold, MonthlyBudgetThreshold.warning80);

      // Add 20€ (86%) -> must NOT fire duplicate 80% alert
      await provider.addTransaction(
        title: 'Caffè e snack',
        amount: 20.0,
        type: TransactionType.expense,
        categoryId: 'ristoranti',
        date: today,
      );
      expect(osAlerts.length, 1);
      expect(inAppAlerts.length, 1);

      // Add 90€ (520€ = 104%) -> triggers 100% exceeded once
      await provider.addTransaction(
        title: 'Cena',
        amount: 90.0,
        type: TransactionType.expense,
        categoryId: 'ristoranti',
        date: today,
      );
      expect(osAlerts.length, 2);
      expect(osAlerts.last.$1, 2002);
      expect(inAppAlerts.length, 2);
      expect(inAppAlerts.last.threshold, MonthlyBudgetThreshold.exceeded100);

      // Add another 10€ (106%) -> must NOT fire duplicate 100% alert
      await provider.addTransaction(
        title: 'Extra',
        amount: 10.0,
        type: TransactionType.expense,
        categoryId: 'altro',
        date: today,
      );
      expect(osAlerts.length, 2);

      // Raise budget to 1000€ (now 53%) -> clears threshold flags; crossing 80% later fires again
      await provider.setMonthlySpendingBudget(amount: 1000.0);
      expect(osAlerts.length, 2);
      await provider.addTransaction(
        title: 'Acquisto',
        amount: 300.0,
        type: TransactionType.expense,
        categoryId: 'shopping',
        date: today,
      );
      expect(osAlerts.length, 3);
      expect(osAlerts.last.$1, 2001);

      // Disable alerts -> crossing 100% must NOT trigger any alert
      await provider.setMonthlySpendingBudget(
        amount: 1000.0,
        alertsEnabled: false,
      );
      await provider.addTransaction(
        title: 'Oltre soglia silenziato',
        amount: 250.0,
        type: TransactionType.expense,
        categoryId: 'shopping',
        date: today,
      );
      expect(osAlerts.length, 3);

      // Reload from SQLite preserves budget and flags
      await provider.reloadAll();
      expect(provider.monthlySpendingBudget, closeTo(1000.0, 0.001));
      expect(provider.monthlyBudgetIncludeFixed, isTrue);
      expect(provider.monthlyBudgetAlertsEnabled, isFalse);

      // Clearing budget removes status
      await provider.setMonthlySpendingBudget(amount: null);
      expect(provider.hasMonthlySpendingBudget, isFalse);
      expect(provider.currentMonthBudgetStatus, isNull);

      await sub.cancel();
      provider.dispose();
    });
  });

  group('Seam 3: Home card visibility, Settings setup, dialog edit & in-app SnackBar banner', () {
    setUp(() async {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      await DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
    });

    testWidgets('card hidden when unset, configurable via Settings & Home tap, shows in-app alert banner on threshold', (tester) async {
      final provider = BankTrackerProvider(
        notifications: NotificationService.withAdapter(_NoopDeliveryAdapter()),
        autoInit: false,
      );
      await tester.runAsync(() async {
        await provider.reloadAll();
        await provider.setLanguagePreference('it');
        await provider.saveAccount(
          AccountItem(
            id: 'acc-2',
            name: 'Revolut',
            initialBalance: 300.0,
          ),
          isNew: true,
        );
        final today = DateTime.now();
        await provider.addTransaction(
          title: 'Affitto',
          amount: 400.0,
          type: TransactionType.expense,
          categoryId: 'casa',
          date: today,
          isFixed: true,
        );
        await provider.addTransaction(
          title: 'Spesa',
          amount: 100.0,
          type: TransactionType.expense,
          categoryId: 'spesa',
          date: today,
          accountId: 'acc-2',
          isFixed: false,
        );
      });

      await tester.pumpWidget(BankTrackerApp(providerOverride: provider));
      await tester.pumpAndSettle();

      // 1. Card is hidden on Home while no budget is configured
      expect(find.text('Budget Mensile'), findsNothing);

      // 2. Open Settings -> configure monthly budget = 1000€ (includeFixed default ON)
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();

      expect(find.text('Budget Mensile Massimo'), findsOneWidget);
      await tester.tap(find.text('Budget Mensile Massimo'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '1000');
      await tester.tap(find.text('Salva'));
      for (var i = 0; i < 40 && find.byType(AlertDialog).evaluate().isNotEmpty; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
        await tester.pump();
      }
      await tester.pumpAndSettle();

      // Navigate back to Home
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // 3. Card now appears on Home showing 500€ spent / 500€ remaining (50%) across all accounts
      expect(find.text('Budget Mensile'), findsOneWidget);
      expect(find.text('Rimanente spendibile'), findsOneWidget);
      expect(find.text('Incluse fisse'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);

      // 4. Tap the Home card -> turn OFF "Includi spese fisse" -> spent drops to 100€ (10%)
      await tester.tap(find.text('Budget Mensile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Includi spese fisse'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Salva'));
      for (var i = 0; i < 40 && find.byType(AlertDialog).evaluate().isNotEmpty; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
        await tester.pump();
      }
      await tester.pumpAndSettle();

      expect(find.text('Solo variabili'), findsOneWidget);
      expect(find.text('10%'), findsOneWidget);

      // 5. Adding a variable expense crossing 80% triggers floating in-app SnackBar banner
      await tester.runAsync(() async {
        await provider.addTransaction(
          title: 'Shopping',
          amount: 750.0,
          type: TransactionType.expense,
          categoryId: 'shopping',
          date: DateTime.now(),
          isFixed: false,
        );
      });
      await tester.pumpAndSettle();

      expect(find.text('85%'), findsOneWidget);
      expect(find.textContaining('Budget mensile all\'85%'), findsOneWidget);

      // Dismiss SnackBar and disable budget from Home card -> card disappears cleanly
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Budget Mensile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Budget Mensile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Disattiva'));
      for (var i = 0; i < 40 && find.byType(AlertDialog).evaluate().isNotEmpty; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
        await tester.pump();
      }
      await tester.pumpAndSettle();

      expect(find.text('Budget Mensile'), findsNothing);
    });

    testWidgets('SettingsScreen shows configured monthly budget subtitle cleanly', (tester) async {
      final provider = BankTrackerProvider(
        notifications: NotificationService.withAdapter(_NoopDeliveryAdapter()),
        autoInit: false,
      );
      await tester.runAsync(() async {
        await provider.reloadAll();
        await provider.setLanguagePreference('it');
        await provider.setMonthlySpendingBudget(
          amount: 1200.0,
          includeFixed: false,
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

      expect(find.text('Budget Mensile Massimo'), findsOneWidget);
      expect(find.textContaining('Solo variabili'), findsOneWidget);

      provider.dispose();
    });
  });
}

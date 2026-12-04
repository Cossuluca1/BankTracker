import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:spese_app/main.dart';
import 'package:spese_app/models/account_item.dart';
import 'package:spese_app/models/recurring_expense.dart';
import 'package:spese_app/models/transaction_item.dart';
import 'package:spese_app/providers/bank_tracker_provider.dart';
import 'package:spese_app/services/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('it_IT', null);
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
  });

  tearDownAll(() async {
    await DatabaseHelper.instance.close();
  });

  testWidgets('BankTracker renders 5 navigation tabs and toggles discreet mode', (tester) async {
    final provider = BankTrackerProvider(autoInit: false);
    await tester.runAsync(() async {
      await provider.reloadAll();
      await provider.setLanguagePreference('it');
    });

    await tester.pumpWidget(BankTrackerApp(providerOverride: provider));
    await tester.pumpAndSettle();

    expect(find.text('BankTracker'), findsWidgets);
    expect(find.text('Saldo Spendibile Reale'), findsOneWidget);

    // Check all 5 tabs exist
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Fisse'), findsOneWidget);
    expect(find.text('Movimenti'), findsOneWidget);
    expect(find.text('Salvadanai'), findsOneWidget);
    expect(find.text('Analisi'), findsOneWidget);

    // Toggle discreet mode
    expect(find.byIcon(Icons.visibility_outlined), findsWidgets);
    await tester.runAsync(() async {
      await provider.toggleDiscreetMode();
    });
    await tester.pumpAndSettle();
    expect(find.text('•••• €'), findsWidgets);

    // Switch to Salvadanai tab
    await tester.tap(find.text('Salvadanai'));
    await tester.pumpAndSettle();
    expect(find.text('Salvadanai & Risparmi'), findsOneWidget);

    // Switch to Analisi tab
    await tester.tap(find.text('Analisi'));
    await tester.pumpAndSettle();
    expect(find.text('Analisi & Trend'), findsOneWidget);
  });

  test('createFixedExpenseFromTransaction handles both recurring and finite installment modes cleanly', () async {
    await DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
    final provider = BankTrackerProvider(autoInit: false);
    await provider.reloadAll();
    await provider.setInitialBalance(2000.0);

    // 1. Add 3-rate installment plan (100€/mo x 3) with 1st installment ALREADY PAID this month
    await provider.createFixedExpenseFromTransaction(
      title: 'PayPal 3 Rate',
      amount: 100.0,
      categoryId: 'shopping',
      date: DateTime.now(),
      totalInstallments: 3,
      reserveAllRemaining: true,
      alreadyPaidThisMonth: true,
    );

    // Paid 100 -> bank balance = 1900; 2 remaining installments (200) reserved -> spendable = 1700
    expect(provider.currentMainBalance, 1900.0);
    expect(provider.liveRecurringReserve.pendingThisMonth, 0.0);
    expect(provider.liveRecurringReserve.futureMultiplierReserve, 200.0);
    expect(provider.spendableBalance, 1700.0);

    // 2. Toggle reserveAllRemaining OFF (like a long loan) -> spendable jumps to 1900
    await provider.toggleRecurringReserveAll(provider.recurringExpenses.first, false);
    expect(provider.liveRecurringReserve.futureMultiplierReserve, 0.0);
    expect(provider.spendableBalance, 1900.0);

    // 3. Turn reserveAllRemaining back ON and bump totalInstallments 3 -> 4 (3 remaining = 300€)
    await provider.toggleRecurringReserveAll(provider.recurringExpenses.first, true);
    await provider.updateRecurringInstallments(provider.recurringExpenses.first, 4);
    expect(provider.liveRecurringReserve.futureMultiplierReserve, 300.0);
    expect(provider.spendableBalance, 1600.0);

    // 4. Add infinite monthly recurring bill (500€) NOT paid yet this month
    await provider.createFixedExpenseFromTransaction(
      title: 'Affitto',
      amount: 500.0,
      categoryId: 'casa',
      date: DateTime.now(),
      totalInstallments: null,
      alreadyPaidThisMonth: false,
    );
    expect(provider.currentMainBalance, 1900.0);
    expect(provider.liveRecurringReserve.pendingThisMonth, 500.0);
    expect(provider.spendableBalance, 1100.0);
    expect(provider.recurringExpenses.every((r) => r.autoInsert == false), isTrue);

    // 5. Decrease installment plan totalInstallments 4 -> 1 (equals paidCount 1 -> completes & releases 300€ reserve!)
    final paypal = provider.recurringExpenses.firstWhere((r) => r.title == 'PayPal 3 Rate');
    await provider.updateRecurringInstallments(paypal, 1);
    final completedPaypal = provider.recurringById(paypal.id)!;
    expect(completedPaypal.totalInstallments, 1);
    expect(completedPaypal.isInstallment, isTrue);
    expect(completedPaypal.isCompleted(provider.linkedInstallmentCounts[paypal.id] ?? 0), isTrue);
    expect(provider.liveRecurringReserve.futureMultiplierReserve, 0.0);
    expect(provider.spendableBalance, 1400.0);

    // 6. Reopen completed installment plan 1 -> 2 (adds 1 remaining installment of 100€)
    await provider.updateRecurringInstallments(completedPaypal, 2);
    final reopenedPaypal = provider.recurringById(paypal.id)!;
    expect(reopenedPaypal.totalInstallments, 2);
    expect(reopenedPaypal.isCompleted(provider.linkedInstallmentCounts[paypal.id] ?? 0), isFalse);
    expect(provider.liveRecurringReserve.futureMultiplierReserve, 100.0);
    expect(provider.spendableBalance, 1300.0);

    // 7. Future one-off expenses: <= 40 days affects only spendable, > 40 days affects neither
    final now = DateTime.now();
    await provider.addTransaction(
      title: 'Spesa tra 10gg',
      amount: 150.0,
      type: TransactionType.expense,
      categoryId: 'spesa',
      date: DateTime(now.year, now.month, now.day + 10),
    );
    await provider.addTransaction(
      title: 'Spesa tra 50gg',
      amount: 400.0,
      type: TransactionType.expense,
      categoryId: 'spesa',
      date: DateTime(now.year, now.month, now.day + 50),
    );
    expect(provider.currentMainBalance, 1900.0);
    expect(provider.futureExpensesReserve, 150.0);
    expect(provider.spendableBalance, 1150.0);

    // 8. Setting actual card balance keeps future transactions out of Conto Principale
    await provider.setCurrentMainBalance(2500.0);
    expect(provider.currentMainBalance, 2500.0);
    expect(provider.spendableBalance, 1750.0);
  });

  test('DB migration v3 -> v4 disables autoInsert on existing recurring expenses', () async {
    final tmpDir = await Directory.systemTemp.createTemp('banktracker_mig_');
    final dbPath = '${tmpDir.path}/legacy_v3.db';
    try {
      // Create a v3 database with an existing recurring expense having autoInsert = 1
      final legacyDb = await openDatabase(
        dbPath,
        version: 3,
        onCreate: (db, version) async {
          await db.execute('CREATE TABLE app_settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)');
          await db.execute('''
            CREATE TABLE recurring_expenses (
              id TEXT PRIMARY KEY,
              title TEXT NOT NULL,
              merchantPattern TEXT,
              amount REAL NOT NULL,
              categoryId TEXT NOT NULL,
              dayOfMonth INTEGER NOT NULL,
              multiplier INTEGER NOT NULL DEFAULT 1,
              totalInstallments INTEGER,
              initialPaidInstallments INTEGER NOT NULL DEFAULT 0,
              reserveAllRemaining INTEGER NOT NULL DEFAULT 1,
              autoInsert INTEGER NOT NULL DEFAULT 1,
              enableNotification INTEGER NOT NULL DEFAULT 1,
              notifyDaysBefore INTEGER NOT NULL DEFAULT 1,
              isActive INTEGER NOT NULL DEFAULT 1,
              notes TEXT,
              createdAt TEXT NOT NULL
            )
          ''');
          await db.insert('recurring_expenses', {
            'id': 'rec_legacy',
            'title': 'Affitto Legacy',
            'amount': 500.0,
            'categoryId': 'casa',
            'dayOfMonth': 5,
            'multiplier': 1,
            'autoInsert': 1,
            'enableNotification': 1,
            'notifyDaysBefore': 2,
            'isActive': 1,
            'createdAt': DateTime(2026, 1, 1).toIso8601String(),
          });
        },
      );
      await legacyDb.close();

      await DatabaseHelper.setTestDatabasePath(dbPath);
      final expenses = await DatabaseHelper.instance.getRecurringExpenses();
      expect(expenses.length, 1);
      expect(expenses.first.id, 'rec_legacy');
      expect(expenses.first.autoInsert, isFalse);
    } finally {
      await DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
      if (await tmpDir.exists()) {
        await tmpDir.delete(recursive: true);
      }
    }
  });

  test('Multi-account workflow, Giroconto, deleteAccount reassignment, and monthly variable budgets', () async {
    await DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
    final provider = BankTrackerProvider(autoInit: false);
    await provider.reloadAll();
    await provider.setInitialBalance(1000.0);

    // 1. Add a second account (PostePay) with 250€ initial balance
    await provider.saveAccount(
      AccountItem(
        id: '',
        name: 'PostePay',
        iconKey: 'credit_card',
        colorValue: 0xFF0284C7,
        initialBalance: 250.0,
      ),
      isNew: true,
    );
    expect(provider.accounts.length, 2);
    final mainAcc = provider.defaultAccount;
    final postepay = provider.accounts.firstWhere((a) => a.name == 'PostePay');

    // 2. Add variable expenses on both accounts + a fixed expense on main
    final now = DateTime.now();
    await provider.addTransaction(
      title: 'Trattoria',
      amount: 100.0,
      type: TransactionType.expense,
      categoryId: 'ristoranti',
      date: now,
      accountId: mainAcc.id,
    );
    await provider.addTransaction(
      title: 'Pizzeria',
      amount: 50.0,
      type: TransactionType.expense,
      categoryId: 'ristoranti',
      date: now,
      accountId: postepay.id,
    );
    await provider.addTransaction(
      title: 'Mensa Fissa',
      amount: 400.0,
      type: TransactionType.expense,
      categoryId: 'ristoranti',
      date: now,
      accountId: mainAcc.id,
      isFixed: true,
    );

    // 3. Giroconto 200€ from main -> PostePay
    await provider.addAccountTransfer(
      fromAccountId: mainAcc.id,
      toAccountId: postepay.id,
      amount: 200.0,
      date: now,
    );

    // main: 1000 - 100 - 400 - 200 = 300; postepay: 250 - 50 + 200 = 400; combined = 700
    expect(provider.balanceForAccount(mainAcc.id), 300.0);
    expect(provider.balanceForAccount(postepay.id), 400.0);
    expect(provider.currentMainBalance, 700.0);

    // 4. Home account filter toggles activeHomeBalance
    provider.setSelectedHomeAccount(postepay.id);
    expect(provider.activeHomeBalance, 400.0);
    provider.setSelectedHomeAccount(null);
    expect(provider.activeHomeBalance, 700.0);

    // 5. Variable budget on Ristoranti = 160€ -> spentVariable = 150€ (400€ fixed ignored!) -> 93.75% warning
    final restCat = provider.categoryById('ristoranti');
    await provider.setCategoryMonthlyBudget(restCat, 160.0);
    expect(provider.currentMonthCategoryBudgets.length, 1);
    final status = provider.currentMonthCategoryBudgets.first;
    expect(status.spentVariable, 150.0);
    expect(status.isWarning, isTrue);
    expect(status.isExceeded, isFalse);
    expect(provider.currentMonthBudgetAlerts.length, 1);

    // 6. Deleting PostePay reassigns its 50€ expense to main and removes the self-transfer
    final deleted = await provider.deleteAccount(postepay.id);
    expect(deleted, isTrue);
    expect(provider.accounts.length, 1);
    expect(
      provider.allTransactions.where((t) => t.isAccountTransfer),
      isEmpty,
    );
    expect(
      provider.allTransactions.every((t) => t.accountId == mainAcc.id),
      isTrue,
    );
  });

  test('DB migration v4 -> v5 seeds default account from app_settings and preserves legacy rows', () async {
    final tmpDir = await Directory.systemTemp.createTemp('banktracker_mig_v5_');
    final dbPath = '${tmpDir.path}/legacy_v4.db';
    try {
      final legacyDb = await openDatabase(
        dbPath,
        version: 4,
        onCreate: (db, version) async {
          await db.execute('CREATE TABLE app_settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)');
          await db.execute('''
            CREATE TABLE categories (
              id TEXT PRIMARY KEY,
              name TEXT NOT NULL,
              iconKey TEXT NOT NULL,
              colorValue INTEGER NOT NULL,
              isIncome INTEGER NOT NULL DEFAULT 0,
              isSystem INTEGER NOT NULL DEFAULT 0,
              sortOrder INTEGER NOT NULL DEFAULT 0
            )
          ''');
          await db.execute('''
            CREATE TABLE recurring_expenses (
              id TEXT PRIMARY KEY,
              title TEXT NOT NULL,
              merchantPattern TEXT,
              amount REAL NOT NULL,
              categoryId TEXT NOT NULL,
              dayOfMonth INTEGER NOT NULL,
              multiplier INTEGER NOT NULL DEFAULT 1,
              totalInstallments INTEGER,
              initialPaidInstallments INTEGER NOT NULL DEFAULT 0,
              reserveAllRemaining INTEGER NOT NULL DEFAULT 1,
              autoInsert INTEGER NOT NULL DEFAULT 0,
              enableNotification INTEGER NOT NULL DEFAULT 1,
              notifyDaysBefore INTEGER NOT NULL DEFAULT 1,
              isActive INTEGER NOT NULL DEFAULT 1,
              notes TEXT,
              createdAt TEXT NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE transactions (
              id TEXT PRIMARY KEY,
              title TEXT NOT NULL,
              merchantKey TEXT NOT NULL,
              amount REAL NOT NULL,
              type TEXT NOT NULL DEFAULT 'expense',
              categoryId TEXT NOT NULL,
              date TEXT NOT NULL,
              recurringExpenseId TEXT,
              savingsPotId TEXT,
              isFixed INTEGER NOT NULL DEFAULT 0,
              source TEXT NOT NULL DEFAULT 'manual',
              sourceApp TEXT,
              notes TEXT,
              externalHash TEXT,
              remindDaysBefore INTEGER
            )
          ''');
          await db.insert('app_settings', {'key': 'account_name', 'value': 'BPER Luca'});
          await db.insert('app_settings', {'key': 'initial_balance', 'value': '1234.5'});
          await db.insert('categories', {
            'id': 'spesa',
            'name': 'Spesa',
            'iconKey': 'shopping_cart',
            'colorValue': 0xFF10B981,
            'isIncome': 0,
            'isSystem': 1,
            'sortOrder': 1,
          });
          await db.insert('recurring_expenses', {
            'id': 'rec_v4',
            'title': 'Affitto v4',
            'amount': 600.0,
            'categoryId': 'spesa',
            'dayOfMonth': 5,
            'createdAt': DateTime(2026, 1, 1).toIso8601String(),
          });
          await db.insert('transactions', {
            'id': 'tx_v4',
            'title': 'Conad v4',
            'merchantKey': 'conad v4',
            'amount': 35.0,
            'type': 'expense',
            'categoryId': 'spesa',
            'date': DateTime(2026, 11, 1).toIso8601String(),
          });
        },
      );
      await legacyDb.close();

      await DatabaseHelper.setTestDatabasePath(dbPath);
      final accounts = await DatabaseHelper.instance.getAccounts();
      expect(accounts.length, 1);
      expect(accounts.first.id, AccountItem.defaultAccountId);
      expect(accounts.first.name, 'BPER Luca');
      expect(accounts.first.initialBalance, 1234.5);
      expect(accounts.first.isDefault, isTrue);

      final txs = await DatabaseHelper.instance.getAllTransactions();
      expect(txs.length, 1);
      expect(txs.first.accountId, AccountItem.defaultAccountId);

      final recs = await DatabaseHelper.instance.getRecurringExpenses();
      expect(recs.length, 1);
      expect(recs.first.accountId, AccountItem.defaultAccountId);

      final cats = await DatabaseHelper.instance.getCategories();
      expect(cats.first.monthlyBudget, isNull);
    } finally {
      await DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
      if (await tmpDir.exists()) {
        await tmpDir.delete(recursive: true);
      }
    }
  });

  testWidgets('Periodic recurring expense persists in DB v6 and renders in Prossime scadenze periodiche section', (tester) async {
    tester.view.physicalSize = const Size(520, 1100);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime.now();
    final futureAnchor = DateTime(now.year, now.month + 4, 15);

    late BankTrackerProvider provider;
    await tester.runAsync(() async {
      await DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
      provider = BankTrackerProvider(autoInit: false);
      await provider.reloadAll();
      await provider.setLanguagePreference('it');
      await provider.setCurrentMainBalance(2000.0);

      await provider.saveRecurringExpense(
        RecurringExpense(
          id: '',
          title: 'Bollo Auto Annuale',
          amount: 250.0,
          categoryId: 'trasporti',
          dayOfMonth: 15,
          intervalMonths: 12,
          anchorYear: futureAnchor.year,
          anchorMonth: futureAnchor.month,
          notifyDaysBefore: 15,
        ),
        isNew: true,
      );
    });

    // 4 months away -> must NOT deduct from Spendable Balance yet
    expect(provider.recurringExpenses.length, 1);
    expect(provider.recurringExpenses.first.intervalMonths, 12);
    expect(provider.recurringExpenses.first.anchorYear, futureAnchor.year);
    expect(provider.recurringExpenses.first.anchorMonth, futureAnchor.month);
    expect(provider.spendableBalance, 2000.0);

    await tester.pumpWidget(BankTrackerApp(providerOverride: provider));
    await tester.pumpAndSettle();

    // Navigate to Fisse tab
    await tester.tap(find.text('Fisse'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Prossime scadenze periodiche'), findsOneWidget);
    expect(find.text('Bollo Auto Annuale'), findsOneWidget);
    expect(find.text('ogni anno'), findsOneWidget);

    await tester.runAsync(() => DatabaseHelper.instance.close());
  });

  testWidgets('Compact 360px phone with 1.35x text scale & dark mode renders all tabs without overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    late BankTrackerProvider provider;
    await tester.runAsync(() async {
      await DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
      provider = BankTrackerProvider(autoInit: false);
      await provider.reloadAll();
      await provider.setLanguagePreference('it');
      await provider.setThemeMode(ThemeMode.dark);
      await provider.setCurrentMainBalance(1850.0);
      await provider.addTransaction(
        title: 'Supermercato Conad',
        amount: 64.50,
        type: TransactionType.expense,
        categoryId: 'spesa',
        date: DateTime.now(),
      );
    });

    await tester.pumpWidget(BankTrackerApp(providerOverride: provider));
    await tester.pumpAndSettle();

    // Home renders cleanly at 360px & 1.35x text scale
    expect(find.text('Saldo Spendibile Reale'), findsOneWidget);

    // Switch across all remaining tabs and verify zero layout exceptions
    final navBar = find.byType(NavigationBar);
    for (final tab in ['Fisse', 'Movimenti', 'Salvadanai', 'Analisi']) {
      await tester.tap(find.descendant(of: navBar, matching: find.text(tab)));
      await tester.pumpAndSettle();
    }

    // Verify Analytics 2+1 compact layout shows daily average strip
    expect(find.text('Media / giorno'), findsOneWidget);

    // Verify Transactions search clear button appears and clears query
    await tester.tap(find.descendant(of: navBar, matching: find.text('Movimenti')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Conad');
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.close_rounded), findsNothing);

    expect(tester.takeException(), isNull);
    await tester.runAsync(() => DatabaseHelper.instance.close());
  });

  testWidgets('Home upcoming fixed section includes active installment plans even after 3 bills or after paying current month installment', (tester) async {
    await DatabaseHelper.setTestDatabasePath(inMemoryDatabasePath);
    final provider = BankTrackerProvider(autoInit: false);
    final now = DateTime.now();

    await tester.runAsync(() async {
      await provider.reloadAll();
      await provider.setLanguagePreference('it');
      // 3 unpaid monthly bills earlier in the month
      for (int i = 1; i <= 3; i++) {
        await provider.saveRecurringExpense(
          RecurringExpense(
            id: '',
            title: 'Spesa Fissa $i',
            amount: 50.0 * i,
            categoryId: 'casa',
            dayOfMonth: i,
          ),
          isNew: true,
        );
      }
      // An active 3-installment plan whose 1st installment was ALREADY paid this month (1/3)
      await provider.createFixedExpenseFromTransaction(
        title: 'PayPal 3 Rate',
        amount: 90.0,
        categoryId: 'shopping',
        date: now,
        totalInstallments: 3,
        reserveAllRemaining: true,
        alreadyPaidThisMonth: true,
      );
      // Another active installment plan not yet paid this month (0/4)
      await provider.saveRecurringExpense(
        RecurringExpense(
          id: '',
          title: 'Klarna 4 Rate',
          amount: 45.0,
          categoryId: 'shopping',
          dayOfMonth: 28,
          totalInstallments: 4,
        ),
        isNew: true,
      );
    });

    await tester.pumpWidget(BankTrackerApp(providerOverride: provider));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('PayPal 3 Rate'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('PayPal 3 Rate'), findsWidgets);
    expect(find.text('1/3'), findsOneWidget);
    expect(find.text('Klarna 4 Rate'), findsOneWidget);
    expect(find.text('0/4'), findsOneWidget);
  });
}

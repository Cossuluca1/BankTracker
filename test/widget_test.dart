import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:spese_app/main.dart';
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
}

import 'package:flutter_test/flutter_test.dart';
import 'package:spese_app/models/account_item.dart';
import 'package:spese_app/models/category_item.dart';
import 'package:spese_app/models/recurring_expense.dart';
import 'package:spese_app/models/savings_pot.dart';
import 'package:spese_app/models/transaction_item.dart';
import 'package:spese_app/services/finance_engine.dart';

void main() {
  group('RecurringExpense: Infinite Monthly vs Finite Installments (A Rate)', () {
    test('clamps day 31 to Feb 28/29 and Apr 30', () {
      final rec = RecurringExpense(
        id: 'r1',
        title: 'Affitto',
        amount: 500,
        categoryId: 'casa',
        dayOfMonth: 31,
      );
      expect(rec.dueDateForMonth(2026, 2), DateTime(2026, 2, 28));
      expect(rec.dueDateForMonth(2024, 2), DateTime(2024, 2, 29));
      expect(rec.dueDateForMonth(2026, 4), DateTime(2026, 4, 30));
    });

    test('infinite monthly recurring reserves 1x before payment and 0 after payment', () {
      final rent = RecurringExpense(
        id: 'rent',
        title: 'Affitto',
        amount: 500.0,
        categoryId: 'casa',
        dayOfMonth: 5,
      );
      expect(rent.isInfiniteRecurring, isTrue);

      final before = FinanceEngine.computeRecurringReserve(
        recurringExpenses: [rent],
        paidRecurringIds: const {},
      );
      expect(before.pendingThisMonth, 500.0);
      expect(before.futureMultiplierReserve, 0.0);
      expect(
        FinanceEngine.computeSpendableBalance(
          currentMainBalance: 2000.0,
          recurringReserve: before,
        ),
        1500.0,
      );

      final after = FinanceEngine.computeRecurringReserve(
        recurringExpenses: [rent],
        paidRecurringIds: const {'rent'},
      );
      expect(after.pendingThisMonth, 0.0);
      expect(after.futureMultiplierReserve, 0.0);
      expect(
        FinanceEngine.computeSpendableBalance(
          currentMainBalance: 1500.0,
          recurringReserve: after,
        ),
        1500.0,
      );
    });

    test('3-installment plan (100€ x 3) reserves full 300€ cleanly across all 3 months and completes at 3/3', () {
      final paypal3 = RecurringExpense(
        id: 'pp3',
        title: 'PayPal 3 Rate',
        amount: 100.0,
        categoryId: 'shopping',
        dayOfMonth: 10,
        totalInstallments: 3,
        reserveAllRemaining: true,
      );

      // Month 1 BEFORE paying (0/3 paid, balance 1000€): pending=100 + future=200 = 300 -> spendable 700€
      final m1Before = FinanceEngine.computeRecurringReserve(
        recurringExpenses: [paypal3],
        paidRecurringIds: const {},
        linkedCountsByRecurringId: const {'pp3': 0},
      );
      expect(m1Before.pendingThisMonth, 100.0);
      expect(m1Before.futureMultiplierReserve, 200.0);
      expect(
        FinanceEngine.computeSpendableBalance(
          currentMainBalance: 1000.0,
          recurringReserve: m1Before,
        ),
        700.0,
      );

      // Month 1 AFTER paying 1st installment (1/3 paid, balance 900€): pending=0 + future=200 -> spendable STILL 700€!
      final m1After = FinanceEngine.computeRecurringReserve(
        recurringExpenses: [paypal3],
        paidRecurringIds: const {'pp3'},
        linkedCountsByRecurringId: const {'pp3': 1},
      );
      expect(m1After.pendingThisMonth, 0.0);
      expect(m1After.futureMultiplierReserve, 200.0);
      expect(
        FinanceEngine.computeSpendableBalance(
          currentMainBalance: 900.0,
          recurringReserve: m1After,
        ),
        700.0,
      );

      // Month 2 BEFORE paying (1/3 paid, balance 900€): pending=100 + future=100 -> spendable STILL 700€!
      final m2Before = FinanceEngine.computeRecurringReserve(
        recurringExpenses: [paypal3],
        paidRecurringIds: const {},
        linkedCountsByRecurringId: const {'pp3': 1},
      );
      expect(m2Before.pendingThisMonth, 100.0);
      expect(m2Before.futureMultiplierReserve, 100.0);
      expect(
        FinanceEngine.computeSpendableBalance(
          currentMainBalance: 900.0,
          recurringReserve: m2Before,
        ),
        700.0,
      );

      // Month 3 AFTER paying final 3rd installment (3/3 paid, balance 700€): COMPLETED! pending=0, future=0 -> spendable STILL 700€!
      expect(paypal3.isCompleted(3), isTrue);
      final m3After = FinanceEngine.computeRecurringReserve(
        recurringExpenses: [paypal3],
        paidRecurringIds: const {'pp3'},
        linkedCountsByRecurringId: const {'pp3': 3},
      );
      expect(m3After.pendingThisMonth, 0.0);
      expect(m3After.futureMultiplierReserve, 0.0);
      expect(
        FinanceEngine.computeSpendableBalance(
          currentMainBalance: 700.0,
          recurringReserve: m3After,
        ),
        700.0,
      );
    });

    test('long installment plan with reserveAllRemaining = false reserves only current month', () {
      final loan = RecurringExpense(
        id: 'loan',
        title: 'Finanziamento Auto',
        amount: 250.0,
        categoryId: 'trasporti',
        dayOfMonth: 15,
        totalInstallments: 24,
        initialPaidInstallments: 4,
        reserveAllRemaining: false,
      );

      expect(loan.remainingCount(0), 20);
      expect(loan.remainingAmount(0), 5000.0);

      final res = FinanceEngine.computeRecurringReserve(
        recurringExpenses: [loan],
        paidRecurringIds: const {},
        linkedCountsByRecurringId: const {},
      );
      expect(res.pendingThisMonth, 250.0);
      expect(res.futureMultiplierReserve, 0.0);
      expect(
        FinanceEngine.computeSpendableBalance(
          currentMainBalance: 2000.0,
          recurringReserve: res,
        ),
        1750.0,
      );
    });

    test('supports 1-installment plan and defaults autoInsert to false', () {
      final oneShot = RecurringExpense(
        id: 'one1',
        title: 'Rata Singola',
        amount: 150.0,
        categoryId: 'shopping',
        dayOfMonth: 10,
        totalInstallments: 1,
      );

      expect(oneShot.autoInsert, isFalse);
      expect(oneShot.isInstallment, isTrue);
      expect(oneShot.totalInstallments, 1);
      expect(oneShot.remainingCount(0), 1);
      expect(oneShot.isCompleted(0), isFalse);
      expect(oneShot.isCompleted(1), isTrue);

      final before = FinanceEngine.computeRecurringReserve(
        recurringExpenses: [oneShot],
        paidRecurringIds: const {},
        linkedCountsByRecurringId: const {},
      );
      expect(before.pendingThisMonth, 150.0);
      expect(before.futureMultiplierReserve, 0.0);

      final after = FinanceEngine.computeRecurringReserve(
        recurringExpenses: [oneShot],
        paidRecurringIds: const {'one1'},
        linkedCountsByRecurringId: const {'one1': 1},
      );
      expect(after.pendingThisMonth, 0.0);
      expect(after.futureMultiplierReserve, 0.0);
    });
  });

  group('Actual Card Balance vs Future Expenses (40-day window)', () {
    test('Conto Principale excludes future transactions while Spendable deducts future expenses within 40 days', () {
      final now = DateTime(2026, 11, 24, 15, 30);
      final upTo = FinanceEngine.endOfTodayExclusive(now);

      final txs = [
        // Past expense
        TransactionItem(
          id: 'past',
          title: 'Spesa ieri',
          amount: 100.0,
          type: TransactionType.expense,
          categoryId: 'spesa',
          date: DateTime(2026, 11, 23, 18, 0),
        ),
        // Today expense (late evening still counts as today)
        TransactionItem(
          id: 'today',
          title: 'Cena oggi',
          amount: 50.0,
          type: TransactionType.expense,
          categoryId: 'ristoranti',
          date: DateTime(2026, 11, 24, 22, 0),
        ),
        // Future expense +5 days (within 40d)
        TransactionItem(
          id: 'fut5',
          title: 'Visita tra 5gg',
          amount: 80.0,
          type: TransactionType.expense,
          categoryId: 'salute',
          date: DateTime(2026, 11, 29, 10, 0),
        ),
        // Future expense exactly +40 days (inclusive boundary)
        TransactionItem(
          id: 'fut40',
          title: 'Assicurazione +40gg',
          amount: 120.0,
          type: TransactionType.expense,
          categoryId: 'trasporti',
          date: DateTime(2027, 1, 3, 23, 0),
        ),
        // Future expense +41 days (outside 40d window)
        TransactionItem(
          id: 'fut41',
          title: 'Viaggio +41gg',
          amount: 500.0,
          type: TransactionType.expense,
          categoryId: 'svago',
          date: DateTime(2027, 1, 4, 9, 0),
        ),
        // Future income +3 days (should not inflate card balance or spendable)
        TransactionItem(
          id: 'inc3',
          title: 'Rimborso futuro',
          amount: 300.0,
          type: TransactionType.income,
          categoryId: 'altro',
          date: DateTime(2026, 11, 27, 9, 0),
        ),
      ];

      // Card balance: 1000 - 100 - 50 = 850 (ignores all future txs)
      final mainBalance = FinanceEngine.computeMainBalance(
        initialBalance: 1000.0,
        allTransactions: txs,
        upToExclusive: upTo,
      );
      expect(mainBalance, 850.0);

      // Future expenses within 40 days: 80 + 120 = 200 (ignores +41d and future income)
      final future40 = FinanceEngine.computeFutureExpensesWithinDays(
        allTransactions: txs,
        now: now,
      );
      expect(future40, 200.0);

      // Spendable: 850 - 0 recurring - 200 future40 = 650
      final spendable = FinanceEngine.computeSpendableBalance(
        currentMainBalance: mainBalance,
        recurringReserve: const RecurringReserveBreakdown(
          monthlyPlannedTotal: 0,
          paidThisMonth: 0,
          pendingThisMonth: 0,
          futureMultiplierReserve: 0,
        ),
        futurePlannedExpenses: future40,
      );
      expect(spendable, 650.0);

      // Solving initial balance for desired card balance of 1200 ignores future txs
      final solvedInitial = FinanceEngine.solveInitialBalanceForCurrent(
        desiredCurrentBalance: 1200.0,
        allTransactions: txs,
        upToExclusive: upTo,
      );
      expect(
        FinanceEngine.computeMainBalance(
          initialBalance: solvedInitial,
          allTransactions: txs,
          upToExclusive: upTo,
        ),
        1200.0,
      );
    });
  });

  group('Continuous Main Balance, Savings Pots & Analytics', () {
    test('continuous balance carries across months and savings transfers do not count as expenses', () {
      final txs = [
        TransactionItem(
          id: 't1',
          title: 'Stipendio Ott',
          amount: 2000,
          type: TransactionType.income,
          categoryId: 'stipendio',
          date: DateTime(2026, 10, 1),
        ),
        TransactionItem(
          id: 't2',
          title: 'Affitto Ott',
          amount: 500,
          type: TransactionType.expense,
          isFixed: true,
          recurringExpenseId: 'rent',
          categoryId: 'casa',
          date: DateTime(2026, 10, 5),
        ),
        TransactionItem(
          id: 't3',
          title: 'Versamento Fondo Emergenze',
          amount: 300,
          type: TransactionType.savingsDeposit,
          categoryId: 'risparmi',
          savingsPotId: 'pot1',
          date: DateTime(2026, 10, 10),
        ),
        TransactionItem(
          id: 't4',
          title: 'Conad',
          amount: 100,
          type: TransactionType.expense,
          categoryId: 'spesa',
          date: DateTime(2026, 11, 2),
        ),
      ];

      final mainBalance = FinanceEngine.computeMainBalance(
        initialBalance: 1000,
        allTransactions: txs,
      );
      expect(mainBalance, 2100.0);

      final octSummary = FinanceEngine.computeMonthSummary(
        monthTransactions: FinanceEngine.filterByMonth(txs, 2026, 10),
        recurringExpenses: const [],
        paidRecurringIdsInMonth: const {},
        includePendingFixed: false,
      );
      expect(octSummary.totalRealExpenses, 500.0);
      expect(octSummary.savingsDeposited, 300.0);

      final totalSavings = FinanceEngine.computeTotalSavings([
        SavingsPot(id: 'pot1', name: 'Emergenze', balance: 300),
      ]);
      expect(mainBalance + totalSavings, 2400.0);
    });

    test('computes category stats, previous month delta, and top merchants', () {
      final txs = [
        TransactionItem(
          id: '1',
          title: 'Conad',
          amount: 100,
          type: TransactionType.expense,
          categoryId: 'spesa',
          date: DateTime(2026, 10, 10),
        ),
        TransactionItem(
          id: '2',
          title: 'Conad',
          amount: 80,
          type: TransactionType.expense,
          categoryId: 'spesa',
          date: DateTime(2026, 11, 4),
        ),
        TransactionItem(
          id: '3',
          title: 'Conad',
          amount: 70,
          type: TransactionType.expense,
          categoryId: 'spesa',
          date: DateTime(2026, 11, 10),
        ),
        TransactionItem(
          id: '4',
          title: 'Amazon',
          amount: 50,
          type: TransactionType.expense,
          categoryId: 'shopping',
          date: DateTime(2026, 11, 8),
        ),
      ];

      final catStats = FinanceEngine.computeCategoryStats(
        allTransactions: txs,
        categories: CategoryItem.defaultCategories,
        year: 2026,
        month: 11,
        now: DateTime(2026, 11, 10),
      );

      expect(catStats.length, 2);
      expect(catStats.first.category.id, 'spesa');
      expect(catStats.first.total, 150.0);
      expect(catStats.first.previousMonthTotal, 100.0);
      expect(catStats.first.deltaPercent, closeTo(50.0, 0.01));
      expect(catStats.first.dailyAverage, closeTo(15.0, 0.01));

      final top = FinanceEngine.computeTopMerchants(
        transactions: FinanceEngine.filterByMonth(txs, 2026, 11),
      );
      expect(top.first.merchantName, 'Conad');
      expect(top.first.total, 150.0);
      expect(top.first.count, 2);
    });
  });

  group('Multi-Account Balances, Giroconti & Monthly Variable Budgets', () {
    test('computes per-account balances, handles Giroconto neutrally across totals, and filters reserves by account', () {
      final now = DateTime(2026, 11, 20, 12, 0);
      final upTo = FinanceEngine.endOfTodayExclusive(now);
      final accounts = [
        AccountItem(
          id: 'main',
          name: 'BPER',
          initialBalance: 1000.0,
          isDefault: true,
        ),
        AccountItem(
          id: 'postepay',
          name: 'PostePay',
          initialBalance: 200.0,
        ),
      ];

      final txs = [
        TransactionItem(
          id: 'e1',
          title: 'Conad',
          amount: 100.0,
          type: TransactionType.expense,
          categoryId: 'spesa',
          accountId: 'main',
          date: DateTime(2026, 11, 10),
        ),
        TransactionItem(
          id: 'e2',
          title: 'Amazon',
          amount: 50.0,
          type: TransactionType.expense,
          categoryId: 'shopping',
          accountId: 'postepay',
          date: DateTime(2026, 11, 12),
        ),
        // Giroconto 300€ from BPER -> PostePay
        TransactionItem(
          id: 'tr1',
          title: 'Giroconto: BPER → PostePay',
          amount: 300.0,
          type: TransactionType.accountTransfer,
          categoryId: 'altro',
          accountId: 'main',
          targetAccountId: 'postepay',
          date: DateTime(2026, 11, 15),
        ),
        // Future expense on postepay (+5 days)
        TransactionItem(
          id: 'f1',
          title: 'Cena futura',
          amount: 40.0,
          type: TransactionType.expense,
          categoryId: 'ristoranti',
          accountId: 'postepay',
          date: DateTime(2026, 11, 25),
        ),
      ];

      final mainBal = FinanceEngine.computeAccountBalance(
        account: accounts[0],
        allTransactions: txs,
        upToExclusive: upTo,
      );
      final ppBal = FinanceEngine.computeAccountBalance(
        account: accounts[1],
        allTransactions: txs,
        upToExclusive: upTo,
      );
      final allBal = FinanceEngine.computeAllAccountsBalance(
        accounts: accounts,
        allTransactions: txs,
        upToExclusive: upTo,
      );

      // BPER: 1000 - 100 - 300 = 600; PostePay: 200 - 50 + 300 = 450; Total = 1050
      expect(mainBal, 600.0);
      expect(ppBal, 450.0);
      expect(allBal, 1050.0);

      // Giroconto is excluded from month expenses & income
      final summary = FinanceEngine.computeMonthSummary(
        monthTransactions: FinanceEngine.filterByMonth(txs, 2026, 11),
        recurringExpenses: const [],
        paidRecurringIdsInMonth: const {},
        includePendingFixed: false,
      );
      expect(summary.totalRealExpenses, 190.0); // 100 + 50 + 40 (no 300 transfer)
      expect(summary.income, 0.0);

      // Future expense reserve filtered by account
      expect(
        FinanceEngine.computeFutureExpensesWithinDays(
          allTransactions: txs,
          now: now,
          accountId: 'main',
        ),
        0.0,
      );
      expect(
        FinanceEngine.computeFutureExpensesWithinDays(
          allTransactions: txs,
          now: now,
          accountId: 'postepay',
        ),
        40.0,
      );

      // Recurring reserve filtered by account
      final recs = [
        RecurringExpense(
          id: 'r_main',
          title: 'Affitto',
          amount: 500.0,
          categoryId: 'casa',
          accountId: 'main',
          dayOfMonth: 5,
        ),
        RecurringExpense(
          id: 'r_pp',
          title: 'Netflix',
          amount: 15.0,
          categoryId: 'abbonamenti',
          accountId: 'postepay',
          dayOfMonth: 10,
        ),
      ];
      expect(
        FinanceEngine.computeRecurringReserve(
          recurringExpenses: recs,
          paidRecurringIds: const {},
          accountId: 'main',
        ).totalReservedFromBalance,
        500.0,
      );
      expect(
        FinanceEngine.computeRecurringReserve(
          recurringExpenses: recs,
          paidRecurringIds: const {},
          accountId: 'postepay',
        ).totalReservedFromBalance,
        15.0,
      );
      expect(
        FinanceEngine.computeRecurringReserve(
          recurringExpenses: recs,
          paidRecurringIds: const {},
        ).totalReservedFromBalance,
        515.0,
      );
    });

    test('computeCategoryBudgets counts ONLY variable expenses across all accounts and sets 80%/100% flags', () {
      final cats = CategoryItem.defaultCategories.map((c) {
        if (c.id == 'ristoranti') return c.copyWith(monthlyBudget: 100.0);
        if (c.id == 'shopping') return c.copyWith(monthlyBudget: 200.0);
        if (c.id == 'casa') return c.copyWith(monthlyBudget: 500.0);
        if (c.id == 'trasporti') return c.copyWith(monthlyBudget: 100.0);
        return c;
      }).toList();

      final txs = [
        // Ristoranti variable across 2 accounts: 70 + 50 = 120 / 100 -> 120% (exceeded)
        TransactionItem(
          id: 'v1',
          title: 'Pizzeria',
          amount: 70.0,
          type: TransactionType.expense,
          categoryId: 'ristoranti',
          accountId: 'main',
          date: DateTime(2026, 11, 4),
        ),
        TransactionItem(
          id: 'v2',
          title: 'Sushi',
          amount: 50.0,
          type: TransactionType.expense,
          categoryId: 'ristoranti',
          accountId: 'postepay',
          date: DateTime(2026, 11, 8),
        ),
        // Shopping variable: 170 / 200 -> 85% (warning)
        TransactionItem(
          id: 'v3',
          title: 'Scarpe',
          amount: 170.0,
          type: TransactionType.expense,
          categoryId: 'shopping',
          accountId: 'main',
          date: DateTime(2026, 11, 10),
        ),
        // Casa fixed expense 450€ (MUST BE EXCLUDED!) + variable 20€ -> 4% (ok)
        TransactionItem(
          id: 'fix1',
          title: 'Affitto',
          amount: 450.0,
          type: TransactionType.expense,
          categoryId: 'casa',
          accountId: 'main',
          isFixed: true,
          date: DateTime(2026, 11, 1),
        ),
        TransactionItem(
          id: 'v4',
          title: 'Lampadine',
          amount: 20.0,
          type: TransactionType.expense,
          categoryId: 'casa',
          accountId: 'main',
          date: DateTime(2026, 11, 11),
        ),
        // Giroconto (MUST BE EXCLUDED!)
        TransactionItem(
          id: 'tr1',
          title: 'Giroconto',
          amount: 300.0,
          type: TransactionType.accountTransfer,
          categoryId: 'trasporti',
          accountId: 'main',
          targetAccountId: 'postepay',
          date: DateTime(2026, 11, 12),
        ),
      ];

      final statuses = FinanceEngine.computeCategoryBudgets(
        allTransactions: txs,
        categories: cats,
        year: 2026,
        month: 11,
      );

      expect(statuses.length, 4);
      // Sorted by ratio descending: ristoranti (1.20), shopping (0.85), casa (0.04), trasporti (0.0)
      expect(statuses[0].category.id, 'ristoranti');
      expect(statuses[0].spentVariable, 120.0);
      expect(statuses[0].isExceeded, isTrue);
      expect(statuses[0].isWarning, isFalse);
      expect(statuses[0].needsAlert, isTrue);
      expect(statuses[0].remaining, -20.0);

      expect(statuses[1].category.id, 'shopping');
      expect(statuses[1].spentVariable, 170.0);
      expect(statuses[1].isExceeded, isFalse);
      expect(statuses[1].isWarning, isTrue);
      expect(statuses[1].needsAlert, isTrue);

      expect(statuses[2].category.id, 'casa');
      expect(statuses[2].spentVariable, 20.0); // 450€ fixed was excluded!
      expect(statuses[2].needsAlert, isFalse);

      expect(statuses[3].category.id, 'trasporti');
      expect(statuses[3].spentVariable, 0.0); // transfer excluded!
    });
  });

  group('Non-monthly periodic recurring expenses (2, 3, 6, 12 months)', () {
    test('isDueInMonth and nextDueDateOnOrAfter respect anchor date and never trigger before anchor', () {
      final bolloAnnuale = RecurringExpense(
        id: 'bollo',
        title: 'Bollo Auto',
        amount: 220.0,
        categoryId: 'trasporti',
        dayOfMonth: 15,
        intervalMonths: 12,
        anchorYear: 2027,
        anchorMonth: 3,
      );

      expect(bolloAnnuale.isPeriodic, isTrue);
      expect(bolloAnnuale.frequencyLabel, 'Annuale');
      expect(bolloAnnuale.isDueInMonth(2026, 3), isFalse); // before anchor
      expect(bolloAnnuale.isDueInMonth(2026, 12), isFalse);
      expect(bolloAnnuale.isDueInMonth(2027, 3), isTrue);
      expect(bolloAnnuale.isDueInMonth(2027, 4), isFalse);
      expect(bolloAnnuale.isDueInMonth(2028, 3), isTrue);
      expect(
        bolloAnnuale.nextDueDateOnOrAfter(DateTime(2026, 12, 1)),
        DateTime(2027, 3, 15),
      );
      expect(
        bolloAnnuale.nextDueDateOnOrAfter(DateTime(2027, 3, 16)),
        DateTime(2028, 3, 15),
      );

      final luceBimestrale = RecurringExpense(
        id: 'luce',
        title: 'Luce Bimestrale',
        amount: 140.0,
        categoryId: 'utenze',
        dayOfMonth: 31,
        intervalMonths: 2,
        anchorYear: 2026,
        anchorMonth: 12,
      );
      expect(luceBimestrale.isDueInMonth(2026, 12), isTrue);
      expect(luceBimestrale.isDueInMonth(2027, 1), isFalse);
      expect(luceBimestrale.isDueInMonth(2027, 2), isTrue);
      // Clamps day 31 -> Feb 28 in non-leap year
      expect(luceBimestrale.dueDateForMonth(2027, 2), DateTime(2027, 2, 28));

      // Installment plans always stay monthly even if intervalMonths > 1 is passed
      final ratePlan = RecurringExpense(
        id: 'rate1',
        title: 'PayPal 3 rate',
        amount: 50.0,
        categoryId: 'shopping',
        dayOfMonth: 10,
        intervalMonths: 3,
        anchorYear: 2026,
        anchorMonth: 12,
        totalInstallments: 3,
      );
      expect(ratePlan.isInstallment, isTrue);
      expect(ratePlan.isPeriodic, isFalse);
      expect(ratePlan.intervalMonths, 1);
      expect(ratePlan.anchorYear, isNull);
    });

    test('reserves full amount only in due month or within 40-day window, and early payment clears without double counting', () {
      final assicurazione = RecurringExpense(
        id: 'assic',
        title: 'Assicurazione Auto',
        amount: 600.0,
        categoryId: 'trasporti',
        dayOfMonth: 10,
        intervalMonths: 12,
        anchorYear: 2027,
        anchorMonth: 3,
      );

      // 1) Far away (Dec 1, 2026 -> 99 days before Mar 10, 2027): ZERO reserve
      final farBreakdown = FinanceEngine.computeRecurringReserve(
        recurringExpenses: [assicurazione],
        paidRecurringIds: const {},
        now: DateTime(2026, 12, 1),
        allTransactions: const [],
      );
      expect(farBreakdown.monthlyPlannedTotal, 0.0);
      expect(farBreakdown.pendingThisMonth, 0.0);
      expect(farBreakdown.upcomingPeriodicReserve, 0.0);
      expect(farBreakdown.totalReservedFromBalance, 0.0);

      // 2) Within 40-day window (Feb 15, 2027 -> 23 days before Mar 10, 2027): FULL 600€ reserved!
      final nearBreakdown = FinanceEngine.computeRecurringReserve(
        recurringExpenses: [assicurazione],
        paidRecurringIds: const {},
        now: DateTime(2027, 2, 15),
        allTransactions: const [],
      );
      expect(nearBreakdown.pendingThisMonth, 0.0);
      expect(nearBreakdown.upcomingPeriodicReserve, 600.0);
      expect(nearBreakdown.totalReservedFromBalance, 600.0);

      // 3) Paid early on Feb 20, 2027 -> clears upcomingPeriodicReserve immediately
      final earlyPaymentTx = TransactionItem(
        id: 'tx_early',
        title: 'Assicurazione Auto',
        amount: 600.0,
        type: TransactionType.expense,
        categoryId: 'trasporti',
        date: DateTime(2027, 2, 20),
        isFixed: true,
        recurringExpenseId: 'assic',
      );
      final afterEarlyPayFeb = FinanceEngine.computeRecurringReserve(
        recurringExpenses: [assicurazione],
        paidRecurringIds: const {},
        now: DateTime(2027, 2, 20),
        allTransactions: [earlyPaymentTx],
      );
      expect(afterEarlyPayFeb.upcomingPeriodicReserve, 0.0);
      expect(afterEarlyPayFeb.totalReservedFromBalance, 0.0);

      // 4) When March arrives, early payment from Feb 20 STILL counts as paid -> no double reserve!
      final inMarchAfterEarlyPay = FinanceEngine.computeRecurringReserve(
        recurringExpenses: [assicurazione],
        paidRecurringIds: const {},
        now: DateTime(2027, 3, 2),
        allTransactions: [earlyPaymentTx],
      );
      expect(inMarchAfterEarlyPay.monthlyPlannedTotal, 600.0);
      expect(inMarchAfterEarlyPay.paidThisMonth, 600.0);
      expect(inMarchAfterEarlyPay.pendingThisMonth, 0.0);
      expect(inMarchAfterEarlyPay.totalReservedFromBalance, 0.0);

      // 5) Month summary in December excludes March annual bill from fixedPending
      final decSummary = FinanceEngine.computeMonthSummary(
        monthTransactions: const [],
        recurringExpenses: [assicurazione],
        paidRecurringIdsInMonth: const {},
        includePendingFixed: true,
        year: 2026,
        month: 12,
        allTransactions: const [],
      );
      expect(decSummary.fixedPending, 0.0);
    });
  });
}

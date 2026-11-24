import 'package:flutter_test/flutter_test.dart';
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
}

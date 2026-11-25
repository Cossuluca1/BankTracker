import 'dart:math';
import 'package:intl/intl.dart';
import '../models/account_item.dart';
import '../models/analytics_models.dart';
import '../models/category_item.dart';
import '../models/recurring_expense.dart';
import '../models/savings_pot.dart';
import '../models/transaction_item.dart';

class RecurringReserveBreakdown {
  final double monthlyPlannedTotal;
  final double paidThisMonth;
  final double pendingThisMonth;
  final double futureMultiplierReserve;

  const RecurringReserveBreakdown({
    required this.monthlyPlannedTotal,
    required this.paidThisMonth,
    required this.pendingThisMonth,
    required this.futureMultiplierReserve,
  });

  /// Total withheld from current main account balance so upcoming bills + future multiplier months stay safe.
  double get totalReservedFromBalance => pendingThisMonth + futureMultiplierReserve;
}

class MonthFinancialSummary {
  final double income;
  final double fixedPaid;
  final double fixedPending;
  final double variableExpenses;
  final double savingsDeposited;
  final double savingsWithdrawn;

  const MonthFinancialSummary({
    required this.income,
    required this.fixedPaid,
    required this.fixedPending,
    required this.variableExpenses,
    required this.savingsDeposited,
    required this.savingsWithdrawn,
  });

  /// Actual expenses already booked in this month (1x real amounts, never inflated by multiplier).
  double get totalRealExpenses => fixedPaid + variableExpenses;

  /// Projected total expenses for this month (already spent + active recurring not yet paid).
  double get projectedMonthExpenses => fixedPaid + fixedPending + variableExpenses;

  /// Projected monthly surplus/deficit (Entrate - Fisse previste del mese - Variabili).
  double get projectedNet => income - projectedMonthExpenses;

  bool get isSurplus => projectedNet >= 0;
}

/// Pure, side-effect-free calculation engine for BankTracker.
class FinanceEngine {
  /// Default horizon (in days from today) for deducting future one-off expenses from Spendable Balance.
  static const int futureExpenseReserveWindowDays = 40;

  /// Exclusive upper bound representing the start of tomorrow (local calendar day).
  /// Any transaction with `date.isBefore(endOfTodayExclusive(now))` has occurred up to today.
  static DateTime endOfTodayExclusive(DateTime now) {
    return DateTime(now.year, now.month, now.day + 1);
  }

  /// Continuous real balance of the main account across all time up to [upToExclusive] (or all transactions if null).
  static double computeMainBalance({
    required double initialBalance,
    required List<TransactionItem> allTransactions,
    DateTime? upToExclusive,
  }) {
    double balance = initialBalance;
    for (final tx in allTransactions) {
      if (upToExclusive != null && !tx.date.isBefore(upToExclusive)) {
        continue;
      }
      balance += tx.mainAccountDelta;
    }
    return balance;
  }

  /// Given the user's actual current bank balance, solves for the required initialBalance.
  static double solveInitialBalanceForCurrent({
    required double desiredCurrentBalance,
    required List<TransactionItem> allTransactions,
    DateTime? upToExclusive,
  }) {
    double deltaSum = 0.0;
    for (final tx in allTransactions) {
      if (upToExclusive != null && !tx.date.isBefore(upToExclusive)) {
        continue;
      }
      deltaSum += tx.mainAccountDelta;
    }
    return desiredCurrentBalance - deltaSum;
  }

  /// Continuous real balance of a single account up to [upToExclusive] (or all transactions if null).
  static double computeAccountBalance({
    required AccountItem account,
    required List<TransactionItem> allTransactions,
    DateTime? upToExclusive,
  }) {
    double balance = account.initialBalance;
    for (final tx in allTransactions) {
      if (upToExclusive != null && !tx.date.isBefore(upToExclusive)) {
        continue;
      }
      balance += tx.deltaForAccount(account.id);
    }
    return balance;
  }

  /// Given the desired current balance of a single account, solves for its required initialBalance.
  static double solveInitialBalanceForAccount({
    required String accountId,
    required double desiredCurrentBalance,
    required List<TransactionItem> allTransactions,
    DateTime? upToExclusive,
  }) {
    double deltaSum = 0.0;
    for (final tx in allTransactions) {
      if (upToExclusive != null && !tx.date.isBefore(upToExclusive)) {
        continue;
      }
      deltaSum += tx.deltaForAccount(accountId);
    }
    return desiredCurrentBalance - deltaSum;
  }

  /// Combined liquid balance across all accounts up to [upToExclusive].
  static double computeAllAccountsBalance({
    required List<AccountItem> accounts,
    required List<TransactionItem> allTransactions,
    DateTime? upToExclusive,
  }) {
    double total = 0.0;
    for (final acc in accounts) {
      total += computeAccountBalance(
        account: acc,
        allTransactions: allTransactions,
        upToExclusive: upToExclusive,
      );
    }
    return total;
  }

  /// Sum of future-dated expenses strictly after [now]'s calendar day and within [windowDays] days (inclusive).
  /// Excluded from actual card balance until due, but deducted from Spendable Balance.
  /// If [accountId] is provided, filters only expenses on that account.
  static double computeFutureExpensesWithinDays({
    required List<TransactionItem> allTransactions,
    required DateTime now,
    int windowDays = futureExpenseReserveWindowDays,
    String? accountId,
  }) {
    final tomorrowStart = endOfTodayExclusive(now);
    final windowEndExclusive =
        DateTime(now.year, now.month, now.day + windowDays + 1);

    double total = 0.0;
    for (final tx in allTransactions) {
      if (!tx.isExpense) continue;
      if (accountId != null && tx.accountId != accountId) continue;
      if (!tx.date.isBefore(tomorrowStart) &&
          tx.date.isBefore(windowEndExclusive)) {
        total += tx.amount;
      }
    }
    return total;
  }

  /// Counts linked transactions across all time per recurringExpenseId (for installment progress).
  static Map<String, int> countLinkedTransactionsByRecurringId(
    List<TransactionItem> allTransactions,
  ) {
    final counts = <String, int>{};
    for (final tx in allTransactions) {
      final rid = tx.recurringExpenseId;
      if (rid != null) {
        counts[rid] = (counts[rid] ?? 0) + 1;
      }
    }
    return counts;
  }

  /// Computes fixed expenses breakdown for both modes:
  /// 1) Infinite monthly recurring: reserves 1x for current month until paid, 0 future reserve.
  /// 2) Installment plan ("A Rate / N mesi"):
  ///    - Stops counting automatically once completed (remaining == 0).
  ///    - When [reserveAllRemaining] is true: reserves unpaid current month + all future remaining installments
  ///      so Spendable Balance stays completely steady as each installment is paid!
  ///    - When [reserveAllRemaining] is false: reserves only the current month's unpaid installment.
  static RecurringReserveBreakdown computeRecurringReserve({
    required List<RecurringExpense> recurringExpenses,
    required Set<String> paidRecurringIds,
    Map<String, int> linkedCountsByRecurringId = const {},
    String? accountId,
  }) {
    double monthlyPlanned = 0.0;
    double paidThisMonth = 0.0;
    double pendingThisMonth = 0.0;
    double futureReserve = 0.0;

    for (final r in recurringExpenses) {
      if (!r.isActive) continue;
      if (accountId != null && r.accountId != accountId) continue;
      final linkedCount = linkedCountsByRecurringId[r.id] ?? 0;
      final isPaidThisMonth = paidRecurringIds.contains(r.id);

      // If installment plan is already completed (all N installments paid):
      if (r.isCompleted(linkedCount)) {
        // Still reflect it in paidThisMonth if the final installment happened this month,
        // but pendingThisMonth and futureReserve are strictly 0.
        if (isPaidThisMonth) {
          monthlyPlanned += r.amount;
          paidThisMonth += r.amount;
        }
        continue;
      }

      monthlyPlanned += r.amount;
      if (isPaidThisMonth) {
        paidThisMonth += r.amount;
      } else {
        pendingThisMonth += r.amount;
      }

      if (r.isInstallment && r.reserveAllRemaining) {
        final remaining = r.remainingCount(linkedCount);
        final futureInstallments =
            isPaidThisMonth ? remaining : max(0, remaining - 1);
        futureReserve += futureInstallments * r.amount;
      }
    }

    return RecurringReserveBreakdown(
      monthlyPlannedTotal: monthlyPlanned,
      paidThisMonth: paidThisMonth,
      pendingThisMonth: pendingThisMonth,
      futureMultiplierReserve: futureReserve,
    );
  }

  /// Real disposable money available to spend safely right now.
  static double computeSpendableBalance({
    required double currentMainBalance,
    required RecurringReserveBreakdown recurringReserve,
    double futurePlannedExpenses = 0.0,
  }) {
    return currentMainBalance -
        recurringReserve.totalReservedFromBalance -
        futurePlannedExpenses;
  }

  /// Paid recurring expense IDs for a given (year, month) derived directly from transactions.
  static Set<String> paidRecurringIdsForMonth(
    List<TransactionItem> allTransactions,
    int year,
    int month,
  ) {
    final ids = <String>{};
    for (final tx in allTransactions) {
      if (tx.recurringExpenseId != null &&
          tx.date.year == year &&
          tx.date.month == month) {
        ids.add(tx.recurringExpenseId!);
      }
    }
    return ids;
  }

  static List<TransactionItem> filterByMonth(
    List<TransactionItem> allTransactions,
    int year,
    int month,
  ) {
    return allTransactions
        .where((t) => t.date.year == year && t.date.month == month)
        .toList();
  }

  static MonthFinancialSummary computeMonthSummary({
    required List<TransactionItem> monthTransactions,
    required List<RecurringExpense> recurringExpenses,
    required Set<String> paidRecurringIdsInMonth,
    required bool includePendingFixed,
    Map<String, int> linkedCountsByRecurringId = const {},
  }) {
    double income = 0.0;
    double fixedPaid = 0.0;
    double variableExpenses = 0.0;
    double savingsDeposited = 0.0;
    double savingsWithdrawn = 0.0;

    for (final tx in monthTransactions) {
      switch (tx.type) {
        case TransactionType.income:
          income += tx.amount;
        case TransactionType.expense:
          if (tx.isFixed) {
            fixedPaid += tx.amount;
          } else {
            variableExpenses += tx.amount;
          }
        case TransactionType.savingsDeposit:
          savingsDeposited += tx.amount;
        case TransactionType.savingsWithdrawal:
          savingsWithdrawn += tx.amount;
        case TransactionType.accountTransfer:
          break;
      }
    }

    double fixedPending = 0.0;
    if (includePendingFixed) {
      for (final r in recurringExpenses) {
        final linked = linkedCountsByRecurringId[r.id] ?? 0;
        if (r.isActive &&
            !r.isCompleted(linked) &&
            !paidRecurringIdsInMonth.contains(r.id)) {
          fixedPending += r.amount;
        }
      }
    }

    return MonthFinancialSummary(
      income: income,
      fixedPaid: fixedPaid,
      fixedPending: fixedPending,
      variableExpenses: variableExpenses,
      savingsDeposited: savingsDeposited,
      savingsWithdrawn: savingsWithdrawn,
    );
  }

  static double computeTotalSavings(List<SavingsPot> pots) {
    return pots.fold(0.0, (sum, p) => sum + p.balance);
  }

  /// Cash flow & net worth trend for the last [monthsCount] months ending at [anchorDate].
  static List<MonthlyCashFlow> computeMonthlyCashFlows({
    required List<TransactionItem> allTransactions,
    required double initialBalance,
    required double currentTotalSavings,
    required int monthsCount,
    required DateTime anchorDate,
  }) {
    final results = <MonthlyCashFlow>[];

    // Precompute total net savings transfers so we can reconstruct historical savings pots balance accurately.
    double totalSavingsDeltaAllTime = 0.0;
    for (final tx in allTransactions) {
      if (tx.type == TransactionType.savingsDeposit) {
        totalSavingsDeltaAllTime += tx.amount;
      } else if (tx.type == TransactionType.savingsWithdrawal) {
        totalSavingsDeltaAllTime -= tx.amount;
      }
    }
    final initialSavingsBaseline = currentTotalSavings - totalSavingsDeltaAllTime;

    for (int i = monthsCount - 1; i >= 0; i--) {
      final monthStart = DateTime(anchorDate.year, anchorDate.month - i, 1);
      final nextMonthStart = DateTime(monthStart.year, monthStart.month + 1, 1);

      double income = 0.0;
      double fixed = 0.0;
      double variable = 0.0;
      double balanceUpToEnd = initialBalance;
      double savingsUpToEnd = initialSavingsBaseline;

      for (final tx in allTransactions) {
        if (tx.date.isBefore(nextMonthStart)) {
          balanceUpToEnd += tx.mainAccountDelta;
          if (tx.type == TransactionType.savingsDeposit) {
            savingsUpToEnd += tx.amount;
          } else if (tx.type == TransactionType.savingsWithdrawal) {
            savingsUpToEnd -= tx.amount;
          }
        }
        if (tx.date.year == monthStart.year && tx.date.month == monthStart.month) {
          if (tx.isIncome) {
            income += tx.amount;
          } else if (tx.isExpense) {
            if (tx.isFixed) {
              fixed += tx.amount;
            } else {
              variable += tx.amount;
            }
          }
        }
      }

      String label;
      try {
        final raw = DateFormat('MMM', 'it_IT').format(monthStart);
        label = raw.isNotEmpty
            ? '${raw[0].toUpperCase()}${raw.substring(1)}'
            : '${monthStart.month}';
      } catch (_) {
        const months = ['Gen', 'Feb', 'Mar', 'Apr', 'Mag', 'Giu', 'Lug', 'Ago', 'Set', 'Ott', 'Nov', 'Dic'];
        label = months[monthStart.month - 1];
      }

      results.add(MonthlyCashFlow(
        year: monthStart.year,
        month: monthStart.month,
        label: label,
        income: income,
        fixedExpenses: fixed,
        variableExpenses: variable,
        endOfMonthBalance: balanceUpToEnd,
        endOfMonthNetWorth: balanceUpToEnd + max(0.0, savingsUpToEnd),
      ));
    }

    return results;
  }

  /// Detailed category analytics for a selected month including previous-month delta,
  /// daily average, and 6-month average.
  static List<CategoryStat> computeCategoryStats({
    required List<TransactionItem> allTransactions,
    required List<CategoryItem> categories,
    required int year,
    required int month,
    required DateTime now,
  }) {
    final prevDate = DateTime(year, month - 1, 1);
    final daysInSelectedMonth = DateTime(year, month + 1, 0).day;
    final bool isCurrentMonth = year == now.year && month == now.month;
    final int elapsedDays = isCurrentMonth ? max(1, now.day) : daysInSelectedMonth;

    final currentTotals = <String, double>{};
    final currentCounts = <String, int>{};
    final prevTotals = <String, double>{};
    final sixMonthTotals = <String, double>{};
    final sixMonthWindowStart = DateTime(year, month - 5, 1);
    final selectedMonthEnd = DateTime(year, month + 1, 1);
    final activeMonthsInWindow = <String>{};

    double totalCurrentExpenses = 0.0;

    for (final tx in allTransactions) {
      if (!tx.isExpense) continue;

      if (tx.date.year == year && tx.date.month == month) {
        currentTotals[tx.categoryId] = (currentTotals[tx.categoryId] ?? 0.0) + tx.amount;
        currentCounts[tx.categoryId] = (currentCounts[tx.categoryId] ?? 0) + 1;
        totalCurrentExpenses += tx.amount;
      } else if (tx.date.year == prevDate.year && tx.date.month == prevDate.month) {
        prevTotals[tx.categoryId] = (prevTotals[tx.categoryId] ?? 0.0) + tx.amount;
      }

      if (!tx.date.isBefore(sixMonthWindowStart) && tx.date.isBefore(selectedMonthEnd)) {
        sixMonthTotals[tx.categoryId] = (sixMonthTotals[tx.categoryId] ?? 0.0) + tx.amount;
        activeMonthsInWindow.add('${tx.date.year}-${tx.date.month}');
      }
    }

    final monthsDivisor = max(1, activeMonthsInWindow.length);
    final catMap = {for (final c in categories) c.id: c};

    final stats = <CategoryStat>[];
    for (final entry in currentTotals.entries) {
      final cat = catMap[entry.key] ?? CategoryItem.fallback;
      final total = entry.value;
      stats.add(CategoryStat(
        category: cat,
        total: total,
        previousMonthTotal: prevTotals[entry.key] ?? 0.0,
        percentageOfTotal: totalCurrentExpenses > 0 ? total / totalCurrentExpenses : 0.0,
        dailyAverage: total / elapsedDays,
        monthlyAverage: (sixMonthTotals[entry.key] ?? total) / monthsDivisor,
        count: currentCounts[entry.key] ?? 0,
      ));
    }

    stats.sort((a, b) => b.total.compareTo(a.total));
    return stats;
  }

  static List<MerchantStat> computeTopMerchants({
    required List<TransactionItem> transactions,
    int limit = 8,
  }) {
    final totals = <String, double>{};
    final counts = <String, int>{};
    final displayNames = <String, String>{};
    final lastDates = <String, DateTime>{};
    final categoryIds = <String, String>{};

    for (final tx in transactions) {
      if (!tx.isExpense) continue;
      final key = tx.merchantKey;
      totals[key] = (totals[key] ?? 0.0) + tx.amount;
      counts[key] = (counts[key] ?? 0) + 1;
      displayNames.putIfAbsent(key, () => tx.title);
      final prev = lastDates[key];
      if (prev == null || tx.date.isAfter(prev)) {
        lastDates[key] = tx.date;
        categoryIds[key] = tx.categoryId;
      }
    }

    final list = totals.entries.map((e) {
      final key = e.key;
      return MerchantStat(
        merchantName: displayNames[key] ?? key,
        merchantKey: key,
        total: e.value,
        count: counts[key] ?? 1,
        lastDate: lastDates[key] ?? DateTime.now(),
        categoryId: categoryIds[key] ?? 'altro',
      );
    }).toList()
      ..sort((a, b) => b.total.compareTo(a.total));

    return list.take(limit).toList();
  }

  static MonthComparison computeMonthComparison({
    required List<TransactionItem> allTransactions,
    required int year,
    required int month,
    required DateTime now,
  }) {
    final prev = DateTime(year, month - 1, 1);
    double currExp = 0.0;
    double prevExp = 0.0;
    double currInc = 0.0;
    double prevInc = 0.0;

    for (final tx in allTransactions) {
      if (tx.date.year == year && tx.date.month == month) {
        if (tx.isExpense) currExp += tx.amount;
        if (tx.isIncome) currInc += tx.amount;
      } else if (tx.date.year == prev.year && tx.date.month == prev.month) {
        if (tx.isExpense) prevExp += tx.amount;
        if (tx.isIncome) prevInc += tx.amount;
      }
    }

    final daysInMonth = DateTime(year, month + 1, 0).day;
    final elapsedDays = (year == now.year && month == now.month)
        ? max(1, now.day)
        : daysInMonth;

    return MonthComparison(
      currentExpenses: currExp,
      previousExpenses: prevExp,
      currentIncome: currInc,
      previousIncome: prevInc,
      dailyAverageExpense: currExp / elapsedDays,
    );
  }

  /// Monthly variable-expense budget progress per category across all accounts.
  /// Only non-fixed expenses (`isExpense && !isFixed`) in `(year, month)` count toward budgets.
  static List<CategoryBudgetStatus> computeCategoryBudgets({
    required List<TransactionItem> allTransactions,
    required List<CategoryItem> categories,
    required int year,
    required int month,
  }) {
    final spentByCat = <String, double>{};
    for (final tx in allTransactions) {
      if (!tx.isExpense || tx.isFixed) continue;
      if (tx.date.year == year && tx.date.month == month) {
        spentByCat[tx.categoryId] = (spentByCat[tx.categoryId] ?? 0.0) + tx.amount;
      }
    }

    final statuses = <CategoryBudgetStatus>[];
    for (final cat in categories) {
      if (cat.isIncome || !cat.hasMonthlyBudget) continue;
      statuses.add(CategoryBudgetStatus(
        category: cat,
        spentVariable: spentByCat[cat.id] ?? 0.0,
        budget: cat.monthlyBudget!,
      ));
    }

    statuses.sort((a, b) {
      final rCmp = b.ratio.compareTo(a.ratio);
      if (rCmp != 0) return rCmp;
      return b.spentVariable.compareTo(a.spentVariable);
    });
    return statuses;
  }
}

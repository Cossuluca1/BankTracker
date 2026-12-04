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
  /// Non-monthly periodic recurring expenses due in a future month within the 40-day window.
  final double upcomingPeriodicReserve;

  const RecurringReserveBreakdown({
    required this.monthlyPlannedTotal,
    required this.paidThisMonth,
    required this.pendingThisMonth,
    required this.futureMultiplierReserve,
    this.upcomingPeriodicReserve = 0.0,
  });

  /// Total withheld from current main account balance so upcoming bills + future installments +
  /// upcoming periodic bills within 40 days stay safe.
  double get totalReservedFromBalance =>
      pendingThisMonth + futureMultiplierReserve + upcomingPeriodicReserve;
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

  /// Returns true if a specific occurrence [dueDate] of [recurring] has already been paid.
  /// - For monthly/installment expenses: matches any linked transaction in `(dueDate.year, dueDate.month)`.
  /// - For periodic expenses (`intervalMonths > 1`): matches any linked transaction within
  ///   `[dueDate - earlyWindowDays, end of dueDate's calendar month]`, so early payments made
  ///   inside the 40-day reserve window immediately clear the upcoming occurrence without double-counting.
  static bool isRecurringOccurrencePaid({
    required RecurringExpense recurring,
    required DateTime dueDate,
    required List<TransactionItem> allTransactions,
    int earlyWindowDays = futureExpenseReserveWindowDays,
  }) {
    if (!recurring.isPeriodic) {
      return allTransactions.any(
        (tx) =>
            tx.recurringExpenseId == recurring.id &&
            tx.date.year == dueDate.year &&
            tx.date.month == dueDate.month,
      );
    }

    final dueDay = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final windowStart = dueDay.subtract(Duration(days: earlyWindowDays));
    final windowEndExclusive = DateTime(dueDate.year, dueDate.month + 1, 1);

    return allTransactions.any((tx) {
      if (tx.recurringExpenseId != recurring.id) return false;
      final txDay = DateTime(tx.date.year, tx.date.month, tx.date.day);
      return !txDay.isBefore(windowStart) && txDay.isBefore(windowEndExclusive);
    });
  }

  /// Computes fixed expenses breakdown for all modes:
  /// 1) Infinite monthly recurring: reserves 1x for current month until paid, 0 future reserve.
  /// 2) Non-monthly periodic recurring (Bimonthly/Quarterly/Semi-annual/Annual):
  ///    - No fractional monthly sinking fund.
  ///    - If due in the current/target month: counts in monthlyPlanned & pendingThisMonth (until paid).
  ///    - If due in a future month within [periodicWindowDays] (default 40 days) and unpaid:
  ///      reserves full amount in [upcomingPeriodicReserve] so Spendable Balance stays protected.
  /// 3) Installment plan ("A Rate / N mesi"):
  ///    - Stops counting automatically once completed (remaining == 0).
  ///    - When [reserveAllRemaining] is true: reserves unpaid current month + all future remaining installments
  ///      so Spendable Balance stays completely steady as each installment is paid!
  ///    - When [reserveAllRemaining] is false: reserves only the current month's unpaid installment.
  static RecurringReserveBreakdown computeRecurringReserve({
    required List<RecurringExpense> recurringExpenses,
    required Set<String> paidRecurringIds,
    Map<String, int> linkedCountsByRecurringId = const {},
    String? accountId,
    DateTime? now,
    List<TransactionItem>? allTransactions,
    int? targetYear,
    int? targetMonth,
    int periodicWindowDays = futureExpenseReserveWindowDays,
  }) {
    double monthlyPlanned = 0.0;
    double paidThisMonth = 0.0;
    double pendingThisMonth = 0.0;
    double futureReserve = 0.0;
    double upcomingPeriodic = 0.0;

    final refNow = now ?? DateTime.now();
    final refYear = targetYear ?? refNow.year;
    final refMonth = targetMonth ?? refNow.month;
    final bool isLiveCalculation = targetYear == null && targetMonth == null;
    final today = DateTime(refNow.year, refNow.month, refNow.day);
    final windowEndExclusive =
        DateTime(refNow.year, refNow.month, refNow.day + periodicWindowDays + 1);

    for (final r in recurringExpenses) {
      if (!r.isActive) continue;
      if (accountId != null && r.accountId != accountId) continue;
      final linkedCount = linkedCountsByRecurringId[r.id] ?? 0;

      // Non-monthly periodic recurring (2, 3, 6, 12 months)
      if (r.isPeriodic) {
        if (r.isDueInMonth(refYear, refMonth)) {
          final dueDate = r.dueDateForMonth(refYear, refMonth);
          final isPaid = allTransactions != null
              ? isRecurringOccurrencePaid(
                  recurring: r,
                  dueDate: dueDate,
                  allTransactions: allTransactions,
                  earlyWindowDays: periodicWindowDays,
                )
              : paidRecurringIds.contains(r.id);

          monthlyPlanned += r.amount;
          if (isPaid) {
            paidThisMonth += r.amount;
          } else {
            pendingThisMonth += r.amount;
          }
        } else if (isLiveCalculation) {
          final nextMonthStart = DateTime(refYear, refMonth + 1, 1);
          final nextDue = r.nextDueDateOnOrAfter(nextMonthStart);
          if (!nextDue.isBefore(today) && nextDue.isBefore(windowEndExclusive)) {
            final isPaidEarly = allTransactions != null
                ? isRecurringOccurrencePaid(
                    recurring: r,
                    dueDate: nextDue,
                    allTransactions: allTransactions,
                    earlyWindowDays: periodicWindowDays,
                  )
                : false;
            if (!isPaidEarly) {
              upcomingPeriodic += r.amount;
            }
          }
        }
        continue;
      }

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
      upcomingPeriodicReserve: upcomingPeriodic,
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
    int? year,
    int? month,
    List<TransactionItem>? allTransactions,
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
        if (!r.isActive || r.isCompleted(linked)) continue;
        if (r.isPeriodic && year != null && month != null) {
          if (!r.isDueInMonth(year, month)) continue;
          final dueDate = r.dueDateForMonth(year, month);
          final isPaid = allTransactions != null
              ? isRecurringOccurrencePaid(
                  recurring: r,
                  dueDate: dueDate,
                  allTransactions: allTransactions,
                )
              : paidRecurringIdsInMonth.contains(r.id);
          if (!isPaid) {
            fixedPending += r.amount;
          }
        } else if (!paidRecurringIdsInMonth.contains(r.id)) {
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
    String localeTag = 'it_IT',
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
        final raw = DateFormat('MMM', localeTag).format(monthStart).replaceAll('.', '');
        label = raw.isNotEmpty
            ? '${raw[0].toUpperCase()}${raw.substring(1)}'
            : '${monthStart.month}';
      } catch (_) {
        final lang = localeTag.split('_').first.toLowerCase();
        const monthsByLang = {
          'en': ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
          'es': ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'],
          'fr': ['Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin', 'Juil', 'Août', 'Sep', 'Oct', 'Nov', 'Déc'],
          'de': ['Jan', 'Feb', 'Mär', 'Apr', 'Mai', 'Jun', 'Jul', 'Aug', 'Sep', 'Okt', 'Nov', 'Dez'],
          'it': ['Gen', 'Feb', 'Mar', 'Apr', 'Mag', 'Giu', 'Lug', 'Ago', 'Set', 'Ott', 'Nov', 'Dic'],
        };
        final months = monthsByLang[lang] ?? monthsByLang['it']!;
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

  /// Global monthly spending cap status across all accounts for the current calendar month.
  /// Counts only actual expenses recorded up to end of today (`<= today`).
  /// Excludes income, savings transfers, and account transfers.
  static MonthlyBudgetStatus? computeMonthlyBudgetStatus({
    required double? monthlyBudget,
    required bool includeFixed,
    required List<TransactionItem> allTransactions,
    DateTime? now,
  }) {
    if (monthlyBudget == null || !monthlyBudget.isFinite || monthlyBudget <= 0) {
      return null;
    }
    final ref = now ?? DateTime.now();
    final endExclusive = endOfTodayExclusive(ref);
    final daysInMonth = DateTime(ref.year, ref.month + 1, 0).day;
    final remainingDays = max(1, daysInMonth - ref.day + 1);

    double spent = 0.0;
    for (final tx in allTransactions) {
      if (!tx.isExpense) continue;
      if (!includeFixed && tx.isFixed) continue;
      if (tx.date.year != ref.year || tx.date.month != ref.month) continue;
      if (!tx.date.isBefore(endExclusive)) continue;
      spent += tx.amount;
    }

    return MonthlyBudgetStatus(
      budget: monthlyBudget,
      spent: spent,
      includeFixed: includeFixed,
      remainingDaysInMonth: remainingDays,
    );
  }
}

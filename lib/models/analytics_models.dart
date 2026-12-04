import 'category_item.dart';

class MonthlyCashFlow {
  final int year;
  final int month;
  final String label;
  final double income;
  final double fixedExpenses;
  final double variableExpenses;
  final double endOfMonthBalance;
  final double endOfMonthNetWorth;

  const MonthlyCashFlow({
    required this.year,
    required this.month,
    required this.label,
    required this.income,
    required this.fixedExpenses,
    required this.variableExpenses,
    required this.endOfMonthBalance,
    required this.endOfMonthNetWorth,
  });

  double get totalExpenses => fixedExpenses + variableExpenses;
  double get net => income - totalExpenses;
}

class CategoryStat {
  final CategoryItem category;
  final double total;
  final double previousMonthTotal;
  final double percentageOfTotal;
  final double dailyAverage;
  final double monthlyAverage;
  final int count;

  const CategoryStat({
    required this.category,
    required this.total,
    required this.previousMonthTotal,
    required this.percentageOfTotal,
    required this.dailyAverage,
    required this.monthlyAverage,
    required this.count,
  });

  /// Percentage change vs previous month. Null if previous month was 0.
  double? get deltaPercent {
    if (previousMonthTotal <= 0) return null;
    return ((total - previousMonthTotal) / previousMonthTotal) * 100.0;
  }
}

class MerchantStat {
  final String merchantName;
  final String merchantKey;
  final double total;
  final int count;
  final DateTime lastDate;
  final String categoryId;

  const MerchantStat({
    required this.merchantName,
    required this.merchantKey,
    required this.total,
    required this.count,
    required this.lastDate,
    required this.categoryId,
  });
}

class MonthComparison {
  final double currentExpenses;
  final double previousExpenses;
  final double currentIncome;
  final double previousIncome;
  final double dailyAverageExpense;

  const MonthComparison({
    required this.currentExpenses,
    required this.previousExpenses,
    required this.currentIncome,
    required this.previousIncome,
    required this.dailyAverageExpense,
  });

  double? get expenseDeltaPercent {
    if (previousExpenses <= 0) return null;
    return ((currentExpenses - previousExpenses) / previousExpenses) * 100.0;
  }

  double? get incomeDeltaPercent {
    if (previousIncome <= 0) return null;
    return ((currentIncome - previousIncome) / previousIncome) * 100.0;
  }
}

class CategoryBudgetStatus {
  final CategoryItem category;
  final double spentVariable;
  final double budget;

  const CategoryBudgetStatus({
    required this.category,
    required this.spentVariable,
    required this.budget,
  });

  double get ratio => budget > 0 ? spentVariable / budget : 0.0;
  double get clampedProgress => ratio.clamp(0.0, 1.0);
  double get remaining => budget - spentVariable;
  bool get isWarning => ratio >= 0.8 && ratio < 1.0;
  bool get isExceeded => ratio >= 1.0;
  bool get needsAlert => ratio >= 0.8;
}

class MonthlyBudgetStatus {
  final double budget;
  final double spent;
  final bool includeFixed;
  final int remainingDaysInMonth;

  const MonthlyBudgetStatus({
    required this.budget,
    required this.spent,
    required this.includeFixed,
    required this.remainingDaysInMonth,
  });

  double get remaining => budget - spent;
  double get overspent => spent > budget ? spent - budget : 0.0;
  double get ratio => budget > 0 ? spent / budget : 0.0;
  double get clampedProgress => ratio.clamp(0.0, 1.0);
  bool get isWarning => ratio >= 0.8 && ratio < 1.0;
  bool get isExceeded => ratio >= 1.0;
  bool get needsAlert => ratio >= 0.8;
  double get dailyAllowance =>
      remaining > 0 && remainingDaysInMonth > 0
          ? remaining / remainingDaysInMonth
          : 0.0;
}

enum MonthlyBudgetThreshold { warning80, exceeded100 }

class MonthlyBudgetAlertEvent {
  final MonthlyBudgetThreshold threshold;
  final MonthlyBudgetStatus status;
  final String monthKey;

  const MonthlyBudgetAlertEvent({
    required this.threshold,
    required this.status,
    required this.monthKey,
  });
}

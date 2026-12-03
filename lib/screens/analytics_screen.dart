import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../l10n/l10n_ext.dart';
import '../models/category_item.dart';
import '../providers/bank_tracker_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bar_actions.dart';
import '../widgets/fintech_charts.dart';
import '../widgets/month_selector.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<BankTrackerProvider>();
    final l10n = context.l10n;
    final discreet = provider.discreetMode;

    final cashFlows = provider.cashFlowHistory;
    final categoryStats = provider.selectedMonthCategoryStats;
    final categoryBudgets = provider.selectedMonthCategoryBudgets;
    final topMerchants = provider.selectedMonthTopMerchants;
    final comparison = provider.selectedMonthComparison;
    final monthSummary = provider.selectedMonthSummary;

    final totalRealExp = monthSummary.totalRealExpenses;
    final fixedRatio = totalRealExp > 0
        ? (monthSummary.fixedPaid / totalRealExp).clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.analyticsTitle),
        actions: buildGlobalAppBarActions(context),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          const MonthSelector(),
          const SizedBox(height: 12),

          // KPI COMPARISON (adaptive: 2+1 on compact phones, 3-up on wide screens)
          LayoutBuilder(
            builder: (context, constraints) {
              final expensesCard = _KpiCard(
                label: l10n.monthExpenses,
                value: MoneyFormatter.format(comparison.currentExpenses, discreet: discreet),
                deltaPercent: comparison.expenseDeltaPercent,
                invertDeltaColors: true, // lower expenses = green
              );
              final incomeCard = _KpiCard(
                label: l10n.monthIncome,
                value: MoneyFormatter.format(comparison.currentIncome, discreet: discreet),
                deltaPercent: comparison.incomeDeltaPercent,
                invertDeltaColors: false,
              );
              if (constraints.maxWidth >= 460) {
                return Row(
                  children: [
                    Expanded(child: expensesCard),
                    const SizedBox(width: 10),
                    Expanded(child: incomeCard),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _KpiCard(
                        label: l10n.dailyAvgLabel,
                        value: MoneyFormatter.format(
                          comparison.dailyAverageExpense,
                          discreet: discreet,
                        ),
                        subtitle: l10n.dailyExpensesSubtitle,
                      ),
                    ),
                  ],
                );
              }
              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: expensesCard),
                      const SizedBox(width: 10),
                      Expanded(child: incomeCard),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.calendar_today_rounded,
                              size: 16,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.dailyAvgLabel,
                                  style: theme.textTheme.labelMedium,
                                ),
                                Text(
                                  l10n.dailyExpensesSubtitle,
                                  style: theme.textTheme.labelSmall,
                                ),
                              ],
                            ),
                          ),
                          Text(
                            MoneyFormatter.format(
                              comparison.dailyAverageExpense,
                              discreet: discreet,
                            ),
                            style: MoneyFormatter.tabular(const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            )),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 14),

          // INCOME VS EXPENSES TREND (6 or 12 months)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          l10n.incomeVsExpenses,
                          style: theme.textTheme.titleMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      SegmentedButton<int>(
                        showSelectedIcon: false,
                        style: const ButtonStyle(
                          visualDensity: VisualDensity.standard,
                        ),
                        segments: const [
                          ButtonSegment(value: 6, label: Text('6M', style: TextStyle(fontSize: 12))),
                          ButtonSegment(value: 12, label: Text('12M', style: TextStyle(fontSize: 12))),
                        ],
                        selected: {provider.analyticsMonths},
                        onSelectionChanged: (s) {
                          HapticFeedback.selectionClick();
                          provider.setAnalyticsMonths(s.first);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  CashFlowBarChart(
                    data: cashFlows,
                    selectedYear: provider.selectedYear,
                    selectedMonth: provider.selectedMonthNumber,
                    discreet: discreet,
                    onSelectMonth: (m) =>
                        provider.setSelectedMonth(DateTime(m.year, m.month, 1)),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // FIXED VS VARIABLE RATIO
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.fixedVsVariable,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      height: 12,
                      child: Row(
                        children: [
                          if (fixedRatio > 0)
                            Expanded(
                              flex: (fixedRatio * 1000).round().clamp(1, 1000),
                              child: Container(color: AppColors.fixedAccent),
                            ),
                          if (1 - fixedRatio > 0)
                            Expanded(
                              flex: ((1 - fixedRatio) * 1000).round().clamp(1, 1000),
                              child: Container(color: AppColors.warning),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.fixedAmountPct(
                          MoneyFormatter.format(monthSummary.fixedPaid, discreet: discreet),
                          (fixedRatio * 100).toStringAsFixed(0),
                        ),
                        style: MoneyFormatter.tabular(const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.fixedAccent,
                        )),
                      ),
                      Text(
                        l10n.variableAmountPct(
                          MoneyFormatter.format(monthSummary.variableExpenses, discreet: discreet),
                          ((1 - fixedRatio) * 100).toStringAsFixed(0),
                        ),
                        style: MoneyFormatter.tabular(const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.warning,
                        )),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // MONTHLY VARIABLE BUDGETS PER CATEGORY
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.monthlyBudgetsTitle,
                              style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${l10n.filterVariable} • ${l10n.allAccounts}',
                              style: TextStyle(
                                fontSize: 12,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => _openManageBudgetsSheet(context),
                        icon: const Icon(Icons.tune_rounded, size: 17),
                        label: Text(l10n.manage),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (categoryBudgets.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.pie_chart_outline_rounded, size: 22, color: AppColors.emerald),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.budgetEmptyHint,
                              style: TextStyle(
                                fontSize: 12,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...categoryBudgets.map((b) {
                      final color = b.isExceeded
                          ? AppColors.expense
                          : (b.isWarning ? AppColors.warning : AppColors.emerald);
                      final pct = (b.ratio * 100).round();
                      return InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => _openSingleBudgetDialog(context, b.category),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(b.category.icon, size: 17, color: b.category.color),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      l10n.localizedCategoryName(b.category),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: color.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      '$pct%',
                                      style: MoneyFormatter.tabular(TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: color,
                                      )),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${MoneyFormatter.format(b.spentVariable, discreet: discreet)} / ${MoneyFormatter.format(b.budget, discreet: discreet)}',
                                    style: MoneyFormatter.tabular(const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12.5,
                                    )),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: b.clampedProgress,
                                  minHeight: 7,
                                  backgroundColor: color.withValues(alpha: 0.14),
                                  valueColor: AlwaysStoppedAnimation(color),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                b.isExceeded
                                    ? l10n.budgetOverBy(MoneyFormatter.format(-b.remaining, discreet: discreet))
                                    : l10n.budgetRemaining(MoneyFormatter.format(b.remaining, discreet: discreet)),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: (b.isExceeded || b.isWarning)
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: b.isExceeded
                                      ? AppColors.expense
                                      : (b.isWarning
                                          ? AppColors.warning
                                          : theme.colorScheme.onSurfaceVariant),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // CATEGORY DONUT + DETAILED BREAKDOWN (daily avg, monthly avg, delta vs prev month)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.categoriesBreakdown,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: CategoryDonutChart(
                      stats: categoryStats,
                      totalExpenses: totalRealExp,
                      discreet: discreet,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (categoryStats.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          l10n.noExpensesThisMonth,
                          style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ),
                    )
                  else
                    ...categoryStats.map((stat) {
                      final delta = stat.deltaPercent;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(stat.category.icon, size: 17, color: stat.category.color),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    l10n.localizedCategoryName(stat.category),
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                                  ),
                                ),
                                if (delta != null) ...[
                                  _DeltaBadge(deltaPercent: delta, invertColors: true),
                                  const SizedBox(width: 6),
                                ],
                                Text(
                                  MoneyFormatter.format(stat.total, discreet: discreet),
                                  style: MoneyFormatter.tabular(const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13.5,
                                  )),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(5),
                              child: LinearProgressIndicator(
                                value: stat.percentageOfTotal,
                                minHeight: 6,
                                backgroundColor: stat.category.color.withValues(alpha: 0.14),
                                valueColor: AlwaysStoppedAnimation(stat.category.color),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.categoryStatDetails(
                                (stat.percentageOfTotal * 100).toStringAsFixed(1),
                                MoneyFormatter.format(stat.dailyAverage, discreet: discreet),
                                MoneyFormatter.format(stat.monthlyAverage, discreet: discreet),
                              ),
                              style: TextStyle(
                                fontSize: 11,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // TOP MERCHANTS LEADERBOARD
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.topMerchantsOfMonthTitle,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  if (topMerchants.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        l10n.noMerchantsThisMonth,
                        style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    )
                  else
                    ...topMerchants.asMap().entries.map((e) {
                      final rank = e.key + 1;
                      final m = e.value;
                      final cat = provider.categoryById(m.categoryId);
                      final catLabel = l10n.localizedCategoryName(cat);
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          radius: 16,
                          backgroundColor: cat.color.withValues(alpha: 0.14),
                          child: Text(
                            '$rank',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: cat.color,
                            ),
                          ),
                        ),
                        title: Text(
                          m.merchantName,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          m.count == 1
                              ? l10n.merchantTxCountSingle(catLabel)
                              : l10n.merchantTxCountPlural(m.count, catLabel),
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        trailing: Text(
                          MoneyFormatter.format(m.total, discreet: discreet),
                          style: MoneyFormatter.tabular(const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                          )),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // NET WORTH / PATRIMONIO TREND
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.netWorthTrendTitle,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    provider.accounts.length > 1
                        ? l10n.allAccountsPlusSavings
                        : l10n.mainAccountPlusSavings,
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  NetWorthLineChart(data: cashFlows, discreet: discreet),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openManageBudgetsSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetCtx) {
        final provider = sheetCtx.watch<BankTrackerProvider>();
        final l10n = sheetCtx.l10n;
        final expenseCats = provider.expenseCategories;
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetCtx).size.height * 0.72,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                  child: Text(
                    l10n.manageBudgetsSheetTitle,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                  child: Text(
                    l10n.manageBudgetsSheetSubtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(sheetCtx).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    itemCount: expenseCats.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, idx) {
                      final cat = expenseCats[idx];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                        leading: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: cat.color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(cat.icon, color: cat.color, size: 18),
                        ),
                        title: Text(
                          l10n.localizedCategoryName(cat),
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                        subtitle: Text(
                          cat.hasMonthlyBudget
                              ? l10n.budgetLimitPerMonth(MoneyFormatter.format(cat.monthlyBudget!))
                              : l10n.noBudgetSet,
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: const Icon(Icons.edit_outlined, size: 18),
                        onTap: () => _openSingleBudgetDialog(sheetCtx, cat),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openSingleBudgetDialog(
    BuildContext context,
    CategoryItem cat,
  ) async {
    final ctrl = TextEditingController(
      text: cat.hasMonthlyBudget ? cat.monthlyBudget!.toStringAsFixed(2) : '',
    );

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        final l10n = ctx.l10n;
        final catName = l10n.localizedCategoryName(cat);
        return AlertDialog(
          title: Row(
            children: [
              Icon(cat.icon, color: cat.color, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.budgetDialogTitle(catName),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.budgetDialogDescription(catName),
                style: TextStyle(
                  fontSize: 12.5,
                  color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*[\.,]?\d{0,2}')),
                ],
                decoration: InputDecoration(
                  labelText: l10n.monthlyBudgetField(MoneyFormatter.currencySymbol),
                  hintText: l10n.budgetHintExample,
                  prefixIcon: Icon(MoneyFormatter.currencyIcon),
                ),
              ),
            ],
          ),
          actions: [
            if (cat.hasMonthlyBudget)
              TextButton(
                style: TextButton.styleFrom(foregroundColor: AppColors.expense),
                onPressed: () async {
                  await context
                      .read<BankTrackerProvider>()
                      .setCategoryMonthlyBudget(cat, null);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: Text(l10n.removeBtn),
              ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () async {
                final raw = ctrl.text.trim().replaceAll(',', '.');
                final parsed = raw.isEmpty ? null : double.tryParse(raw);
                await context.read<BankTrackerProvider>().setCategoryMonthlyBudget(
                      cat,
                      (parsed != null && parsed > 0) ? parsed : null,
                    );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: Text(l10n.save),
            ),
          ],
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final double? deltaPercent;
  final bool invertDeltaColors;
  final String? subtitle;

  const _KpiCard({
    required this.label,
    required this.value,
    this.deltaPercent,
    this.invertDeltaColors = false,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: MoneyFormatter.tabular(const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                )),
              ),
            ),
            const SizedBox(height: 6),
            if (deltaPercent != null)
              _DeltaBadge(
                deltaPercent: deltaPercent!,
                invertColors: invertDeltaColors,
              )
            else
              Text(
                subtitle ?? context.l10n.vsPrevMonthEmpty,
                style: TextStyle(
                  fontSize: 11.5,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),
    );
  }
}

class _DeltaBadge extends StatelessWidget {
  final double deltaPercent;
  final bool invertColors;

  const _DeltaBadge({
    required this.deltaPercent,
    required this.invertColors,
  });

  @override
  Widget build(BuildContext context) {
    final isPositiveChange = deltaPercent > 0;
    final isGood = invertColors ? !isPositiveChange : isPositiveChange;
    final color = isGood ? AppColors.income : AppColors.expense;
    final sign = deltaPercent > 0 ? '+' : '';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$sign${deltaPercent.toStringAsFixed(0)}%',
        style: MoneyFormatter.tabular(TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: color,
        )),
      ),
    );
  }
}

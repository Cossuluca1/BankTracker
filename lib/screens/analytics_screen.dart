import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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
    final discreet = provider.discreetMode;

    final cashFlows = provider.cashFlowHistory;
    final categoryStats = provider.selectedMonthCategoryStats;
    final topMerchants = provider.selectedMonthTopMerchants;
    final comparison = provider.selectedMonthComparison;
    final monthSummary = provider.selectedMonthSummary;

    final totalRealExp = monthSummary.totalRealExpenses;
    final fixedRatio = totalRealExp > 0
        ? (monthSummary.fixedPaid / totalRealExp).clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analisi & Trend'),
        actions: buildGlobalAppBarActions(context),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          const MonthSelector(),
          const SizedBox(height: 12),

          // KPI COMPARISON ROW (vs previous month + daily average)
          Row(
            children: [
              Expanded(
                child: _KpiCard(
                  label: 'Uscite mese',
                  value: MoneyFormatter.format(comparison.currentExpenses, discreet: discreet),
                  deltaPercent: comparison.expenseDeltaPercent,
                  invertDeltaColors: true, // lower expenses = green
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _KpiCard(
                  label: 'Entrate mese',
                  value: MoneyFormatter.format(comparison.currentIncome, discreet: discreet),
                  deltaPercent: comparison.incomeDeltaPercent,
                  invertDeltaColors: false,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _KpiCard(
                  label: 'Media / giorno',
                  value: MoneyFormatter.format(
                    comparison.dailyAverageExpense,
                    discreet: discreet,
                  ),
                  subtitle: 'Spese giornaliere',
                ),
              ),
            ],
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
                      const Text(
                        'Entrate vs Uscite',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                      SegmentedButton<int>(
                        showSelectedIcon: false,
                        style: const ButtonStyle(
                          visualDensity: VisualDensity.compact,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        segments: const [
                          ButtonSegment(value: 6, label: Text('6M', style: TextStyle(fontSize: 11))),
                          ButtonSegment(value: 12, label: Text('12M', style: TextStyle(fontSize: 11))),
                        ],
                        selected: {provider.analyticsMonths},
                        onSelectionChanged: (s) => provider.setAnalyticsMonths(s.first),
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
                  const Text(
                    'Fisse vs Variabili (mese selezionato)',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Fisse: ${MoneyFormatter.format(monthSummary.fixedPaid, discreet: discreet)} (${(fixedRatio * 100).toStringAsFixed(0)}%)',
                        style: MoneyFormatter.tabular(const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.fixedAccent,
                        )),
                      ),
                      Text(
                        'Variabili: ${MoneyFormatter.format(monthSummary.variableExpenses, discreet: discreet)} (${((1 - fixedRatio) * 100).toStringAsFixed(0)}%)',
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

          // CATEGORY DONUT + DETAILED BREAKDOWN (daily avg, monthly avg, delta vs prev month)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Spese per Categoria',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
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
                          'Nessuna spesa registrata in questo mese',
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
                                    stat.category.name,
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
                              '${(stat.percentageOfTotal * 100).toStringAsFixed(1)}% • Media ${MoneyFormatter.format(stat.dailyAverage, discreet: discreet)}/gg • Media 6M ${MoneyFormatter.format(stat.monthlyAverage, discreet: discreet)}/mese',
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
                  const Text(
                    'Top Esercenti del Mese',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  if (topMerchants.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        'Nessun esercente in questo mese',
                        style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    )
                  else
                    ...topMerchants.asMap().entries.map((e) {
                      final rank = e.key + 1;
                      final m = e.value;
                      final cat = provider.categoryById(m.categoryId);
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
                          '${m.count} moviment${m.count == 1 ? "o" : "i"} • ${cat.name}',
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
                  const Text(
                    'Andamento Patrimonio Totale',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Conto principale + Salvadanai',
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
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: MoneyFormatter.tabular(const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                )),
              ),
            ),
            const SizedBox(height: 5),
            if (deltaPercent != null)
              _DeltaBadge(
                deltaPercent: deltaPercent!,
                invertColors: invertDeltaColors,
              )
            else
              Text(
                subtitle ?? 'vs mese prec. —',
                style: TextStyle(
                  fontSize: 10,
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

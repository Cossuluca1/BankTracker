import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/l10n_ext.dart';
import '../models/analytics_models.dart';
import '../theme/app_theme.dart';

/// Grouped Income vs Expenses bar chart with interactive tap-to-select month.
class CashFlowBarChart extends StatelessWidget {
  final List<MonthlyCashFlow> data;
  final int selectedYear;
  final int selectedMonth;
  final bool discreet;
  final ValueChanged<MonthlyCashFlow> onSelectMonth;

  const CashFlowBarChart({
    super.key,
    required this.data,
    required this.selectedYear,
    required this.selectedMonth,
    required this.discreet,
    required this.onSelectMonth,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    if (data.isEmpty) {
      return SizedBox(height: 150, child: Center(child: Text(l10n.noDataShort)));
    }

    double maxVal = 10.0;
    for (final m in data) {
      maxVal = max(maxVal, max(m.income, m.totalExpenses));
    }

    MonthlyCashFlow? activeMonth;
    for (final m in data) {
      if (m.year == selectedYear && m.month == selectedMonth) {
        activeMonth = m;
        break;
      }
    }
    activeMonth ??= data.last;

    final barAnim = AppTheme.animDuration(context, const Duration(milliseconds: 260));
    final isDense = data.length > 8;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _LegendDot(color: AppColors.income, label: l10n.filterIncome),
                const SizedBox(width: 14),
                _LegendDot(color: AppColors.expense, label: l10n.filterExpenses),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${activeMonth.label}: +${MoneyFormatter.compact(activeMonth.income, discreet: discreet)} / -${MoneyFormatter.compact(activeMonth.totalExpenses, discreet: discreet)}',
                style: MoneyFormatter.tabular(TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.primary,
                )),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: data.map((m) {
            final isSelected = m.year == selectedYear && m.month == selectedMonth;
            final incH = (m.income / maxVal).clamp(0.0, 1.0) * 112;
            final expH = (m.totalExpenses / maxVal).clamp(0.0, 1.0) * 112;

            return Expanded(
              child: Semantics(
                button: true,
                selected: isSelected,
                label: l10n.cashFlowBarSemantics(
                  m.label,
                  MoneyFormatter.format(m.income, discreet: discreet),
                  MoneyFormatter.format(m.totalExpenses, discreet: discreet),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onSelectMonth(m);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? theme.colorScheme.primary.withValues(alpha: 0.09)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            m.totalExpenses > 0
                                ? MoneyFormatter.compact(m.totalExpenses, discreet: discreet)
                                : '–',
                            style: MoneyFormatter.tabular(TextStyle(
                              fontSize: isDense ? 10 : 10.5,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected
                                  ? theme.colorScheme.onSurface
                                  : theme.colorScheme.onSurfaceVariant,
                            )),
                          ),
                        ),
                        const SizedBox(height: 5),
                        SizedBox(
                          height: 114,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              _bar(
                                duration: barAnim,
                                height: m.income > 0 ? max(4, incH) : 2,
                                color: m.income > 0
                                    ? AppColors.income.withValues(alpha: isSelected ? 1.0 : 0.72)
                                    : theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
                                width: isDense ? 6 : 11,
                              ),
                              SizedBox(width: isDense ? 2 : 3),
                              _bar(
                                duration: barAnim,
                                height: m.totalExpenses > 0 ? max(4, expH) : 2,
                                color: m.totalExpenses > 0
                                    ? AppColors.expense.withValues(alpha: isSelected ? 1.0 : 0.74)
                                    : theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
                                width: isDense ? 6 : 11,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            m.label,
                            style: TextStyle(
                              fontSize: isDense ? 10 : 11.5,
                              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                              color: isSelected
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _bar({
    required Duration duration,
    required double height,
    required Color color,
    required double width,
  }) {
    return AnimatedContainer(
      duration: duration,
      curve: Curves.easeOutCubic,
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Crisp fintech Donut Chart for category breakdown.
class CategoryDonutChart extends StatelessWidget {
  final List<CategoryStat> stats;
  final double totalExpenses;
  final bool discreet;

  const CategoryDonutChart({
    super.key,
    required this.stats,
    required this.totalExpenses,
    required this.discreet,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final totalFormatted = MoneyFormatter.format(totalExpenses, discreet: discreet);
    return Semantics(
      label: '${l10n.totalExpensesLabel}: $totalFormatted',
      child: SizedBox(
        height: 176,
        width: 176,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size(176, 176),
              painter: _DonutPainter(
                stats: stats,
                emptyColor: theme.colorScheme.outlineVariant.withValues(alpha: 0.35),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.totalExpensesLabel,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      totalFormatted,
                      style: MoneyFormatter.tabular(TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: theme.colorScheme.onSurface,
                      )),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<CategoryStat> stats;
  final Color emptyColor;

  _DonutPainter({required this.stats, required this.emptyColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 14;
    const strokeWidth = 22.0;

    if (stats.isEmpty) {
      final paint = Paint()
        ..color = emptyColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;
      canvas.drawCircle(center, radius, paint);
      return;
    }

    double startAngle = -pi / 2;
    final gap = stats.length > 1 ? 0.035 : 0.0;

    for (final s in stats) {
      final sweep = max(0.02, s.percentageOfTotal * 2 * pi - gap);
      final paint = Paint()
        ..color = s.category.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep,
        false,
        paint,
      );
      startAngle += sweep + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.stats != stats || oldDelegate.emptyColor != emptyColor;
}

/// Smooth gradient area line chart for Net Worth / Patrimonio trend.
class NetWorthLineChart extends StatelessWidget {
  final List<MonthlyCashFlow> data;
  final bool discreet;

  const NetWorthLineChart({
    super.key,
    required this.data,
    required this.discreet,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    if (data.length < 2) {
      return SizedBox(height: 110, child: Center(child: Text(l10n.insufficientData)));
    }

    final values = data.map((d) => d.endOfMonthNetWorth).toList();
    final minVal = values.reduce(min);
    final maxVal = values.reduce(max);
    final surfaceColor = theme.cardTheme.color ?? theme.colorScheme.surface;

    return Semantics(
      label: l10n.netWorthRangeSemantics(
        MoneyFormatter.compact(data.first.endOfMonthNetWorth, discreet: discreet),
        MoneyFormatter.compact(data.last.endOfMonthNetWorth, discreet: discreet),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 124,
            width: double.infinity,
            child: CustomPaint(
              painter: _AreaLinePainter(
                values: values,
                lineColor: theme.colorScheme.primary,
                gridColor: theme.colorScheme.outlineVariant.withValues(alpha: 0.35),
                dotStrokeColor: surfaceColor,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text(
                '${data.first.label}: ${MoneyFormatter.compact(data.first.endOfMonthNetWorth, discreet: discreet)}',
                style: MoneyFormatter.tabular(TextStyle(
                  fontSize: 11.5,
                  color: theme.colorScheme.onSurfaceVariant,
                )),
              ),
              Text(
                'Min ${MoneyFormatter.compact(minVal, discreet: discreet)} • Max ${MoneyFormatter.compact(maxVal, discreet: discreet)}',
                style: MoneyFormatter.tabular(TextStyle(
                  fontSize: 11.5,
                  color: theme.colorScheme.onSurfaceVariant,
                )),
              ),
              Text(
                '${data.last.label}: ${MoneyFormatter.compact(data.last.endOfMonthNetWorth, discreet: discreet)}',
                style: MoneyFormatter.tabular(TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.primary,
                )),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AreaLinePainter extends CustomPainter {
  final List<double> values;
  final Color lineColor;
  final Color gridColor;
  final Color dotStrokeColor;

  _AreaLinePainter({
    required this.values,
    required this.lineColor,
    required this.gridColor,
    required this.dotStrokeColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;

    final minV = values.reduce(min);
    final maxV = values.reduce(max);
    final span = (maxV - minV).abs() < 1 ? 1.0 : (maxV - minV);

    // Subtle horizontal grid lines
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (int i = 0; i <= 2; i++) {
      final y = size.height * (0.15 + i * 0.35);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final points = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final x = (i / (values.length - 1)) * size.width;
      final normalized = (values[i] - minV) / span;
      final y = size.height - 12 - normalized * (size.height - 24);
      points.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final curr = points[i];
      final midX = (prev.dx + curr.dx) / 2;
      linePath.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
    }

    final fillPath = Path.from(linePath)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.24),
          lineColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(linePath, strokePaint);

    final dotHaloPaint = Paint()..color = dotStrokeColor;
    final dotPaint = Paint()..color = lineColor;
    for (final p in points) {
      canvas.drawCircle(p, 4.8, dotHaloPaint);
      canvas.drawCircle(p, 3.2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AreaLinePainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.gridColor != gridColor ||
      oldDelegate.dotStrokeColor != dotStrokeColor;
}

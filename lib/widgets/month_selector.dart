import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/l10n_ext.dart';
import '../providers/bank_tracker_provider.dart';
import '../theme/app_theme.dart';

class MonthSelector extends StatelessWidget {
  const MonthSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<BankTrackerProvider>();
    final l10n = context.l10n;
    final raw = DateFormat('MMMM yyyy', provider.effectiveIntlLocale)
        .format(provider.selectedMonth);
    final label = raw.isNotEmpty ? '${raw[0].toUpperCase()}${raw.substring(1)}' : raw;
    final now = DateTime.now();
    final isCurrent =
        provider.selectedYear == now.year && provider.selectedMonthNumber == now.month;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(AppRadii.input),
        border: Border.all(
          color: theme.dividerTheme.color ??
              theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left_rounded),
            tooltip: l10n.previousMonth,
            onPressed: () {
              HapticFeedback.selectionClick();
              provider.previousMonth();
            },
          ),
          Expanded(
            child: Center(
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: isCurrent
                    ? null
                    : () {
                        HapticFeedback.selectionClick();
                        provider.setSelectedMonth(DateTime(now.year, now.month, 1));
                      },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          label,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (!isCurrent) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(AppRadii.badge),
                          ),
                          child: Text(
                            l10n.today,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right_rounded),
            tooltip: l10n.nextMonth,
            onPressed: () {
              HapticFeedback.selectionClick();
              provider.nextMonth();
            },
          ),
        ],
      ),
    );
  }
}

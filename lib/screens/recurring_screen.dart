import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/l10n_ext.dart';
import '../models/recurring_expense.dart';
import '../providers/bank_tracker_provider.dart';
import '../services/finance_engine.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bar_actions.dart';
import '../widgets/multiplier_stepper.dart';
import '../widgets/recurring_form_dialog.dart';

class RecurringScreen extends StatefulWidget {
  const RecurringScreen({super.key});

  @override
  State<RecurringScreen> createState() => _RecurringScreenState();
}

class _RecurringScreenState extends State<RecurringScreen> {
  bool _showCompleted = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<BankTrackerProvider>();
    final l10n = context.l10n;
    final discreet = provider.discreetMode;
    final list = provider.recurringExpenses;
    final reserve = provider.liveRecurringReserve;
    final paidNow = provider.paidRecurringIdsCurrentMonth;
    final linkedCounts = provider.linkedInstallmentCounts;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final dueThisMonthList = <RecurringExpense>[];
    final otherMonthsPeriodicList = <RecurringExpense>[];
    final completedList = <RecurringExpense>[];
    for (final r in list) {
      final linked = linkedCounts[r.id] ?? 0;
      if (r.isCompleted(linked)) {
        completedList.add(r);
      } else if (r.isPeriodic && !r.isDueInMonth(now.year, now.month)) {
        otherMonthsPeriodicList.add(r);
      } else {
        dueThisMonthList.add(r);
      }
    }
    otherMonthsPeriodicList.sort((a, b) {
      final nextA = a.nextDueDateOnOrAfter(today);
      final nextB = b.nextDueDateOnOrAfter(today);
      return nextA.compareTo(nextB);
    });
    final totalActiveCount =
        dueThisMonthList.where((e) => e.isActive).length +
        otherMonthsPeriodicList.where((e) => e.isActive).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.fixedAndInstallmentsTitle),
        actions: buildGlobalAppBarActions(context),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_recurring',
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.newFixed),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          // Summary card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          l10n.monthlyFixedCommitment,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.fixedAccent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          l10n.activeCountBadge(totalActiveCount),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.fixedAccent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    MoneyFormatter.format(reserve.monthlyPlannedTotal, discreet: discreet),
                    style: MoneyFormatter.tabular(const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.6,
                    )),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _InfoPill(
                          label: l10n.dueThisMonthPill,
                          value: MoneyFormatter.format(
                            reserve.pendingThisMonth,
                            discreet: discreet,
                          ),
                          color: AppColors.warning,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _InfoPill(
                          label: reserve.upcomingPeriodicReserve > 0 &&
                                  reserve.futureMultiplierReserve == 0
                              ? l10n.periodicReservePill
                              : (reserve.upcomingPeriodicReserve > 0
                                  ? l10n.installmentsAndPeriodicPill
                                  : l10n.futureInstallmentsReservePill),
                          value: MoneyFormatter.format(
                            reserve.futureMultiplierReserve +
                                reserve.upcomingPeriodicReserve,
                            discreet: discreet,
                          ),
                          color: AppColors.fixedAccent,
                        ),
                      ),
                    ],
                  ),
                  if (reserve.totalReservedFromBalance > 0) ...[
                    const SizedBox(height: 10),
                    Text(
                      l10n.totalReservedOnSpendable(
                        MoneyFormatter.format(reserve.totalReservedFromBalance, discreet: discreet),
                      ),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          if (dueThisMonthList.isEmpty &&
              otherMonthsPeriodicList.isEmpty &&
              completedList.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.fixedAccent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.event_repeat_rounded,
                        size: 28,
                        color: AppColors.fixedAccent,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l10n.noFixedEmptyTitle,
                      style: theme.textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.noFixedEmptySubtitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.tonalIcon(
                      onPressed: () => _openForm(context),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(l10n.newFixed),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            ...dueThisMonthList.map((rec) {
              final linked = linkedCounts[rec.id] ?? 0;
              final dueThisMonth = rec.dueDateForMonth(now.year, now.month);
              final isPaid = rec.isPeriodic
                  ? provider.isRecurringPaidForOccurrence(rec, dueThisMonth)
                  : paidNow.contains(rec.id);
              return _buildRecurringCard(
                context: context,
                provider: provider,
                rec: rec,
                linkedCount: linked,
                isPaidForOccurrence: isPaid,
                occurrenceDueDate: dueThisMonth,
                now: now,
                discreet: discreet,
                isCompletedSection: false,
                isOtherMonthPeriodic: false,
              );
            }),

            // Separate section for Periodic Recurring Expenses due in OTHER months
            if (otherMonthsPeriodicList.isNotEmpty) ...[
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: Row(
                  children: [
                    const Icon(
                      Icons.event_repeat_rounded,
                      size: 18,
                      color: AppColors.fixedAccent,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.upcomingPeriodicSection(otherMonthsPeriodicList.length),
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ...otherMonthsPeriodicList.map((rec) {
                final linked = linkedCounts[rec.id] ?? 0;
                final nextDue = rec.nextDueDateOnOrAfter(
                  DateTime(now.year, now.month + 1, 1),
                );
                final isPaidEarly =
                    provider.isRecurringPaidForOccurrence(rec, nextDue);
                return _buildRecurringCard(
                  context: context,
                  provider: provider,
                  rec: rec,
                  linkedCount: linked,
                  isPaidForOccurrence: isPaidEarly,
                  occurrenceDueDate: nextDue,
                  now: now,
                  discreet: discreet,
                  isCompletedSection: false,
                  isOtherMonthPeriodic: true,
                );
              }),
            ],

            // Collapsible Completed Installments section
            if (completedList.isNotEmpty) ...[
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.task_alt_rounded, color: AppColors.emerald),
                      title: Text(
                        l10n.completedInstallmentsTitle(completedList.length),
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                      ),
                      subtitle: Text(
                        l10n.completedInstallmentsSubtitle,
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      trailing: Icon(
                        _showCompleted
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                      ),
                      onTap: () => setState(() => _showCompleted = !_showCompleted),
                    ),
                    if (_showCompleted) ...[
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
                        child: Column(
                          children: completedList.map((rec) {
                            final linked = linkedCounts[rec.id] ?? 0;
                            final dueThisMonth =
                                rec.dueDateForMonth(now.year, now.month);
                            return _buildRecurringCard(
                              context: context,
                              provider: provider,
                              rec: rec,
                              linkedCount: linked,
                              isPaidForOccurrence: paidNow.contains(rec.id),
                              occurrenceDueDate: dueThisMonth,
                              now: now,
                              discreet: discreet,
                              isCompletedSection: true,
                              isOtherMonthPeriodic: false,
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildRecurringCard({
    required BuildContext context,
    required BankTrackerProvider provider,
    required RecurringExpense rec,
    required int linkedCount,
    required bool isPaidForOccurrence,
    required DateTime occurrenceDueDate,
    required DateTime now,
    required bool discreet,
    required bool isCompletedSection,
    required bool isOtherMonthPeriodic,
  }) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final cat = provider.categoryById(rec.categoryId);
    final today = DateTime(now.year, now.month, now.day);
    final daysUntilDue = occurrenceDueDate.difference(today).inDays;
    final isWithinReserveWindow = isOtherMonthPeriodic &&
        rec.isActive &&
        !isPaidForOccurrence &&
        daysUntilDue >= 0 &&
        daysUntilDue <= FinanceEngine.futureExpenseReserveWindowDays;
    final dueStr = occurrenceDueDate.year != now.year
        ? DateFormat('d MMM yyyy', provider.effectiveIntlLocale).format(occurrenceDueDate)
        : DateFormat('d MMM', provider.effectiveIntlLocale).format(occurrenceDueDate);
    final freqLabel = l10n.frequencyLabelFor(rec.intervalMonths);
    final freqUnit = rec.isInstallment
        ? l10n.unitPerMonthInstallment
        : l10n.frequencyUnitFor(rec.intervalMonths);

    final paidInst = rec.paidCount(linkedCount);
    final remInst = rec.remainingCount(linkedCount);
    final remAmount = rec.remainingAmount(linkedCount);
    final progress = rec.progress(linkedCount);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: (isPaidForOccurrence || isCompletedSection)
                ? AppColors.emerald.withValues(alpha: 0.45)
                : (isWithinReserveWindow
                    ? AppColors.fixedAccent.withValues(alpha: 0.5)
                    : theme.colorScheme.outlineVariant.withValues(alpha: 0.6)),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: cat.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(cat.icon, color: cat.color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rec.title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            decoration: (rec.isActive && !isCompletedSection)
                                ? null
                                : TextDecoration.lineThrough,
                          ),
                        ),
                        Text(
                          rec.isPeriodic
                              ? (provider.accounts.length > 1
                                  ? '${l10n.localizedCategoryName(cat)} • ${l10n.localizedAccountName(provider.accountById(rec.accountId))} • $freqLabel'
                                  : '${l10n.localizedCategoryName(cat)} • $freqLabel ($dueStr)')
                              : (provider.accounts.length > 1
                                  ? '${l10n.localizedCategoryName(cat)} • ${l10n.localizedAccountName(provider.accountById(rec.accountId))} • ${l10n.dayNumber(rec.dayOfMonth)}'
                                  : '${l10n.localizedCategoryName(cat)} • ${l10n.dayNumber(rec.dayOfMonth)}'),
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        MoneyFormatter.format(rec.amount, discreet: discreet),
                        style: MoneyFormatter.tabular(const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        )),
                      ),
                      Text(
                        freqUnit,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Mode Box: "Ricorrente" (mensile o periodica) or "A Rate (N mesi)"
              if (!isCompletedSection)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                  decoration: BoxDecoration(
                    color: (rec.isInstallment || rec.isPeriodic)
                        ? AppColors.fixedAccent.withValues(alpha: 0.08)
                        : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            rec.isInstallment
                                ? Icons.layers_rounded
                                : (rec.isPeriodic
                                    ? Icons.event_repeat_rounded
                                    : Icons.all_inclusive_rounded),
                            size: 16,
                            color: (rec.isInstallment || rec.isPeriodic)
                                ? AppColors.fixedAccent
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  rec.isInstallment
                                      ? l10n.installmentPlanProgress(paidInst, rec.totalInstallments!)
                                      : (rec.isPeriodic
                                          ? '$freqLabel • $dueStr'
                                          : l10n.recurringMonthlyTitle),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: (rec.isInstallment || rec.isPeriodic)
                                        ? AppColors.fixedAccent
                                        : theme.colorScheme.onSurface,
                                  ),
                                ),
                                Text(
                                  rec.isInstallment
                                      ? l10n.remainingInstallmentsLabel(
                                          remInst,
                                          remInst == 1
                                              ? l10n.installmentWordSingular
                                              : l10n.installmentWordPlural,
                                          MoneyFormatter.format(remAmount, discreet: discreet),
                                        )
                                      : (rec.isPeriodic
                                          ? (isWithinReserveWindow
                                              ? l10n.periodicWithin40Subtitle(daysUntilDue)
                                              : (isOtherMonthPeriodic
                                                  ? l10n.periodicFarSubtitle(freqUnit)
                                                  : l10n.periodicDueThisMonthSubtitle(freqUnit)))
                                          : l10n.recurringMonthlySubtitle),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          if (rec.isInstallment)
                            MultiplierStepper(
                              value: rec.totalInstallments!,
                              min: paidInst > 1 ? paidInst : 1,
                              max: 60,
                              suffix: l10n.installmentWordPlural,
                              singularSuffix: l10n.installmentWordSingular,
                              onChanged: (val) =>
                                  provider.updateRecurringInstallments(rec, val),
                            )
                          else if (!rec.isPeriodic)
                            TextButton(
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                              ),
                              onPressed: () =>
                                  provider.updateRecurringInstallments(rec, 3),
                              child: Text(
                                l10n.switchToInstallments,
                                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                              ),
                            ),
                        ],
                      ),
                      if (rec.isInstallment && progress != null) ...[
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            backgroundColor:
                                AppColors.fixedAccent.withValues(alpha: 0.16),
                            valueColor:
                                const AlwaysStoppedAnimation(AppColors.fixedAccent),
                          ),
                        ),
                      ],
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: AppColors.emerald.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_rounded, size: 16, color: AppColors.emerald),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.completedPlanSummary(
                            paidInst,
                            rec.totalInstallments!,
                            rec.totalInstallments == 1
                                ? l10n.installmentWordSingular
                                : l10n.installmentWordPlural,
                            MoneyFormatter.format(rec.totalPlanAmount ?? rec.amount, discreet: discreet),
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.emerald,
                          ),
                        ),
                      ),
                      if (rec.isInstallment) ...[
                        const SizedBox(width: 6),
                        MultiplierStepper(
                          value: rec.totalInstallments!,
                          min: paidInst > 1 ? paidInst : 1,
                          max: 60,
                          suffix: l10n.installmentWordPlural,
                          singularSuffix: l10n.installmentWordSingular,
                          onChanged: (val) =>
                              provider.updateRecurringInstallments(rec, val),
                        ),
                      ],
                    ],
                  ),
                ),

              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  if (!isCompletedSection)
                    _TagChip(
                      icon: isPaidForOccurrence
                          ? Icons.check_circle_rounded
                          : (isWithinReserveWindow
                              ? Icons.lock_clock_rounded
                              : Icons.schedule_rounded),
                      label: isPaidForOccurrence
                          ? (isOtherMonthPeriodic
                              ? l10n.paidEarlyTag
                              : l10n.paidThisMonthTag)
                          : (isWithinReserveWindow
                              ? l10n.reservedTag(dueStr)
                              : l10n.expectedOnTag(dueStr)),
                      color: isPaidForOccurrence
                          ? AppColors.emerald
                          : (isWithinReserveWindow
                              ? AppColors.fixedAccent
                              : AppColors.warning),
                    ),
                  if (rec.autoInsert && !isCompletedSection)
                    _TagChip(
                      icon: Icons.bolt_rounded,
                      label: l10n.autoTag,
                      color: AppColors.info,
                    ),
                  if (rec.enableNotification && !isCompletedSection)
                    _TagChip(
                      icon: Icons.notifications_outlined,
                      label: rec.notifyDaysBefore == 0
                          ? l10n.remindSameDayTag
                          : l10n.remindDaysBeforeTag(rec.notifyDaysBefore),
                      color: Colors.amber.shade700,
                    ),
                ],
              ),
              const SizedBox(height: 10),
              const Divider(height: 1),
              const SizedBox(height: 6),
              Row(
                children: [
                  if (!isCompletedSection &&
                      !isPaidForOccurrence &&
                      rec.isActive &&
                      (!isOtherMonthPeriodic || isWithinReserveWindow))
                    FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.check_rounded, size: 16),
                      label: Text(
                        rec.isInstallment
                            ? l10n.registerInstallmentBtn(paidInst + 1, rec.totalInstallments!)
                            : (isOtherMonthPeriodic
                                ? l10n.registerEarlyBtn
                                : l10n.registerNowBtn),
                        style: const TextStyle(fontSize: 12),
                      ),
                      onPressed: () {
                        provider.registerRecurringManually(
                          rec,
                          year: occurrenceDueDate.year,
                          month: occurrenceDueDate.month,
                          transactionDate: isOtherMonthPeriodic ? now : null,
                        );
                      },
                    )
                  else if (!isCompletedSection)
                    Switch(
                      value: rec.isActive,
                      onChanged: (_) => provider.toggleRecurringActive(rec),
                    ),
                  const Spacer(),
                  if (rec.isInstallment && !isCompletedSection)
                    IconButton(
                      icon: Icon(
                        rec.reserveAllRemaining
                            ? Icons.lock_rounded
                            : Icons.lock_open_rounded,
                        size: 19,
                        color: rec.reserveAllRemaining
                            ? AppColors.fixedAccent
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                      tooltip: rec.reserveAllRemaining
                          ? l10n.reserveAllTooltipOn
                          : l10n.reserveAllTooltipOff,
                      onPressed: () => provider.toggleRecurringReserveAll(
                        rec,
                        !rec.reserveAllRemaining,
                      ),
                    ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: () => _openForm(context, initial: rec),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                    color: AppColors.expense,
                    onPressed: () => _confirmDelete(context, rec),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openForm(BuildContext context, {RecurringExpense? initial}) async {
    final result = await showDialog<RecurringExpense>(
      context: context,
      builder: (_) => RecurringFormDialog(initial: initial),
    );
    if (result != null && context.mounted) {
      await context.read<BankTrackerProvider>().saveRecurringExpense(
            result,
            isNew: initial == null,
          );
    }
  }

  Future<void> _confirmDelete(BuildContext context, RecurringExpense rec) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteFixedTitle),
        content: Text(l10n.deleteFixedContent(rec.title)),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l10n.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<BankTrackerProvider>().deleteRecurringExpense(rec.id);
    }
  }
}

class _InfoPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _InfoPill({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: MoneyFormatter.tabular(TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: color,
            )),
          ),
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _TagChip({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
          ),
        ],
      ),
    );
  }
}

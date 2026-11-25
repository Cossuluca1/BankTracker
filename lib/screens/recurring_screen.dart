import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/recurring_expense.dart';
import '../providers/bank_tracker_provider.dart';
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
    final discreet = provider.discreetMode;
    final list = provider.recurringExpenses;
    final reserve = provider.liveRecurringReserve;
    final paidNow = provider.paidRecurringIdsCurrentMonth;
    final linkedCounts = provider.linkedInstallmentCounts;
    final now = DateTime.now();

    final activeList = <RecurringExpense>[];
    final completedList = <RecurringExpense>[];
    for (final r in list) {
      final linked = linkedCounts[r.id] ?? 0;
      if (r.isCompleted(linked)) {
        completedList.add(r);
      } else {
        activeList.add(r);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Spese Fisse & Rate'),
        actions: buildGlobalAppBarActions(context),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_recurring',
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nuova Fissa'),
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
                      Text(
                        'Impegno Fisso Mensile',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.fixedAccent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${activeList.where((e) => e.isActive).length} attive',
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
                          label: 'Da pagare mese',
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
                          label: 'Riserva rate future',
                          value: MoneyFormatter.format(
                            reserve.futureMultiplierReserve,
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
                      'Totale bloccato sul Saldo Spendibile: ${MoneyFormatter.format(reserve.totalReservedFromBalance, discreet: discreet)}',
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

          if (activeList.isEmpty && completedList.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: [
                    Icon(
                      Icons.event_repeat_rounded,
                      size: 52,
                      color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Nessuna spesa fissa configurata',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Aggiungi spese ricorrenti mensili (Affitto, Netflix, Bollette) oppure piani A Rate (es. 3 rate PayPal, finanziamenti) per proteggere il saldo reale.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            ...activeList.map((rec) {
              final linked = linkedCounts[rec.id] ?? 0;
              return _buildRecurringCard(
                context: context,
                provider: provider,
                rec: rec,
                linkedCount: linked,
                isPaidThisMonth: paidNow.contains(rec.id),
                now: now,
                discreet: discreet,
                isCompletedSection: false,
              );
            }),

            // Collapsible Completed Installments section
            if (completedList.isNotEmpty) ...[
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.task_alt_rounded, color: AppColors.emerald),
                      title: Text(
                        'Rate Completate (${completedList.length})',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                      ),
                      subtitle: const Text(
                        'Piani a rate conclusi — non incidono più sul saldo',
                        style: TextStyle(fontSize: 11.5),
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
                            return _buildRecurringCard(
                              context: context,
                              provider: provider,
                              rec: rec,
                              linkedCount: linked,
                              isPaidThisMonth: paidNow.contains(rec.id),
                              now: now,
                              discreet: discreet,
                              isCompletedSection: true,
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
    required bool isPaidThisMonth,
    required DateTime now,
    required bool discreet,
    required bool isCompletedSection,
  }) {
    final theme = Theme.of(context);
    final cat = provider.categoryById(rec.categoryId);
    final dueDate = rec.dueDateForMonth(now.year, now.month);
    final dueStr = DateFormat('d MMM', 'it_IT').format(dueDate);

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
            color: (isPaidThisMonth || isCompletedSection)
                ? AppColors.emerald.withValues(alpha: 0.45)
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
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
                          provider.accounts.length > 1
                              ? '${cat.name} • ${provider.accountById(rec.accountId).name} • Giorno ${rec.dayOfMonth}'
                              : '${cat.name} • Giorno ${rec.dayOfMonth}',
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
                        rec.isInstallment ? 'al mese' : 'ogni mese',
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

              // Mode Box: either "Ricorrente ogni mese" or "A Rate (N mesi)" with inline controls
              if (!isCompletedSection)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                  decoration: BoxDecoration(
                    color: rec.isInstallment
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
                                : Icons.all_inclusive_rounded,
                            size: 16,
                            color: rec.isInstallment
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
                                      ? 'Piano a Rate ($paidInst/${rec.totalInstallments} pagate)'
                                      : 'Ricorrente ogni mese',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: rec.isInstallment
                                        ? AppColors.fixedAccent
                                        : theme.colorScheme.onSurface,
                                  ),
                                ),
                                Text(
                                  rec.isInstallment
                                      ? (rec.reserveAllRemaining
                                          ? 'Residuo: $remInst rat${remInst == 1 ? "a" : "e"} (${MoneyFormatter.format(remAmount, discreet: discreet)} bloccati)'
                                          : 'Residuo: $remInst rat${remInst == 1 ? "a" : "e"} (${MoneyFormatter.format(remAmount, discreet: discreet)} • scala solo mese)')
                                      : 'Si ripete ogni mese senza scadenza',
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
                              suffix: 'rate',
                              singularSuffix: 'rata',
                              onChanged: (val) =>
                                  provider.updateRecurringInstallments(rec, val),
                            )
                          else
                            TextButton(
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                              ),
                              onPressed: () =>
                                  provider.updateRecurringInstallments(rec, 3),
                              child: const Text(
                                'Passa a rate',
                                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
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
                          'Completata ($paidInst/${rec.totalInstallments} ${rec.totalInstallments == 1 ? "rata" : "rate"} • Totale ${MoneyFormatter.format(rec.totalPlanAmount ?? rec.amount, discreet: discreet)})',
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
                          suffix: 'rate',
                          singularSuffix: 'rata',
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
                      icon: isPaidThisMonth
                          ? Icons.check_circle_rounded
                          : Icons.schedule_rounded,
                      label: isPaidThisMonth
                          ? 'Pagata questo mese'
                          : 'Prevista il $dueStr',
                      color: isPaidThisMonth ? AppColors.emerald : AppColors.warning,
                    ),
                  if (rec.autoInsert && !isCompletedSection)
                    const _TagChip(
                      icon: Icons.bolt_rounded,
                      label: 'Auto',
                      color: AppColors.info,
                    ),
                  if (rec.enableNotification && !isCompletedSection)
                    _TagChip(
                      icon: Icons.notifications_outlined,
                      label: rec.notifyDaysBefore == 0
                          ? 'Avviso stesso giorno'
                          : 'Avviso -${rec.notifyDaysBefore}gg',
                      color: Colors.amber.shade700,
                    ),
                ],
              ),
              const SizedBox(height: 10),
              const Divider(height: 1),
              const SizedBox(height: 6),
              Row(
                children: [
                  if (!isCompletedSection && !isPaidThisMonth && rec.isActive)
                    FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.check_rounded, size: 16),
                      label: Text(
                        rec.isInstallment
                            ? 'Registra rata ${paidInst + 1}/${rec.totalInstallments}'
                            : 'Registra ora',
                        style: const TextStyle(fontSize: 12),
                      ),
                      onPressed: () {
                        provider.registerRecurringManually(
                          rec,
                          year: now.year,
                          month: now.month,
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
                          ? 'Blocca tutte le rate residue (tocca per scalare solo il mese)'
                          : 'Scala solo il mese (tocca per bloccare tutte le rate residue)',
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
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Elimina spesa fissa'),
        content: Text(
          'Rimuovere "${rec.title}"?\nLe transazioni già registrate resteranno nello storico.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Annulla')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Elimina'),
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

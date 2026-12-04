import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/l10n_ext.dart';
import '../models/analytics_models.dart';
import '../models/recurring_expense.dart';
import '../providers/bank_tracker_provider.dart';
import '../services/finance_engine.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bar_actions.dart';
import '../widgets/balance_edit_dialog.dart';
import '../widgets/bank_tracker_logo.dart';
import '../widgets/monthly_budget_dialog.dart';
import '../widgets/transaction_tile.dart';
import 'add_transaction_screen.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onGoToTab;

  const HomeScreen({super.key, required this.onGoToTab});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<BankTrackerProvider>();
    final l10n = context.l10n;
    final discreet = provider.discreetMode;
    final now = DateTime.now();

    final reserve = provider.activeHomeRecurringReserve;
    final futureExpenses = provider.activeHomeFutureExpensesReserve;
    final spendable = provider.activeHomeSpendableBalance;
    final currentBalance = provider.activeHomeBalance;
    final selectedAcc = provider.selectedHomeAccount;
    final accounts = provider.accounts;
    final monthlyBudgetStatus = provider.currentMonthBudgetStatus;
    final budgetAlerts = provider.currentMonthBudgetAlerts;
    final monthSummary = provider.selectedMonthSummary;
    final dueSoonAlerts = provider.dueSoonAlerts();

    final paidIdsNow = provider.paidRecurringIdsCurrentMonth;
    final nextMonth = DateTime(now.year, now.month + 1, 1);
    final paidIdsNextMonth = FinanceEngine.paidRecurringIdsForMonth(
      provider.allTransactions,
      nextMonth.year,
      nextMonth.month,
    );
    final linkedCounts = provider.linkedInstallmentCounts;
    final today = DateTime(now.year, now.month, now.day);
    final windowEndExclusive = DateTime(
      now.year,
      now.month,
      now.day + FinanceEngine.futureExpenseReserveWindowDays + 1,
    );
    final upcomingFixed = <(RecurringExpense, DateTime)>[];
    for (final r in provider.recurringExpenses) {
      if (!r.isActive) continue;
      if (selectedAcc != null && r.accountId != selectedAcc.id) continue;
      if (r.isCompleted(linkedCounts[r.id] ?? 0)) continue;
      if (r.isPeriodic) {
        if (r.isDueInMonth(now.year, now.month)) {
          final due = r.dueDateForMonth(now.year, now.month);
          if (!provider.isRecurringPaidForOccurrence(r, due)) {
            upcomingFixed.add((r, due));
          }
        } else {
          final nextDue = r.nextDueDateOnOrAfter(nextMonth);
          if (!nextDue.isBefore(today) &&
              nextDue.isBefore(windowEndExclusive) &&
              !provider.isRecurringPaidForOccurrence(r, nextDue)) {
            upcomingFixed.add((r, nextDue));
          }
        }
      } else if (r.isInstallment) {
        if (!paidIdsNow.contains(r.id)) {
          upcomingFixed.add((r, r.dueDateForMonth(now.year, now.month)));
        } else if (!paidIdsNextMonth.contains(r.id)) {
          upcomingFixed.add(
            (r, r.dueDateForMonth(nextMonth.year, nextMonth.month)),
          );
        }
      } else if (!paidIdsNow.contains(r.id)) {
        upcomingFixed.add((r, r.dueDateForMonth(now.year, now.month)));
      }
    }
    upcomingFixed.sort((a, b) => a.$2.compareTo(b.$2));

    final recentTxs = provider.allTransactions.take(5).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            BankTrackerLogo(size: 32),
            SizedBox(width: 10),
            Flexible(
              child: Text(
                'BankTracker',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: buildGlobalAppBarActions(context),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_home',
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.newExpense),
      ),
      body: provider.isLoading
          ? const _HomeSkeleton()
          : RefreshIndicator(
              onRefresh: () async {
                await provider.onAppResumed();
                await provider.reloadAll();
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                children: [
                  // HERO FINTECH CARD
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        stops: [0.0, 0.52, 1.0],
                        colors: [
                          Color(0xFF0B1220),
                          Color(0xFF0D2B38),
                          Color(0xFF064E3B),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(AppRadii.hero),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                      boxShadow: AppTheme.heroShadow(theme.brightness),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Semantics(
                                button: true,
                                label: l10n.editBalanceTitle,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    showDialog(
                                      context: context,
                                      builder: (_) => BalanceEditDialog(
                                        accountId: selectedAcc?.id,
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: Colors.white.withValues(alpha: 0.10),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          selectedAcc?.icon ?? Icons.account_balance_outlined,
                                          size: 14,
                                          color: AppColors.heroTextSecondary,
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            '${selectedAcc != null ? l10n.localizedAccountName(selectedAcc) : (accounts.length > 1 ? l10n.allAccounts : l10n.localizedAccountName(provider.defaultAccount))}: ${MoneyFormatter.format(currentBalance, discreet: discreet)}',
                                            overflow: TextOverflow.ellipsis,
                                            style: MoneyFormatter.tabular(const TextStyle(
                                              color: AppColors.heroTextPrimary,
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w600,
                                            )),
                                          ),
                                        ),
                                        const SizedBox(width: 5),
                                        const Icon(
                                          Icons.edit_outlined,
                                          size: 13,
                                          color: AppColors.heroTextSecondary,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: (spendable >= 0
                                        ? AppColors.emeraldLight
                                        : AppColors.expense)
                                    .withValues(alpha: 0.22),
                                borderRadius: BorderRadius.circular(AppRadii.badge),
                                border: Border.all(
                                  color: (spendable >= 0
                                          ? AppColors.heroPositive
                                          : AppColors.heroNegative)
                                      .withValues(alpha: 0.28),
                                ),
                              ),
                              child: Text(
                                spendable >= 0 ? l10n.availableStatus : l10n.underReserveStatus,
                                style: TextStyle(
                                  color: spendable >= 0
                                      ? AppColors.heroPositive
                                      : AppColors.heroNegative,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(
                          l10n.realSpendableBalance,
                          style: const TextStyle(
                            color: AppColors.heroTextSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            MoneyFormatter.format(spendable, discreet: discreet),
                            style: MoneyFormatter.tabular(const TextStyle(
                              color: AppColors.heroTextPrimary,
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1.0,
                            )),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _buildSpendableSubtitle(
                            l10n: l10n,
                            pendingThisMonth: reserve.pendingThisMonth,
                            futureInstallments: reserve.futureMultiplierReserve,
                            upcomingPeriodic: reserve.upcomingPeriodicReserve,
                            futureExpenses: futureExpenses,
                            discreet: discreet,
                          ),
                          style: const TextStyle(
                            color: AppColors.heroTextMuted,
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(AppRadii.input),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.08),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _HeroMetric(
                                  label: l10n.monthIncome,
                                  value: MoneyFormatter.format(
                                    monthSummary.income,
                                    discreet: discreet,
                                  ),
                                  valueColor: AppColors.heroPositive,
                                ),
                              ),
                              Container(width: 1, height: 30, color: Colors.white12),
                              Expanded(
                                child: _HeroMetric(
                                  label: l10n.monthExpenses,
                                  value: MoneyFormatter.format(
                                    monthSummary.totalRealExpenses,
                                    discreet: discreet,
                                  ),
                                  valueColor: AppColors.heroNegative,
                                ),
                              ),
                              Container(width: 1, height: 30, color: Colors.white12),
                              Expanded(
                                child: _HeroMetric(
                                  label: l10n.monthSurplus,
                                  value: MoneyFormatter.format(
                                    monthSummary.projectedNet,
                                    discreet: discreet,
                                    showPlus: true,
                                  ),
                                  valueColor: monthSummary.isSurplus
                                      ? AppColors.heroPositive
                                      : AppColors.heroNegative,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // MULTI-ACCOUNT HORIZONTAL STRIP (intrinsic height — safe at high font scales)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (accounts.length > 1)
                            _AccountStripCard(
                              label: l10n.allAccounts,
                              amountText: MoneyFormatter.format(
                                provider.currentMainBalance,
                                discreet: discreet,
                              ),
                              icon: Icons.account_balance_wallet_rounded,
                              accentColor: AppColors.emerald,
                              selected: selectedAcc == null,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                provider.setSelectedHomeAccount(null);
                              },
                            ),
                          ...accounts.map((acc) {
                            final bal = provider.balanceForAccount(acc.id);
                            return _AccountStripCard(
                              label: l10n.localizedAccountName(acc),
                              amountText: MoneyFormatter.format(bal, discreet: discreet),
                              icon: acc.icon,
                              accentColor: acc.color,
                              selected: selectedAcc?.id == acc.id,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                provider.setSelectedHomeAccount(
                                  selectedAcc?.id == acc.id ? null : acc.id,
                                );
                              },
                              onLongPress: () => showAccountFormDialog(context, initial: acc),
                            );
                          }),
                          if (accounts.length > 1)
                            _AccountActionChip(
                              icon: Icons.swap_horiz_rounded,
                              label: l10n.transfer,
                              color: AppColors.info,
                              onTap: () => showAccountTransferDialog(
                                context,
                                initialFromAccountId: selectedAcc?.id,
                              ),
                            ),
                          _AccountActionChip(
                            icon: Icons.add_card_rounded,
                            label: l10n.newAccount,
                            color: AppColors.emerald,
                            onTap: () => showAccountFormDialog(context),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // MONTHLY SPENDING BUDGET CARD (visible only when configured)
                  if (monthlyBudgetStatus != null) ...[
                    _MonthlyBudgetCard(
                      status: monthlyBudgetStatus,
                      discreet: discreet,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        showMonthlyBudgetDialog(context);
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],

                  // PATRIMONIO & SALVADANAI STRIP
                  Card(
                    child: InkWell(
                      onTap: () => onGoToTab(3),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.info.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.savings_rounded,
                                color: AppColors.info,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.totalNetWorth,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    MoneyFormatter.format(
                                      provider.totalNetWorth,
                                      discreet: discreet,
                                    ),
                                    style: MoneyFormatter.tabular(const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                    )),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${l10n.savingsPotsTitle} (${provider.savingsPots.length})',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  MoneyFormatter.format(
                                    provider.totalSavings,
                                    discreet: discreet,
                                  ),
                                  style: MoneyFormatter.tabular(const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.info,
                                  )),
                                ),
                              ],
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // BUDGET ALERTS BANNER (categories >= 80% variable spend this month)
                  if (budgetAlerts.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Card(
                      color: (budgetAlerts.any((b) => b.isExceeded)
                              ? AppColors.expense
                              : AppColors.warning)
                          .withValues(alpha: 0.09),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(
                          color: (budgetAlerts.any((b) => b.isExceeded)
                                  ? AppColors.expense
                                  : AppColors.warning)
                              .withValues(alpha: 0.4),
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => onGoToTab(4),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.pie_chart_outline_rounded,
                                    size: 18,
                                    color: budgetAlerts.any((b) => b.isExceeded)
                                        ? AppColors.expense
                                        : AppColors.warning,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      l10n.monthlyBudgetAlertTitle,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    l10n.navAnalytics,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              ...budgetAlerts.take(3).map((b) {
                                final color = b.isExceeded
                                    ? AppColors.expense
                                    : AppColors.warning;
                                final pct = (b.ratio * 100).round();
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(b.category.icon, size: 15, color: b.category.color),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              l10n.localizedCategoryName(b.category),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 12.5,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          Text(
                                            '${MoneyFormatter.format(b.spentVariable, discreet: discreet)} / ${MoneyFormatter.format(b.budget, discreet: discreet)} ($pct%)',
                                            style: MoneyFormatter.tabular(TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w800,
                                              color: color,
                                            )),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: LinearProgressIndicator(
                                          value: b.clampedProgress,
                                          minHeight: 5,
                                          backgroundColor: color.withValues(alpha: 0.16),
                                          valueColor: AlwaysStoppedAnimation(color),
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
                    ),
                  ],

                  // DUE-SOON FIXED EXPENSE ALERT BANNER (<= notifyDaysBefore, default 2 days)
                  if (dueSoonAlerts.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Card(
                      color: AppColors.warning.withValues(alpha: 0.10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(
                          color: AppColors.warning.withValues(alpha: 0.4),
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
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: AppColors.warning.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.notifications_active_rounded,
                                    color: AppColors.warning,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.dueSoonTitle,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Text(
                                        dueSoonAlerts.length == 1
                                            ? l10n.dueSoonCountSingle
                                            : l10n.dueSoonCountPlural(dueSoonAlerts.length),
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: theme.colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ...dueSoonAlerts.map((alert) {
                              final isOneOff = alert.isOneOffTransaction;
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: theme.cardTheme.color,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              alert.title,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 13.5,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            Text(
                                              isOneOff
                                                  ? '${alert.urgencyLabel} • ${l10n.plannedSuffix}'
                                                  : alert.urgencyLabel,
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.warning,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        MoneyFormatter.format(
                                          alert.amount,
                                          discreet: discreet,
                                        ),
                                        style: MoneyFormatter.tabular(const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13.5,
                                        )),
                                      ),
                                      const SizedBox(width: 8),
                                      FilledButton.tonal(
                                        style: FilledButton.styleFrom(
                                          visualDensity: VisualDensity.compact,
                                          padding: const EdgeInsets.symmetric(horizontal: 10),
                                        ),
                                        onPressed: () {
                                          if (isOneOff && alert.transaction != null) {
                                            provider.dismissOneOffReminder(alert.transaction!);
                                          } else if (alert.expense != null) {
                                            provider.registerRecurringManually(
                                              alert.expense!,
                                              year: alert.dueDate.year,
                                              month: alert.dueDate.month,
                                            );
                                          }
                                        },
                                        child: Text(
                                          isOneOff ? l10n.ok : l10n.markPaid,
                                          style: const TextStyle(fontSize: 11.5),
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
                  ],

                  const SizedBox(height: AppSpacing.xl),

                  // PROSSIME SCADENZE FISSE
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          l10n.upcomingFixedTitle,
                          style: theme.textTheme.titleMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      TextButton(
                        onPressed: () => onGoToTab(1),
                        child: Text(l10n.manage),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  if (upcomingFixed.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.emerald,
                              size: 22,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                provider.recurringExpenses.isEmpty
                                    ? l10n.noFixedConfiguredHint
                                    : l10n.allFixedPaidThisMonth,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Card(
                      child: Column(
                        children: upcomingFixed.map((entry) {
                          final rec = entry.$1;
                          final due = entry.$2;
                          final isOtherMonth =
                              due.year != now.year || due.month != now.month;
                          final cat = provider.categoryById(rec.categoryId);
                          return ListTile(
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: cat.color.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(cat.icon, color: cat.color, size: 19),
                            ),
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    rec.title,
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (rec.isInstallment)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.fixedAccent.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      '${rec.paidCount(linkedCounts[rec.id] ?? 0)}/${rec.totalInstallments}',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.fixedAccent,
                                      ),
                                    ),
                                  )
                                else if (rec.isPeriodic)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.fixedAccent.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      l10n.frequencyLabelFor(rec.intervalMonths),
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.fixedAccent,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            subtitle: Text(
                              l10n.dueOnDate(
                                DateFormat('d MMMM', provider.effectiveIntlLocale).format(due),
                              ),
                              style: TextStyle(
                                fontSize: 12,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  MoneyFormatter.format(rec.amount, discreet: discreet),
                                  style: MoneyFormatter.tabular(const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                  )),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.check_circle_outline_rounded),
                                  color: AppColors.emerald,
                                  tooltip: l10n.markPaidNowTooltip,
                                  onPressed: () {
                                    provider.registerRecurringManually(
                                      rec,
                                      year: due.year,
                                      month: due.month,
                                      transactionDate:
                                          (isOtherMonth && rec.isPeriodic)
                                              ? now
                                              : null,
                                    );
                                  },
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                  const SizedBox(height: AppSpacing.xl),

                  // RECENT TRANSACTIONS
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          l10n.recentTransactions,
                          style: theme.textTheme.titleMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (recentTxs.isNotEmpty)
                        TextButton(
                          onPressed: () => onGoToTab(2),
                          child: Text(l10n.seeAll),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  if (recentTxs.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                Icons.receipt_long_rounded,
                                size: 26,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n.noTransactionsYet,
                              style: theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.noTransactionsHint,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 16),
                            FilledButton.tonalIcon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const AddTransactionScreen(),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: Text(l10n.newExpense),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Card(
                      child: Column(
                        children: [
                          for (int i = 0; i < recentTxs.length; i++) ...[
                            if (i > 0) const Divider(height: 1),
                            TransactionTile(transaction: recentTxs[i]),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  String _buildSpendableSubtitle({
    required AppLocalizations l10n,
    required double pendingThisMonth,
    required double futureInstallments,
    required double upcomingPeriodic,
    required double futureExpenses,
    required bool discreet,
  }) {
    final pendingFmt = MoneyFormatter.format(pendingThisMonth, discreet: discreet);
    final parts = <String>[
      l10n.spendablePartPending(pendingFmt),
    ];
    if (futureInstallments > 0) {
      parts.add(
        l10n.spendablePartInstallments(
          MoneyFormatter.format(futureInstallments, discreet: discreet),
        ),
      );
    }
    if (upcomingPeriodic > 0) {
      parts.add(
        l10n.spendablePartPeriodic(
          MoneyFormatter.format(upcomingPeriodic, discreet: discreet),
        ),
      );
    }
    if (futureExpenses > 0) {
      parts.add(
        l10n.spendablePartFuture(
          MoneyFormatter.format(futureExpenses, discreet: discreet),
        ),
      );
    }
    if (parts.length == 1) {
      return l10n.spendableNetOnlyPending(pendingFmt);
    }
    return l10n.spendableNetPrefix(parts.join(', '));
  }
}

class _HeroMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _HeroMetric({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.heroTextMuted,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: MoneyFormatter.tabular(TextStyle(
                color: valueColor,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              )),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountStripCard extends StatelessWidget {
  final String label;
  final String amountText;
  final IconData icon;
  final Color accentColor;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _AccountStripCard({
    required this.label,
    required this.amountText,
    required this.icon,
    required this.accentColor,
    required this.selected,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        button: true,
        selected: selected,
        label: '$label, $amountText',
        child: Material(
          color: selected
              ? accentColor.withValues(alpha: 0.14)
              : theme.cardTheme.color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: selected
                  ? accentColor
                  : theme.colorScheme.outlineVariant.withValues(alpha: 0.65),
              width: selected ? 1.6 : 1.0,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            onLongPress: onLongPress,
            child: Container(
              constraints: const BoxConstraints(minWidth: 132, maxWidth: 175, minHeight: 72),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 15, color: accentColor),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? accentColor
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      amountText,
                      style: MoneyFormatter.tabular(const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                      )),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _AccountActionChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: theme.cardTheme.color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: color.withValues(alpha: 0.4),
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minWidth: 84, minHeight: 72),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 19, color: color),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle;
    final card = isDark ? AppColors.midnightCard : Colors.white;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    Widget block({double? width, required double height, double radius = 12}) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: base,
          borderRadius: BorderRadius.circular(radius),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
      physics: const NeverScrollableScrollPhysics(),
      children: [
        Container(
          height: 215,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(AppRadii.hero),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  block(width: 140, height: 26, radius: 10),
                  block(width: 78, height: 24, radius: 8),
                ],
              ),
              const SizedBox(height: 22),
              block(width: 130, height: 14, radius: 6),
              const SizedBox(height: 10),
              block(width: 210, height: 34, radius: 10),
              const Spacer(),
              block(height: 48, radius: 14),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: block(height: 72, radius: 16)),
            const SizedBox(width: 8),
            Expanded(child: block(height: 72, radius: 16)),
          ],
        ),
        const SizedBox(height: 12),
        block(height: 70, radius: AppRadii.card),
        const SizedBox(height: 20),
        block(width: 150, height: 18, radius: 6),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(color: border),
          ),
          child: Column(
            children: [
              block(height: 48, radius: 12),
              const SizedBox(height: 10),
              block(height: 48, radius: 12),
              const SizedBox(height: 10),
              block(height: 48, radius: 12),
            ],
          ),
        ),
      ],
    );
  }
}

class _MonthlyBudgetCard extends StatelessWidget {
  final MonthlyBudgetStatus status;
  final bool discreet;
  final VoidCallback onTap;

  const _MonthlyBudgetCard({
    required this.status,
    required this.discreet,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final pct = (status.ratio * 100).round();
    final Color statusColor = status.isExceeded
        ? AppColors.expense
        : (status.isWarning ? AppColors.warning : AppColors.emerald);

    final modeTag = status.includeFixed
        ? l10n.monthlyBudgetModeAllTag
        : l10n.monthlyBudgetModeVariableTag;

    return Card(
      shape: status.needsAlert
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.card),
              side: BorderSide(color: statusColor.withValues(alpha: 0.42)),
            )
          : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.card),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      status.isExceeded
                          ? Icons.warning_amber_rounded
                          : Icons.track_changes_rounded,
                      color: statusColor,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.monthlyBudgetCardTitle,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          modeTag,
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppRadii.badge),
                    ),
                    child: Text(
                      '$pct%',
                      style: MoneyFormatter.tabular(TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: statusColor,
                      )),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.tune_rounded,
                    size: 17,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          status.isExceeded
                              ? l10n.monthlyBudgetOverspentLabel(
                                  MoneyFormatter.format(
                                    status.overspent,
                                    discreet: discreet,
                                  ),
                                )
                              : l10n.monthlyBudgetRemainingLabel,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: status.isExceeded
                                ? AppColors.expense
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            MoneyFormatter.format(
                              status.remaining,
                              discreet: discreet,
                            ),
                            style: MoneyFormatter.tabular(TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                              color: status.isExceeded
                                  ? AppColors.expense
                                  : theme.colorScheme.onSurface,
                            )),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (status.remaining > 0) ...[
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        l10n.monthlyBudgetDailyAllowance(
                          MoneyFormatter.format(
                            status.dailyAllowance,
                            discreet: discreet,
                          ),
                        ),
                        style: MoneyFormatter.tabular(TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurfaceVariant,
                        )),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: status.clampedProgress,
                  minHeight: 7,
                  backgroundColor: statusColor.withValues(alpha: 0.14),
                  valueColor: AlwaysStoppedAnimation(statusColor),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      l10n.monthlyBudgetSpentOf(
                        MoneyFormatter.format(status.spent, discreet: discreet),
                        MoneyFormatter.format(status.budget, discreet: discreet),
                      ),
                      style: MoneyFormatter.tabular(TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurfaceVariant,
                      )),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

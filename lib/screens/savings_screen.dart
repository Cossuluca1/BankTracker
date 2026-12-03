import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../l10n/l10n_ext.dart';
import '../models/icon_catalog.dart';
import '../models/savings_pot.dart';
import '../providers/bank_tracker_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bar_actions.dart';

class SavingsScreen extends StatelessWidget {
  const SavingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<BankTrackerProvider>();
    final l10n = context.l10n;
    final discreet = provider.discreetMode;
    final pots = provider.savingsPots;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.savingsTitle),
        actions: buildGlobalAppBarActions(context),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_savings',
        onPressed: () => _openPotForm(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.newPotBtn),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          // Summary card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: [0.0, 0.52, 1.0],
                colors: [
                  Color(0xFF0B1220),
                  Color(0xFF0D2A45),
                  Color(0xFF0369A1),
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
                Text(
                  l10n.totalSavingsLabel,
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
                    MoneyFormatter.format(provider.totalSavings, discreet: discreet),
                    style: MoneyFormatter.tabular(const TextStyle(
                      color: AppColors.heroTextPrimary,
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.8,
                    )),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(AppRadii.input),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              provider.accounts.length > 1
                                  ? l10n.allAccounts
                                  : l10n.localizedAccountName(provider.defaultAccount),
                              style: const TextStyle(
                                color: AppColors.heroTextMuted,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                MoneyFormatter.format(
                                  provider.currentMainBalance,
                                  discreet: discreet,
                                ),
                                style: MoneyFormatter.tabular(const TextStyle(
                                  color: AppColors.heroTextPrimary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14.5,
                                )),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              l10n.totalNetWorth,
                              style: const TextStyle(
                                color: AppColors.heroTextMuted,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                MoneyFormatter.format(
                                  provider.totalNetWorth,
                                  discreet: discreet,
                                ),
                                style: MoneyFormatter.tabular(const TextStyle(
                                  color: AppColors.heroInfo,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15.5,
                                )),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.savingsHeroHint,
                  style: const TextStyle(
                    color: AppColors.heroTextMuted,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (pots.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.info.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.savings_outlined,
                        size: 28,
                        color: AppColors.info,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l10n.noSavingsTitle,
                      style: theme.textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.noSavingsSubtitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.tonalIcon(
                      onPressed: () => _openPotForm(context),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(l10n.newPotBtn),
                    ),
                  ],
                ),
              ),
            )
          else
            ...pots.map((pot) {
              final progress = pot.progress;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: pot.color.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(pot.icon, color: pot.color, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    pot.name,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  if (pot.targetAmount != null && pot.targetAmount! > 0)
                                    Text(
                                      l10n.goalAmountLabel(MoneyFormatter.format(pot.targetAmount!, discreet: discreet)),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Text(
                              MoneyFormatter.format(pot.balance, discreet: discreet),
                              style: MoneyFormatter.tabular(TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: pot.color,
                              )),
                            ),
                          ],
                        ),
                        if (progress != null) ...[
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 8,
                              backgroundColor: pot.color.withValues(alpha: 0.14),
                              valueColor: AlwaysStoppedAnimation(pot.color),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.percentReachedLabel((progress * 100).toStringAsFixed(0)),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        const Divider(height: 1),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.tonalIcon(
                                icon: const Icon(Icons.arrow_downward_rounded, size: 16),
                                label: Text(l10n.depositBtn, style: const TextStyle(fontSize: 12.5)),
                                onPressed: () => _openTransferDialog(
                                  context,
                                  pot: pot,
                                  isDeposit: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.arrow_upward_rounded, size: 16),
                                label: Text(l10n.withdrawBtn, style: const TextStyle(fontSize: 12.5)),
                                onPressed: pot.balance > 0
                                    ? () => _openTransferDialog(
                                          context,
                                          pot: pot,
                                          isDeposit: false,
                                        )
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 20),
                              onPressed: () => _openPotForm(context, initial: pot),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, size: 20),
                              color: AppColors.expense,
                              onPressed: () => _confirmDelete(context, pot),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Future<void> _openTransferDialog(
    BuildContext context, {
    required SavingsPot pot,
    required bool isDeposit,
  }) async {
    final amountCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    final provider = context.read<BankTrackerProvider>();
    String selectedAccountId = provider.defaultAccount.id;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final l10n = ctx.l10n;
          final acc = provider.accountById(selectedAccountId);
          final accName = l10n.localizedAccountName(acc);
          return AlertDialog(
            title: Text(isDeposit ? l10n.depositToPotTitle(pot.name) : l10n.withdrawFromPotTitle(pot.name)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isDeposit
                      ? l10n.depositTransferDesc(accName, pot.name)
                      : l10n.withdrawTransferDesc(pot.name, accName),
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                  ),
                ),
                if (provider.accounts.length > 1) ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedAccountId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: isDeposit ? l10n.fromAccount : l10n.toAccount,
                      isDense: true,
                    ),
                    items: provider.accounts.map((a) {
                      return DropdownMenuItem(
                        value: a.id,
                        child: Row(
                          children: [
                            Icon(a.icon, size: 17, color: a.color),
                            const SizedBox(width: 8),
                            Expanded(child: Text(l10n.localizedAccountName(a), overflow: TextOverflow.ellipsis)),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => selectedAccountId = v);
                    },
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: amountCtrl,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d+[\.,]?\d{0,2}')),
                  ],
                  decoration: InputDecoration(
                    labelText: l10n.amountWithSymbol(MoneyFormatter.currencySymbol),
                    prefixIcon: Icon(MoneyFormatter.currencyIcon),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: notesCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.notesOptional,
                    isDense: true,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l10n.cancel)),
              FilledButton(
                onPressed: () async {
                  final amt = double.tryParse(amountCtrl.text.replaceAll(',', '.'));
                  if (amt == null || amt <= 0) return;
                  if (isDeposit) {
                    await provider.depositToSavingsPot(
                      pot: pot,
                      amount: amt,
                      accountId: selectedAccountId,
                      notes: notesCtrl.text,
                    );
                  } else {
                    await provider.withdrawFromSavingsPot(
                      pot: pot,
                      amount: amt,
                      accountId: selectedAccountId,
                      notes: notesCtrl.text,
                    );
                  }
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: Text(isDeposit ? l10n.depositBtn : l10n.withdrawBtn),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openPotForm(BuildContext context, {SavingsPot? initial}) async {
    final nameCtrl = TextEditingController(text: initial?.name ?? '');
    final balCtrl = TextEditingController(
      text: initial != null ? initial.balance.toStringAsFixed(2) : '0.00',
    );
    final targetCtrl = TextEditingController(
      text: initial?.targetAmount != null ? initial!.targetAmount!.toStringAsFixed(2) : '',
    );
    String iconKey = initial?.iconKey ?? 'savings';
    int colorVal = initial?.colorValue ?? IconCatalog.palette.first;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final l10n = ctx.l10n;
          return AlertDialog(
          title: Text(initial == null ? l10n.newPotBtn : l10n.editPotTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.nameRequiredLabel,
                    hintText: l10n.potNameHint,
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: balCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d+[\.,]?\d{0,2}')),
                  ],
                  decoration: InputDecoration(
                    labelText: l10n.currentBalanceWithSymbol(MoneyFormatter.currencySymbol),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: targetCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d+[\.,]?\d{0,2}')),
                  ],
                  decoration: InputDecoration(
                    labelText: l10n.optionalGoalWithSymbol(MoneyFormatter.currencySymbol),
                    hintText: l10n.leaveEmptyIfNotNeeded,
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                Text(l10n.iconLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    'savings',
                    'shield',
                    'account_balance',
                    'beach_access',
                    'home',
                    'directions_car',
                    'flight',
                    'trending_up',
                  ].map((k) {
                    final sel = iconKey == k;
                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => setState(() => iconKey = k),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: sel
                              ? Color(colorVal).withValues(alpha: 0.2)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: sel
                                ? Color(colorVal)
                                : Theme.of(ctx).colorScheme.outlineVariant,
                          ),
                        ),
                        child: Icon(IconCatalog.getIcon(k), size: 20, color: Color(colorVal)),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Text(l10n.colorLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: IconCatalog.palette.map((c) {
                    final sel = colorVal == c;
                    return GestureDetector(
                      onTap: () => setState(() => colorVal = c),
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: Color(c),
                          shape: BoxShape.circle,
                          border: sel ? Border.all(color: Colors.white, width: 2.5) : null,
                          boxShadow: sel
                              ? [BoxShadow(color: Color(c).withValues(alpha: 0.6), blurRadius: 6)]
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l10n.cancel)),
            FilledButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;
                final bal = double.tryParse(balCtrl.text.replaceAll(',', '.')) ?? 0.0;
                final target = double.tryParse(targetCtrl.text.replaceAll(',', '.'));
                final pot = SavingsPot(
                  id: initial?.id ?? '',
                  name: name,
                  iconKey: iconKey,
                  colorValue: colorVal,
                  balance: bal,
                  targetAmount: (target != null && target > 0) ? target : null,
                  createdAt: initial?.createdAt,
                );
                await context.read<BankTrackerProvider>().saveSavingsPot(
                      pot,
                      isNew: initial == null,
                    );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: Text(l10n.save),
            ),
          ],
        );
        },
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, SavingsPot pot) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deletePotTitle),
        content: Text(l10n.deletePotConfirm(pot.name)),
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
      await context.read<BankTrackerProvider>().deleteSavingsPot(pot.id);
    }
  }
}

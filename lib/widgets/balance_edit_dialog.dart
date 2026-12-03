import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../l10n/l10n_ext.dart';
import '../models/account_item.dart';
import '../models/icon_catalog.dart';
import '../providers/bank_tracker_provider.dart';
import '../theme/app_theme.dart';

class BalanceEditDialog extends StatefulWidget {
  final String? accountId;

  const BalanceEditDialog({super.key, this.accountId});

  @override
  State<BalanceEditDialog> createState() => _BalanceEditDialogState();
}

class _BalanceEditDialogState extends State<BalanceEditDialog> {
  late TextEditingController _amountCtrl;
  late TextEditingController _nameCtrl;
  late String _targetAccountId;
  String? _initialDisplayedName;
  bool _editCurrent = true;

  @override
  void initState() {
    super.initState();
    final provider = context.read<BankTrackerProvider>();
    final acc = widget.accountId != null
        ? provider.accountById(widget.accountId!)
        : provider.defaultAccount;
    _targetAccountId = acc.id;
    _amountCtrl = TextEditingController(
      text: provider.balanceForAccount(acc.id).toStringAsFixed(2),
    );
    _nameCtrl = TextEditingController(text: acc.name);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialDisplayedName == null) {
      final acc = context.read<BankTrackerProvider>().accountById(_targetAccountId);
      final displayed = context.l10n.localizedAccountName(acc);
      _initialDisplayedName = displayed;
      _nameCtrl.text = displayed;
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<BankTrackerProvider>();
    final l10n = context.l10n;
    final acc = provider.accountById(_targetAccountId);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        '${l10n.editBalanceTitle}: ${l10n.localizedAccountName(acc)}',
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: l10n.accountCard,
                prefixIcon: const Icon(Icons.account_balance_outlined),
                isDense: true,
              ),
            ),
            const SizedBox(height: 14),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: true,
                  label: Text(l10n.realBalanceToday),
                  icon: const Icon(Icons.today_rounded, size: 16),
                ),
                ButtonSegment(
                  value: false,
                  label: Text(l10n.initialBalanceLabel),
                  icon: const Icon(Icons.flag_outlined, size: 16),
                ),
              ],
              selected: {_editCurrent},
              onSelectionChanged: (sel) {
                setState(() {
                  _editCurrent = sel.first;
                  _amountCtrl.text = _editCurrent
                      ? provider.balanceForAccount(acc.id).toStringAsFixed(2)
                      : acc.initialBalance.toStringAsFixed(2);
                });
              },
            ),
            const SizedBox(height: 14),
            Text(
              _editCurrent
                  ? l10n.realBalanceHelper
                  : l10n.initialBalanceHelper,
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^-?\d*[\.,]?\d{0,2}')),
              ],
              autofocus: true,
              style: MoneyFormatter.tabular(
                theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.primary,
                ),
              ),
              decoration: InputDecoration(
                prefixIcon: Icon(MoneyFormatter.currencyIcon),
                hintText: '0.00',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () async {
            final name = _nameCtrl.text.trim();
            final parsed = double.tryParse(_amountCtrl.text.replaceAll(',', '.'));
            var currentAcc = provider.accountById(_targetAccountId);
            final nameChanged = name.isNotEmpty && name != _initialDisplayedName;
            if (nameChanged && name != currentAcc.name) {
              currentAcc = currentAcc.copyWith(name: name);
              await provider.saveAccount(currentAcc);
            }
            if (parsed != null) {
              if (_editCurrent) {
                await provider.setAccountCurrentBalance(currentAcc.id, parsed);
              } else {
                await provider.saveAccount(
                  currentAcc.copyWith(initialBalance: parsed),
                );
              }
            }
            if (context.mounted) Navigator.of(context).pop();
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

/// Reusable dialog to create or edit an AccountItem (card, bank account, cash).
Future<void> showAccountFormDialog(
  BuildContext context, {
  AccountItem? initial,
}) async {
  final provider = context.read<BankTrackerProvider>();
  final l10n = context.l10n;
  final isNew = initial == null;
  final initialDisplayedName =
      initial != null ? l10n.localizedAccountName(initial) : '';
  final nameCtrl = TextEditingController(text: initialDisplayedName);
  final balCtrl = TextEditingController(
    text: initial != null
        ? provider.balanceForAccount(initial.id).toStringAsFixed(2)
        : '0.00',
  );
  String iconKey = initial?.iconKey ?? 'credit_card';
  int colorVal = initial?.colorValue ?? IconCatalog.palette[0];
  bool isDefault = initial?.isDefault ?? false;

  const accountIcons = [
    'account_balance',
    'credit_card',
    'wallet',
    'savings',
    'phone_android',
    'shopping_bag',
    'work',
    'shield',
  ];

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final dlgL10n = ctx.l10n;
        return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          isNew ? dlgL10n.newAccountDialogTitle : dlgL10n.editAccountDialogTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: nameCtrl,
                autofocus: isNew,
                decoration: InputDecoration(
                  labelText: dlgL10n.accountNameRequiredLabel,
                  hintText: dlgL10n.accountNameHint,
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: balCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^-?\d*[\.,]?\d{0,2}')),
                ],
                decoration: InputDecoration(
                  labelText: isNew
                      ? dlgL10n.currentBalanceWithSymbol(MoneyFormatter.currencySymbol)
                      : dlgL10n.realBalanceTodayWithSymbol(MoneyFormatter.currencySymbol),
                  prefixIcon: Icon(MoneyFormatter.currencyIcon),
                  isDense: true,
                ),
              ),
              if (provider.accounts.length > 1 || !isDefault) ...[
                const SizedBox(height: 6),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(
                    dlgL10n.defaultAccountTitle,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    dlgL10n.defaultAccountSubtitle,
                    style: const TextStyle(fontSize: 11),
                  ),
                  value: isDefault,
                  onChanged: (v) => setState(() => isDefault = v),
                ),
              ],
              const SizedBox(height: 8),
              Text(dlgL10n.iconLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: accountIcons.map((k) {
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
                      child: Icon(
                        IconCatalog.getIcon(k),
                        size: 20,
                        color: Color(colorVal),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Text(dlgL10n.colorLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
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
                            ? [
                                BoxShadow(
                                  color: Color(c).withValues(alpha: 0.6),
                                  blurRadius: 6,
                                ),
                              ]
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
          if (!isNew && provider.accounts.length > 1)
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppColors.expense),
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: ctx,
                  builder: (dCtx) => AlertDialog(
                    title: Text(dlgL10n.deleteAccountTitle),
                    content: Text(
                      dlgL10n.deleteAccountConfirm(dlgL10n.localizedAccountName(initial)),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dCtx).pop(false),
                        child: Text(dlgL10n.cancel),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
                        onPressed: () => Navigator.of(dCtx).pop(true),
                        child: Text(dlgL10n.delete),
                      ),
                    ],
                  ),
                );
                if (ok == true) {
                  await provider.deleteAccount(initial.id);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                }
              },
              child: Text(dlgL10n.delete),
            ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(dlgL10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) return;
              final parsedBal =
                  double.tryParse(balCtrl.text.replaceAll(',', '.')) ?? 0.0;
              if (isNew) {
                await provider.saveAccount(
                  AccountItem(
                    id: '',
                    name: name,
                    iconKey: iconKey,
                    colorValue: colorVal,
                    initialBalance: parsedBal,
                    isDefault: isDefault,
                  ),
                  isNew: true,
                );
              } else {
                final savedName =
                    name == initialDisplayedName ? initial.name : name;
                await provider.saveAccount(
                  initial.copyWith(
                    name: savedName,
                    iconKey: iconKey,
                    colorValue: colorVal,
                    isDefault: isDefault,
                  ),
                );
                await provider.setAccountCurrentBalance(initial.id, parsedBal);
              }
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: Text(dlgL10n.save),
          ),
        ],
      );
      },
    ),
  );
}

/// Quick dialog for transferring funds between two accounts (Giroconto).
Future<void> showAccountTransferDialog(
  BuildContext context, {
  String? initialFromAccountId,
}) async {
  final provider = context.read<BankTrackerProvider>();
  final accounts = provider.accounts;
  if (accounts.length < 2) return;

  String fromId = initialFromAccountId != null &&
          accounts.any((a) => a.id == initialFromAccountId)
      ? initialFromAccountId
      : provider.defaultAccount.id;
  String toId = accounts.firstWhere((a) => a.id != fromId).id;
  final amountCtrl = TextEditingController();
  final notesCtrl = TextEditingController();

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final l10n = ctx.l10n;
        return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l10n.transferBetweenAccountsTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.transferDialogDesc,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: fromId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.fromAccount,
                  isDense: true,
                ),
                items: accounts.map((a) {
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
                  if (v == null) return;
                  setState(() {
                    fromId = v;
                    if (toId == fromId) {
                      toId = accounts.firstWhere((a) => a.id != fromId).id;
                    }
                  });
                },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: toId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.toAccount,
                  isDense: true,
                ),
                items: accounts.where((a) => a.id != fromId).map((a) {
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
                  if (v != null) setState(() => toId = v);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amountCtrl,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+[\.,]?\d{0,2}')),
                ],
                decoration: InputDecoration(
                  labelText: '${l10n.amountWithSymbol(MoneyFormatter.currencySymbol)} *',
                  prefixIcon: Icon(MoneyFormatter.currencyIcon),
                  isDense: true,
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
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton.icon(
            icon: const Icon(Icons.swap_horiz_rounded, size: 18),
            label: Text(l10n.transferBtn),
            onPressed: () async {
              final amt = double.tryParse(amountCtrl.text.replaceAll(',', '.'));
              if (amt == null || amt <= 0 || fromId == toId) return;
              await provider.addAccountTransfer(
                fromAccountId: fromId,
                toAccountId: toId,
                amount: amt,
                notes: notesCtrl.text,
              );
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
          ),
        ],
      );
      },
    ),
  );
}

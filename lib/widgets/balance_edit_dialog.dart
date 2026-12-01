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
        '${l10n.editBalanceTitle}: ${acc.name}',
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
                  ? 'Inserisci la cifra reale che vedi oggi su questa carta/conto:'
                  : 'Saldo di partenza storico prima delle transazioni registrate:',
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
          child: const Text('Annulla'),
        ),
        FilledButton(
          onPressed: () async {
            final name = _nameCtrl.text.trim();
            final parsed = double.tryParse(_amountCtrl.text.replaceAll(',', '.'));
            var currentAcc = provider.accountById(_targetAccountId);
            if (name.isNotEmpty && name != currentAcc.name) {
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
          child: const Text('Salva'),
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
  final isNew = initial == null;
  final nameCtrl = TextEditingController(text: initial?.name ?? '');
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
      builder: (ctx, setState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          isNew ? 'Nuovo Conto / Carta' : 'Modifica Conto',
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
                decoration: const InputDecoration(
                  labelText: 'Nome conto *',
                  hintText: 'Es. BPER, PostePay, Revolut, Contanti',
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
                      ? MoneyFormatter.currencyLabel('Saldo attuale')
                      : MoneyFormatter.currencyLabel('Saldo reale oggi'),
                  prefixIcon: Icon(MoneyFormatter.currencyIcon),
                  isDense: true,
                ),
              ),
              if (provider.accounts.length > 1 || !isDefault) ...[
                const SizedBox(height: 6),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text(
                    'Conto predefinito',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Usato di default per notifiche bancarie e nuove spese',
                    style: TextStyle(fontSize: 11),
                  ),
                  value: isDefault,
                  onChanged: (v) => setState(() => isDefault = v),
                ),
              ],
              const SizedBox(height: 8),
              const Text('Icona', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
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
              const Text('Colore', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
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
                    title: const Text('Elimina conto'),
                    content: Text(
                      'Eliminare "${initial.name}"?\nI movimenti e le fisse collegate verranno spostati sul conto predefinito.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dCtx).pop(false),
                        child: const Text('Annulla'),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
                        onPressed: () => Navigator.of(dCtx).pop(true),
                        child: const Text('Elimina'),
                      ),
                    ],
                  ),
                );
                if (ok == true) {
                  await provider.deleteAccount(initial.id);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                }
              },
              child: const Text('Elimina'),
            ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Annulla'),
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
                await provider.saveAccount(
                  initial.copyWith(
                    name: name,
                    iconKey: iconKey,
                    colorValue: colorVal,
                    isDefault: isDefault,
                  ),
                );
                await provider.setAccountCurrentBalance(initial.id, parsedBal);
              }
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Salva'),
          ),
        ],
      ),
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
      builder: (ctx, setState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Giroconto tra Conti',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Sposta denaro tra due conti senza contarlo come spesa o entrata nelle statistiche.',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: fromId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Da conto',
                  isDense: true,
                ),
                items: accounts.map((a) {
                  return DropdownMenuItem(
                    value: a.id,
                    child: Row(
                      children: [
                        Icon(a.icon, size: 17, color: a.color),
                        const SizedBox(width: 8),
                        Expanded(child: Text(a.name, overflow: TextOverflow.ellipsis)),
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
                decoration: const InputDecoration(
                  labelText: 'A conto',
                  isDense: true,
                ),
                items: accounts.where((a) => a.id != fromId).map((a) {
                  return DropdownMenuItem(
                    value: a.id,
                    child: Row(
                      children: [
                        Icon(a.icon, size: 17, color: a.color),
                        const SizedBox(width: 8),
                        Expanded(child: Text(a.name, overflow: TextOverflow.ellipsis)),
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
                  labelText: '${MoneyFormatter.currencyLabel('Importo')} *',
                  prefixIcon: Icon(MoneyFormatter.currencyIcon),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Note (opzionale)',
                  isDense: true,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Annulla'),
          ),
          FilledButton.icon(
            icon: const Icon(Icons.swap_horiz_rounded, size: 18),
            label: const Text('Trasferisci'),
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
      ),
    ),
  );
}

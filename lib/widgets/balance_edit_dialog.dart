import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/bank_tracker_provider.dart';
import '../theme/app_theme.dart';

class BalanceEditDialog extends StatefulWidget {
  const BalanceEditDialog({super.key});

  @override
  State<BalanceEditDialog> createState() => _BalanceEditDialogState();
}

class _BalanceEditDialogState extends State<BalanceEditDialog> {
  late TextEditingController _amountCtrl;
  late TextEditingController _nameCtrl;
  bool _editCurrent = true;

  @override
  void initState() {
    super.initState();
    final provider = context.read<BankTrackerProvider>();
    _amountCtrl = TextEditingController(
      text: provider.currentMainBalance.toStringAsFixed(2),
    );
    _nameCtrl = TextEditingController(text: provider.accountName);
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

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text(
        'Saldo Conto Principale',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Nome conto',
                prefixIcon: Icon(Icons.account_balance_outlined),
                isDense: true,
              ),
            ),
            const SizedBox(height: 14),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: true,
                  label: Text('Saldo Reale Oggi'),
                  icon: Icon(Icons.today_rounded, size: 16),
                ),
                ButtonSegment(
                  value: false,
                  label: Text('Saldo Iniziale'),
                  icon: Icon(Icons.flag_outlined, size: 16),
                ),
              ],
              selected: {_editCurrent},
              onSelectionChanged: (sel) {
                setState(() {
                  _editCurrent = sel.first;
                  _amountCtrl.text = _editCurrent
                      ? provider.currentMainBalance.toStringAsFixed(2)
                      : provider.initialBalance.toStringAsFixed(2);
                });
              },
            ),
            const SizedBox(height: 14),
            Text(
              _editCurrent
                  ? 'Inserisci la cifra reale che vedi oggi sul tuo conto bancario:'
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
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.euro_rounded),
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
            if (name.isNotEmpty) {
              await provider.setAccountName(name);
            }
            final parsed = double.tryParse(_amountCtrl.text.replaceAll(',', '.'));
            if (parsed != null) {
              if (_editCurrent) {
                await provider.setCurrentMainBalance(parsed);
              } else {
                await provider.setInitialBalance(parsed);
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

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../l10n/l10n_ext.dart';
import '../providers/bank_tracker_provider.dart';
import '../theme/app_theme.dart';

/// Opens the dialog to configure, edit, or disable the global monthly spending budget.
Future<void> showMonthlyBudgetDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const _MonthlyBudgetDialog(),
  );
}

class _MonthlyBudgetDialog extends StatefulWidget {
  const _MonthlyBudgetDialog();

  @override
  State<_MonthlyBudgetDialog> createState() => _MonthlyBudgetDialogState();
}

class _MonthlyBudgetDialogState extends State<_MonthlyBudgetDialog> {
  late final TextEditingController _amountCtrl;
  late final bool _hadExistingBudget;
  late bool _includeFixed;
  late bool _alertsEnabled;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final provider = context.read<BankTrackerProvider>();
    final currentBudget = provider.monthlySpendingBudget;
    _hadExistingBudget = currentBudget != null;
    _amountCtrl = TextEditingController(
      text: currentBudget != null ? currentBudget.toStringAsFixed(2) : '',
    );
    _includeFixed = provider.monthlyBudgetIncludeFixed;
    _alertsEnabled = provider.monthlyBudgetAlertsEnabled;
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.track_changes_rounded, color: AppColors.emerald),
          const SizedBox(width: 8),
          Expanded(child: Text(l10n.monthlyBudgetTitle)),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _amountCtrl,
              autofocus: !_hadExistingBudget,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                  RegExp(r'^\d*[\.,]?\d{0,2}'),
                ),
              ],
              decoration: InputDecoration(
                labelText: l10n.monthlyBudgetAmountField(
                  MoneyFormatter.currencySymbol,
                ),
                hintText: l10n.budgetHintExample,
                prefixIcon: Icon(MoneyFormatter.currencyIcon),
                errorText: _errorText,
                isDense: true,
              ),
              onChanged: (_) {
                if (_errorText != null) {
                  setState(() => _errorText = null);
                }
              },
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(
                l10n.monthlyBudgetIncludeFixedTitle,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                _includeFixed
                    ? l10n.monthlyBudgetIncludeFixedOnSubtitle
                    : l10n.monthlyBudgetIncludeFixedOffSubtitle,
                style: const TextStyle(fontSize: 11.5),
              ),
              value: _includeFixed,
              onChanged: (v) => setState(() => _includeFixed = v),
            ),
            const Divider(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(
                l10n.monthlyBudgetAlertsSwitchTitle,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                l10n.monthlyBudgetAlertsSwitchSubtitle,
                style: const TextStyle(fontSize: 11.5),
              ),
              value: _alertsEnabled,
              onChanged: (v) => setState(() => _alertsEnabled = v),
            ),
          ],
        ),
      ),
      actions: [
        if (_hadExistingBudget)
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.expense),
            onPressed: () async {
              await context.read<BankTrackerProvider>().setMonthlySpendingBudget(
                    amount: null,
                    includeFixed: _includeFixed,
                    alertsEnabled: _alertsEnabled,
                  );
              if (context.mounted) Navigator.of(context).pop();
            },
            child: Text(l10n.monthlyBudgetRemoveBtn),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () async {
            final raw = _amountCtrl.text.trim().replaceAll(',', '.');
            if (raw.isEmpty) {
              await context.read<BankTrackerProvider>().setMonthlySpendingBudget(
                    amount: null,
                    includeFixed: _includeFixed,
                    alertsEnabled: _alertsEnabled,
                  );
              if (context.mounted) Navigator.of(context).pop();
              return;
            }
            final parsed = double.tryParse(raw);
            if (parsed == null || parsed <= 0) {
              setState(() => _errorText = l10n.enterValidAmount);
              return;
            }
            await context.read<BankTrackerProvider>().setMonthlySpendingBudget(
                  amount: parsed,
                  includeFixed: _includeFixed,
                  alertsEnabled: _alertsEnabled,
                );
            if (context.mounted) Navigator.of(context).pop();
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

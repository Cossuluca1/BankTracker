import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/l10n_ext.dart';
import '../models/pending_notification_item.dart';
import '../providers/bank_tracker_provider.dart';
import '../theme/app_theme.dart';

/// Shows the Inbox of captured bank/wallet notifications waiting for 1-tap confirmation.
Future<void> showPendingInboxSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _PendingInboxSheet(),
  );
}

class _PendingInboxSheet extends StatelessWidget {
  const _PendingInboxSheet();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<BankTrackerProvider>();
    final l10n = context.l10n;
    final items = provider.pendingNotifications;

    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.94,
      expand: false,
      builder: (context, scrollCtrl) {
        return Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 16, 10),
              child: Row(
                children: [
                  const Icon(Icons.notifications_active_rounded, color: AppColors.emerald),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.inboxTitle,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                        Text(
                          l10n.inboxSubtitle,
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle_outline_rounded,
                              size: 52,
                              color: AppColors.emerald.withValues(alpha: 0.7),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              l10n.inboxAllSynced,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.inboxEmpty,
                              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      controller: scrollCtrl,
                      padding: const EdgeInsets.all(16),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (ctx, idx) => _PendingNotificationCard(item: items[idx]),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _PendingNotificationCard extends StatefulWidget {
  final PendingNotificationItem item;
  const _PendingNotificationCard({required this.item});

  @override
  State<_PendingNotificationCard> createState() => _PendingNotificationCardState();
}

class _PendingNotificationCardState extends State<_PendingNotificationCard> {
  late TextEditingController _titleCtrl;
  late TextEditingController _amountCtrl;
  late String _categoryId;
  late String _accountId;
  late bool _isExpense;
  bool _learnRule = true;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.item.parsedMerchant);
    _amountCtrl = TextEditingController(text: widget.item.parsedAmount.toStringAsFixed(2));
    _categoryId = widget.item.suggestedCategoryId;
    _accountId = context
        .read<BankTrackerProvider>()
        .resolveSuggestedAccountIdForPending(widget.item);
    _isExpense = widget.item.isExpense;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<BankTrackerProvider>();
    final l10n = context.l10n;
    final categories = _isExpense ? provider.expenseCategories : provider.incomeCategories;
    final validCat = categories.any((c) => c.id == _categoryId)
        ? _categoryId
        : categories.first.id;
    final timeStr = DateFormat('dd/MM HH:mm').format(widget.item.receivedAt);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.emerald.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.item.appName,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.emerald,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  timeStr,
                  style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurfaceVariant),
                ),
                const Spacer(),
                ChoiceChip(
                  label: Text(
                    _isExpense ? l10n.expenseLabel : l10n.incomeLabel,
                    style: const TextStyle(fontSize: 11),
                  ),
                  selected: true,
                  visualDensity: VisualDensity.compact,
                  selectedColor: (_isExpense ? AppColors.expense : AppColors.income)
                      .withValues(alpha: 0.16),
                  onSelected: (_) {
                    setState(() {
                      _isExpense = !_isExpense;
                      _categoryId = _isExpense ? 'altro' : 'stipendio';
                    });
                  },
                ),
              ],
            ),
            if (widget.item.rawBody.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                widget.item.rawBody,
                style: TextStyle(
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _titleCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.merchantTitleField,
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d+[\.,]?\d{0,2}')),
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.amountWithSymbol(provider.currency.symbol),
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: validCat,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.category,
                isDense: true,
              ),
              items: categories.map((c) {
                return DropdownMenuItem(
                  value: c.id,
                  child: Row(
                    children: [
                      Icon(c.icon, size: 17, color: c.color),
                      const SizedBox(width: 8),
                      Expanded(child: Text(l10n.localizedCategoryName(c), overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (v) {
                if (v != null) setState(() => _categoryId = v);
              },
            ),
            if (provider.accounts.length > 1) ...[
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: provider.accounts.any((a) => a.id == _accountId)
                    ? _accountId
                    : provider.defaultAccount.id,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: l10n.accountCard,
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
                  if (v != null) setState(() => _accountId = v);
                },
              ),
            ],
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                l10n.rememberMerchantCheckbox,
                style: const TextStyle(fontSize: 12),
              ),
              value: _learnRule,
              onChanged: (v) => setState(() => _learnRule = v ?? true),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => provider.dismissPendingNotification(widget.item.id),
                  child: Text(l10n.ignore),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: Text(l10n.confirm),
                  onPressed: () {
                    final amt = double.tryParse(_amountCtrl.text.replaceAll(',', '.'));
                    if (amt == null || amt <= 0) return;
                    provider.confirmPendingNotification(
                      item: widget.item,
                      title: _titleCtrl.text.trim().isEmpty
                          ? widget.item.parsedMerchant
                          : _titleCtrl.text.trim(),
                      amount: amt,
                      categoryId: validCat,
                      isExpense: _isExpense,
                      accountId: _accountId,
                      learnRuleForAutoSave: _learnRule,
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

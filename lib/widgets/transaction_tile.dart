import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/l10n_ext.dart';
import '../models/transaction_item.dart';
import '../providers/bank_tracker_provider.dart';
import '../screens/add_transaction_screen.dart';
import '../theme/app_theme.dart';

class TransactionTile extends StatelessWidget {
  final TransactionItem transaction;

  const TransactionTile({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<BankTrackerProvider>();
    final l10n = context.l10n;
    final category = provider.categoryById(transaction.categoryId);
    final discreet = provider.discreetMode;
    final dateLabel = DateFormat('d MMM', provider.effectiveIntlLocale).format(transaction.date);

    final Color amountColor;
    final String signedFormatted;
    switch (transaction.type) {
      case TransactionType.income:
        amountColor = AppColors.income;
        signedFormatted = MoneyFormatter.format(
          transaction.amount,
          discreet: discreet,
          showPlus: true,
        );
      case TransactionType.expense:
        amountColor = AppColors.expense;
        signedFormatted = discreet
            ? MoneyFormatter.format(transaction.amount, discreet: true)
            : '-${MoneyFormatter.format(transaction.amount)}';
      case TransactionType.savingsDeposit:
        amountColor = AppColors.info;
        signedFormatted = discreet
            ? MoneyFormatter.format(transaction.amount, discreet: true)
            : '-${MoneyFormatter.format(transaction.amount)}';
      case TransactionType.savingsWithdrawal:
        amountColor = AppColors.info;
        signedFormatted = MoneyFormatter.format(
          transaction.amount,
          discreet: discreet,
          showPlus: true,
        );
      case TransactionType.accountTransfer:
        amountColor = AppColors.info;
        signedFormatted = MoneyFormatter.format(
          transaction.amount,
          discreet: discreet,
        );
    }

    return Dismissible(
      key: ValueKey(transaction.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.expense,
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      confirmDismiss: (_) => _confirmDelete(context),
      onDismissed: (_) {
        provider.deleteTransaction(transaction.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.deletedSnack(transaction.title)),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        onTap: () {
          if (transaction.isSavingsTransfer || transaction.isAccountTransfer) {
            _showTransferInfo(context);
          } else {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => AddTransactionScreen(initialTransaction: transaction),
              ),
            );
          }
        },
        leading: ExcludeSemantics(
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: (transaction.isAccountTransfer ? AppColors.info : category.color)
                  .withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              transaction.isAccountTransfer ? Icons.swap_horiz_rounded : category.icon,
              color: transaction.isAccountTransfer ? AppColors.info : category.color,
              size: 20,
            ),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                transaction.title,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (transaction.isFixed)
              _MiniBadge(label: l10n.fixedBadge, color: AppColors.fixedAccent),
            if (!transaction.isFixed &&
                transaction.isExpense &&
                transaction.remindDaysBefore != null &&
                !DateTime(transaction.date.year, transaction.date.month,
                        transaction.date.day)
                    .isBefore(DateTime(DateTime.now().year,
                        DateTime.now().month, DateTime.now().day)))
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: _MiniBadge(label: l10n.reminderBadge, color: AppColors.warning),
              ),
            if (transaction.source == TransactionSource.notification &&
                transaction.sourceApp != null)
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: _MiniBadge(
                  label: transaction.sourceApp!,
                  color: AppColors.emerald,
                ),
              ),
          ],
        ),
        subtitle: Text(
          transaction.isAccountTransfer
              ? '${l10n.transfer} • $dateLabel'
              : (provider.accounts.length > 1
                  ? '${category.name} • ${provider.accountById(transaction.accountId).name} • $dateLabel'
                  : '${category.name} • $dateLabel'),
          style: TextStyle(
            fontSize: 12,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(
          signedFormatted,
          style: MoneyFormatter.tabular(TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: amountColor,
          )),
        ),
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) {
    final l10n = context.l10n;
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteTransactionTitle),
        content: Text(l10n.deleteTransactionConfirm(transaction.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }

  void _showTransferInfo(BuildContext context) {
    final isAccTransfer = transaction.isAccountTransfer;
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(transaction.title),
        content: Text(
          isAccTransfer
              ? 'Giroconto tra conti del ${DateFormat('dd/MM/yyyy').format(transaction.date)}.\n'
                  'Se lo elimini, i saldi di entrambi i conti verranno aggiornati automaticamente.'
              : 'Trasferimento salvadanaio del ${DateFormat('dd/MM/yyyy').format(transaction.date)}.\n'
                  'Se lo elimini, il saldo del salvadanaio verrà ripristinato automaticamente.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.close),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () {
              Navigator.of(ctx).pop();
              context.read<BankTrackerProvider>().deleteTransaction(transaction.id);
            },
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _MiniBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 2.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

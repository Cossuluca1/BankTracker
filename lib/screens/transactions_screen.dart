import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/l10n_ext.dart';
import '../models/transaction_item.dart';
import '../providers/bank_tracker_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bar_actions.dart';
import '../widgets/month_selector.dart';
import '../widgets/pending_inbox_sheet.dart';
import '../widgets/transaction_tile.dart';
import 'add_transaction_screen.dart';

enum _TxFilter { all, expenses, variable, fixed, income, savings }

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  _TxFilter _filter = _TxFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<BankTrackerProvider>();
    final l10n = context.l10n;
    final discreet = provider.discreetMode;
    final pendingCount = provider.pendingNotifications.length;

    final filtered = provider.selectedMonthTransactions.where((t) {
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        final cat = provider.categoryById(t.categoryId);
        final catName = cat.name.toLowerCase();
        final localizedCatName = l10n.localizedCategoryName(cat).toLowerCase();
        if (!t.title.toLowerCase().contains(q) &&
            !catName.contains(q) &&
            !localizedCatName.contains(q)) {
          return false;
        }
      }
      return switch (_filter) {
        _TxFilter.all => true,
        _TxFilter.expenses => t.isExpense,
        _TxFilter.variable => t.isExpense && !t.isFixed,
        _TxFilter.fixed => t.isExpense && t.isFixed,
        _TxFilter.income => t.isIncome,
        _TxFilter.savings => t.isSavingsTransfer,
      };
    }).toList();

    final grouped = _groupByDate(filtered, l10n, provider.effectiveIntlLocale);
    final totalFiltered = filtered.fold<double>(
      0.0,
      (sum, t) => sum + t.mainAccountDelta,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navTransactions),
        actions: buildGlobalAppBarActions(
          context,
          extra: [
            if (kIsWeb || !Platform.isIOS || pendingCount > 0)
              IconButton(
                icon: Badge(
                  isLabelVisible: pendingCount > 0,
                  label: Text('$pendingCount'),
                  child: const Icon(Icons.inbox_outlined),
                ),
                tooltip: l10n.inboxTooltip,
                onPressed: () => showPendingInboxSheet(context),
              ),
            IconButton(
              icon: const Icon(Icons.upload_file_outlined),
              tooltip: l10n.importCsvTooltip,
              onPressed: () => _importCsv(context),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_transactions',
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.newLabel),
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: MonthSelector(),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchCtrl,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.searchMerchantHint,
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 19),
                        tooltip: l10n.close,
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(
              children: [
                _chip(_TxFilter.all, l10n.all),
                const SizedBox(width: 6),
                _chip(_TxFilter.expenses, l10n.filterExpenses),
                const SizedBox(width: 6),
                _chip(_TxFilter.variable, l10n.filterVariable),
                const SizedBox(width: 6),
                _chip(_TxFilter.fixed, l10n.filterFixed),
                const SizedBox(width: 6),
                _chip(_TxFilter.income, l10n.filterIncome),
                const SizedBox(width: 6),
                _chip(_TxFilter.savings, l10n.filterSavings),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    l10n.txCountLabel(filtered.length),
                    style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    l10n.netLabel(
                      MoneyFormatter.format(totalFiltered, discreet: discreet, showPlus: true),
                    ),
                    style: MoneyFormatter.tabular(TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: totalFiltered >= 0 ? AppColors.income : AppColors.expense,
                    )),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              (_query.isNotEmpty || _filter != _TxFilter.all)
                                  ? Icons.filter_alt_off_rounded
                                  : Icons.receipt_long_rounded,
                              size: 28,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.noTxThisMonth,
                            style: theme.textTheme.titleSmall,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 14),
                          if (_query.isNotEmpty || _filter != _TxFilter.all)
                            FilledButton.tonalIcon(
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() {
                                  _query = '';
                                  _filter = _TxFilter.all;
                                });
                              },
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: Text(l10n.all),
                            )
                          else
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
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
                    itemCount: grouped.length,
                    itemBuilder: (_, idx) {
                      final entry = grouped[idx];
                      final items = entry.$2;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
                            child: Text(
                              entry.$1,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          Card(
                            child: Column(
                              children: [
                                for (int i = 0; i < items.length; i++) ...[
                                  if (i > 0) const Divider(height: 1),
                                  TransactionTile(transaction: items[i]),
                                ],
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _chip(_TxFilter filter, String label) {
    return FilterChip(
      label: Text(label, style: const TextStyle(fontSize: 12.5)),
      selected: _filter == filter,
      onSelected: (_) {
        HapticFeedback.selectionClick();
        setState(() => _filter = filter);
      },
    );
  }

  List<(String, List<TransactionItem>)> _groupByDate(
    List<TransactionItem> list,
    AppLocalizations l10n,
    String localeTag,
  ) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final df = DateFormat('EEEE d MMMM', localeTag);

    final map = <String, List<TransactionItem>>{};
    for (final tx in list) {
      final d = DateTime(tx.date.year, tx.date.month, tx.date.day);
      final String key;
      if (d == today) {
        key = l10n.today;
      } else if (d == yesterday) {
        key = l10n.yesterday;
      } else {
        final raw = df.format(d);
        key = raw.isNotEmpty ? '${raw[0].toUpperCase()}${raw.substring(1)}' : raw;
      }
      map.putIfAbsent(key, () => []).add(tx);
    }
    return map.entries.map((e) => (e.key, e.value)).toList();
  }

  Future<void> _importCsv(BuildContext context) async {
    final provider = context.read<BankTrackerProvider>();
    final l10n = context.l10n;
    final preview = await provider.pickAndPreviewCsv();
    if (!context.mounted) return;
    if (preview == null) return;

    if (preview.newTransactions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            preview.duplicateCount > 0
                ? l10n.csvAllDuplicatesSnack(preview.duplicateCount)
                : l10n.csvNoValidRowsSnack,
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.confirmCsvTitle),
        content: Text(
          l10n.csvConfirmContent(
            preview.newTransactions.length,
            preview.duplicateCount,
            preview.skippedInvalidRows,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.importBtn),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      final count = await provider.commitCsvImport(preview.newTransactions);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.csvImportedSuccessSnack(count)),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/l10n_ext.dart';
import '../models/recurring_expense.dart';
import '../models/transaction_item.dart';
import '../providers/bank_tracker_provider.dart';
import '../services/reminder_planner.dart';
import '../theme/app_theme.dart';
import '../widgets/multiplier_stepper.dart';

class AddTransactionScreen extends StatefulWidget {
  final bool initialIsExpense;
  final TransactionItem? initialTransaction;
  final String? initialTitle;
  final String? initialNotes;
  final DateTime? initialDate;
  final bool autofocusAmount;

  const AddTransactionScreen({
    super.key,
    this.initialIsExpense = true,
    this.initialTransaction,
    this.initialTitle,
    this.initialNotes,
    this.initialDate,
    this.autofocusAmount = false,
  });

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

enum _EntryMode { expense, income, transfer }

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  late _EntryMode _mode;
  late TextEditingController _amountCtrl;
  late TextEditingController _titleCtrl;
  late TextEditingController _notesCtrl;
  late String _categoryId;
  late String _accountId;
  String? _targetAccountId;
  late DateTime _selectedDate;
  late bool _isFixed;

  // 2-mode fixed expense options
  bool _isInstallment = false;
  int _intervalMonths = 1;
  int _totalInstallments = 3;
  bool _reserveAllRemaining = true;
  bool _alreadyPaidThisMonth = false;

  // Optional advance reminder for one-off future non-fixed expenses
  bool _enableFutureReminder = true;
  int _futureRemindDays = 2;

  // Optional merchant rule learning (syncs past & future expenses with the same name)
  bool _rememberMerchantRule = false;
  bool _rememberRuleManuallyToggled = false;
  bool _categoryManuallyPicked = false;

  bool get _isEditing => widget.initialTransaction != null;
  bool get _isExpense => _mode == _EntryMode.expense;
  bool get _isTransfer => _mode == _EntryMode.transfer;

  bool get _canLearnMerchantRule {
    final tx = widget.initialTransaction;
    return !_isTransfer && !_isFixed && (tx == null || tx.recurringExpenseId == null);
  }

  void _maybeAutoEnableRememberRule() {
    if (_rememberRuleManuallyToggled || !_canLearnMerchantRule) return;
    final original = widget.initialTransaction;
    if (original != null) {
      final titleChanged = _titleCtrl.text.trim() != original.title.trim();
      final catChanged = _categoryId != original.categoryId;
      if ((titleChanged || catChanged) && !_rememberMerchantRule) {
        _rememberMerchantRule = true;
      }
    } else if (_categoryManuallyPicked && !_rememberMerchantRule) {
      _rememberMerchantRule = true;
    }
  }

  bool get _isFutureDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selected = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
    return selected.isAfter(today);
  }

  @override
  void initState() {
    super.initState();
    final provider = context.read<BankTrackerProvider>();
    final tx = widget.initialTransaction;
    if (tx != null) {
      _mode = tx.isExpense ? _EntryMode.expense : _EntryMode.income;
      _amountCtrl = TextEditingController(text: tx.amount.toStringAsFixed(2));
      _titleCtrl = TextEditingController(text: tx.title);
      _notesCtrl = TextEditingController(text: tx.notes ?? '');
      _categoryId = tx.categoryId;
      _accountId = tx.accountId;
      _selectedDate = tx.date;
      _isFixed = tx.isFixed;
      _enableFutureReminder = tx.remindDaysBefore != null;
      _futureRemindDays = tx.remindDaysBefore ?? 2;
      final linkedRec = provider.recurringById(tx.recurringExpenseId);
      if (linkedRec != null) {
        _isInstallment = linkedRec.isInstallment;
        _intervalMonths = linkedRec.intervalMonths;
        _totalInstallments = linkedRec.totalInstallments ?? 3;
        _reserveAllRemaining = linkedRec.reserveAllRemaining;
      }
    } else {
      _mode = widget.initialIsExpense ? _EntryMode.expense : _EntryMode.income;
      _amountCtrl = TextEditingController();
      _titleCtrl = TextEditingController(text: widget.initialTitle ?? '');
      _notesCtrl = TextEditingController(text: widget.initialNotes ?? '');
      final suggestedCat = (widget.initialTitle != null && widget.initialTitle!.trim().isNotEmpty)
          ? provider.suggestedCategoryForMerchant(
              widget.initialTitle!,
              isExpense: _isExpense,
            )
          : null;
      _categoryId = suggestedCat ?? (_isExpense ? 'spesa' : 'stipendio');
      _accountId = provider.selectedHomeAccountId ?? provider.defaultAccount.id;
      _selectedDate = widget.initialDate ?? DateTime.now();
      _isFixed = false;
      _enableFutureReminder = true;
    }
    final others = provider.accounts.where((a) => a.id != _accountId).toList();
    _targetAccountId = others.isNotEmpty ? others.first.id : null;
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _titleCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<BankTrackerProvider>();
    final l10n = context.l10n;
    final accounts = provider.accounts;
    final canTransfer = !_isEditing && accounts.length >= 2;
    if (_isTransfer && !canTransfer) {
      _mode = _EntryMode.expense;
    }

    final validAccountId = accounts.any((a) => a.id == _accountId)
        ? _accountId
        : provider.defaultAccount.id;
    final targetCandidates = accounts.where((a) => a.id != validAccountId).toList();
    final String? validTargetAccountId = targetCandidates.isEmpty
        ? null
        : (targetCandidates.any((a) => a.id == _targetAccountId)
            ? _targetAccountId
            : targetCandidates.first.id);

    final categories = _isExpense ? provider.expenseCategories : provider.incomeCategories;
    final validCat = categories.any((c) => c.id == _categoryId)
        ? _categoryId
        : (categories.isNotEmpty ? categories.first.id : 'altro');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isTransfer
              ? l10n.transferBetweenAccountsTitle
              : (_isEditing
                  ? (_isExpense ? l10n.editExpenseTitle : l10n.editIncomeTitle)
                  : (_isExpense ? l10n.newExpense : l10n.newIncomeTitle)),
        ),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.expense),
              tooltip: l10n.delete,
              onPressed: _delete,
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<_EntryMode>(
                    segments: [
                      ButtonSegment(
                        value: _EntryMode.expense,
                        label: Text(l10n.expenseLabel),
                        icon: const Icon(Icons.arrow_upward_rounded, color: AppColors.expense),
                      ),
                      ButtonSegment(
                        value: _EntryMode.income,
                        label: Text(l10n.incomeLabel),
                        icon: const Icon(Icons.arrow_downward_rounded, color: AppColors.income),
                      ),
                      if (canTransfer)
                        ButtonSegment(
                          value: _EntryMode.transfer,
                          label: Text(l10n.transfer),
                          icon: const Icon(Icons.swap_horiz_rounded, color: AppColors.info),
                        ),
                    ],
                    selected: {_mode},
                    onSelectionChanged: (sel) {
                      setState(() {
                        _mode = sel.first;
                        if (!_isTransfer) {
                          _categoryId = _isExpense ? 'spesa' : 'stipendio';
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _amountCtrl,
                    autofocus: widget.autofocusAmount || !_isEditing,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d+[\.,]?\d{0,2}')),
                    ],
                    style: MoneyFormatter.tabular(
                      theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: _isTransfer
                            ? AppColors.info
                            : (_isExpense ? AppColors.expense : AppColors.income),
                      ),
                    ),
                    decoration: InputDecoration(
                      labelText: (_isExpense && _isFixed && _isInstallment)
                          ? '${l10n.singleInstallmentAmountWithSymbol(MoneyFormatter.currencySymbol)} *'
                          : '${l10n.amountWithSymbol(MoneyFormatter.currencySymbol)} *',
                      hintText: '0.00',
                      prefixIcon: Icon(MoneyFormatter.currencyIcon),
                    ),
                    onChanged: (_) => setState(() {}),
                    validator: (v) {
                      final parsed = double.tryParse((v ?? '').replaceAll(',', '.'));
                      if (parsed == null || parsed <= 0) {
                        return l10n.enterValidAmount;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  if (_isTransfer) ...[
                    DropdownButtonFormField<String>(
                      initialValue: validAccountId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.fromAccount,
                        prefixIcon: const Icon(Icons.outbox_rounded),
                      ),
                      items: accounts
                          .map((a) => DropdownMenuItem(
                                value: a.id,
                                child: Text(
                                  '${l10n.localizedAccountName(a)} (${MoneyFormatter.format(provider.balanceForAccount(a.id), discreet: provider.discreetMode)})',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setState(() {
                            _accountId = v;
                            if (_targetAccountId == v) {
                              final other = accounts.firstWhere((a) => a.id != v);
                              _targetAccountId = other.id;
                            }
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: validTargetAccountId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.toAccount,
                        prefixIcon: const Icon(Icons.move_to_inbox_rounded),
                      ),
                      items: targetCandidates
                          .map((a) => DropdownMenuItem(
                                value: a.id,
                                child: Text(
                                  '${l10n.localizedAccountName(a)} (${MoneyFormatter.format(provider.balanceForAccount(a.id), discreet: provider.discreetMode)})',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setState(() => _targetAccountId = v);
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.transferExplanation,
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ] else ...[
                    TextFormField(
                      controller: _titleCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: l10n.merchantTitleLabel,
                        hintText: _isExpense
                            ? l10n.expenseTitleHint
                            : l10n.incomeTitleHint,
                        prefixIcon: const Icon(Icons.storefront_outlined),
                      ),
                      onChanged: (value) => setState(() {
                        if (!_isEditing && !_categoryManuallyPicked) {
                          final suggested = provider.suggestedCategoryForMerchant(
                            value,
                            isExpense: _isExpense,
                          );
                          if (suggested != null &&
                              categories.any((c) => c.id == suggested)) {
                            _categoryId = suggested;
                          }
                        }
                        _maybeAutoEnableRememberRule();
                      }),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? l10n.enterTitleError
                          : null,
                    ),
                    if (accounts.length > 1) ...[
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: validAccountId,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: l10n.accountCard,
                          prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
                        ),
                        items: accounts
                            .map((a) => DropdownMenuItem(
                                  value: a.id,
                                  child: Row(
                                    children: [
                                      Icon(a.icon, size: 17, color: a.color),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          l10n.localizedAccountName(a),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            setState(() => _accountId = v);
                          }
                        },
                      ),
                    ],
                    const SizedBox(height: 14),
                    Text(
                      l10n.category,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: categories.map((cat) {
                        final selected = cat.id == validCat;
                        return ChoiceChip(
                          avatar: Icon(
                            cat.icon,
                            size: 16,
                            color: selected ? Colors.white : cat.color,
                          ),
                          label: Text(l10n.localizedCategoryName(cat)),
                          selected: selected,
                          selectedColor: cat.color,
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : null,
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                            fontSize: 12.5,
                          ),
                          onSelected: (_) => setState(() {
                            _categoryManuallyPicked = true;
                            _categoryId = cat.id;
                            _maybeAutoEnableRememberRule();
                          }),
                        );
                      }).toList(),
                    ),
                    if (_canLearnMerchantRule) ...[
                      const SizedBox(height: 8),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(
                          l10n.rememberMerchantCheckbox,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          l10n.rememberMerchantEditSubtitle,
                          style: const TextStyle(fontSize: 11.5),
                        ),
                        value: _rememberMerchantRule,
                        onChanged: (v) {
                          setState(() {
                            _rememberRuleManuallyToggled = true;
                            _rememberMerchantRule = v ?? false;
                          });
                        },
                      ),
                    ],
                  ],
                  const SizedBox(height: 16),
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2015),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setState(() => _selectedDate = picked);
                      }
                    },
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: l10n.dateLabel,
                        prefixIcon: const Icon(Icons.calendar_today_rounded),
                      ),
                      child: Text(DateFormat('EEEE d MMMM yyyy', provider.effectiveIntlLocale).format(_selectedDate)),
                    ),
                  ),
                  if (_isExpense) ...[
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.fixedExpenseSwitch, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(
                        _isEditing
                            ? l10n.fixedSwitchEditSubtitle
                            : l10n.fixedSwitchNewSubtitle,
                        style: const TextStyle(fontSize: 12),
                      ),
                      value: _isFixed,
                      onChanged: (v) => setState(() => _isFixed = v),
                    ),
                    if (!_isFixed && _isFutureDate) ...[
                      Builder(
                        builder: (context) {
                          final effectiveTime =
                              ReminderPlanner.computeOneOffScheduleTime(
                            dueDate: _selectedDate,
                            remindDaysBefore: _futureRemindDays,
                            now: DateTime.now(),
                            reminderHour: provider.reminderHour,
                            reminderMinute: provider.reminderMinute,
                          );
                          final subtitleText = !_enableFutureReminder
                              ? l10n.futureReminderDisabledSubtitle
                              : effectiveTime != null
                                  ? l10n.futureReminderScheduledSubtitle(
                                      DateFormat('dd/MM/yyyy').format(effectiveTime),
                                      '${effectiveTime.hour.toString().padLeft(2, '0')}:${effectiveTime.minute.toString().padLeft(2, '0')}',
                                    )
                                  : l10n.futureReminderHomeOnlySubtitle;

                          return Container(
                            padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.warning.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  dense: true,
                                  secondary: const Icon(
                                    Icons.notifications_active_outlined,
                                    color: AppColors.warning,
                                  ),
                                  title: Text(
                                    l10n.futureReminderTitle,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  subtitle: Text(
                                    subtitleText,
                                    style: const TextStyle(fontSize: 11.5),
                                  ),
                                  value: _enableFutureReminder,
                                  onChanged: (v) =>
                                      setState(() => _enableFutureReminder = v),
                                ),
                                if (_enableFutureReminder) ...[
                                  const SizedBox(height: 6),
                                  DropdownButtonFormField<int>(
                                    initialValue: const [0, 1, 2, 3, 5, 7]
                                            .contains(_futureRemindDays)
                                        ? _futureRemindDays
                                        : 2,
                                    isExpanded: true,
                                    decoration: InputDecoration(
                                      labelText: l10n.reminderLeadTimeShort,
                                      isDense: true,
                                    ),
                                    items: const [0, 1, 2, 3, 5, 7]
                                        .map((d) => DropdownMenuItem(
                                              value: d,
                                              child: Text(l10n.advanceDaysLabel(d)),
                                            ))
                                        .toList(),
                                    onChanged: (v) {
                                      if (v != null) {
                                        setState(() => _futureRemindDays = v);
                                      }
                                    },
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (_isFixed) ...[
                      Builder(
                        builder: (context) {
                          final enteredAmount =
                              double.tryParse(_amountCtrl.text.replaceAll(',', '.')) ?? 0.0;
                          final totalPlan = enteredAmount * _totalInstallments;
                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.fixedAccent.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.fixedAccent.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SegmentedButton<bool>(
                                  segments: [
                                    ButtonSegment(
                                      value: false,
                                      label: Text(l10n.recurringModeLabel, style: const TextStyle(fontSize: 12)),
                                      icon: const Icon(Icons.all_inclusive_rounded, size: 16),
                                    ),
                                    ButtonSegment(
                                      value: true,
                                      label: Text(l10n.installmentsModeLabel, style: const TextStyle(fontSize: 12)),
                                      icon: const Icon(Icons.layers_rounded, size: 16),
                                    ),
                                  ],
                                  selected: {_isInstallment},
                                  onSelectionChanged: (sel) =>
                                      setState(() => _isInstallment = sel.first),
                                ),
                                if (_isInstallment) ...[
                                  const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            l10n.totalInstallmentsShort,
                                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                                          ),
                                        ),
                                        Builder(
                                          builder: (context) {
                                            final linkedRec = _isEditing
                                                ? provider.recurringById(
                                                    widget.initialTransaction?.recurringExpenseId,
                                                  )
                                                : null;
                                            final paidInst = linkedRec != null
                                                ? linkedRec.paidCount(
                                                    provider.linkedInstallmentCounts[linkedRec.id] ?? 0,
                                                  )
                                                : 0;
                                            final minRate = paidInst > 1 ? paidInst : 1;
                                            final safeValue = _totalInstallments < minRate
                                                ? minRate
                                                : _totalInstallments;
                                            return MultiplierStepper(
                                              value: safeValue,
                                              min: minRate,
                                              max: 60,
                                              suffix: l10n.installmentWordPlural,
                                              singularSuffix: l10n.installmentWordSingular,
                                              onChanged: (v) =>
                                                  setState(() => _totalInstallments = v),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      enteredAmount > 0
                                          ? l10n.installmentTotalClosedSummary(
                                              MoneyFormatter.format(totalPlan),
                                              _totalInstallments,
                                              _totalInstallments == 1
                                                  ? l10n.installmentWordSingular
                                                  : l10n.installmentWordPlural,
                                              MoneyFormatter.format(enteredAmount),
                                            )
                                          : (_totalInstallments == 1
                                              ? l10n.installmentDurationSummarySingle
                                              : l10n.installmentDurationSummaryPlural(_totalInstallments)),
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  SwitchListTile(
                                    contentPadding: EdgeInsets.zero,
                                    dense: true,
                                    title: Text(
                                      l10n.reserveAllRemainingTitle,
                                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                                    ),
                                    subtitle: Text(
                                      _reserveAllRemaining
                                          ? l10n.reserveAllShortSubtitleOn
                                          : l10n.reserveAllShortSubtitleOff,
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                    value: _reserveAllRemaining,
                                    onChanged: (v) =>
                                        setState(() => _reserveAllRemaining = v),
                                  ),
                                ] else ...[
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: RecurringExpense.supportedIntervals.map((months) {
                                      return ChoiceChip(
                                        label: Text(
                                          l10n.frequencyLabelFor(months),
                                          style: const TextStyle(fontSize: 11.5),
                                        ),
                                        selected: _intervalMonths == months,
                                        visualDensity: VisualDensity.compact,
                                        onSelected: (_) =>
                                            setState(() => _intervalMonths = months),
                                      );
                                    }).toList(),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _intervalMonths > 1
                                        ? l10n.repeatsPeriodicSummary(
                                            l10n.frequencyUnitFor(_intervalMonths),
                                            DateFormat('d MMM yyyy', provider.effectiveIntlLocale).format(_selectedDate),
                                          )
                                        : l10n.repeatsMonthlyDaySummary(_selectedDate.day),
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                                if (!_isEditing) ...[
                                  const Divider(height: 16),
                                  SwitchListTile(
                                    contentPadding: EdgeInsets.zero,
                                    dense: true,
                                    title: Text(
                                      _isInstallment
                                          ? l10n.firstInstallmentAlreadyPaid
                                          : l10n.alreadyPaidThisMonth,
                                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                                    ),
                                    subtitle: Text(
                                      _alreadyPaidThisMonth
                                          ? l10n.alreadyPaidSubtitleYes
                                          : l10n.alreadyPaidSubtitleNo,
                                      style: const TextStyle(fontSize: 11.5),
                                    ),
                                    value: _alreadyPaidThisMonth,
                                    onChanged: (v) =>
                                        setState(() => _alreadyPaidThisMonth = v),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _notesCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.notesOptional,
                      prefixIcon: const Icon(Icons.notes_rounded),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    icon: Icon(_isTransfer ? Icons.swap_horiz_rounded : Icons.check_rounded),
                    label: Text(
                      _isTransfer
                          ? l10n.confirmTransferBtn
                          : (_isEditing
                              ? l10n.saveChanges
                              : (_isExpense ? l10n.saveExpenseBtn : l10n.saveIncomeBtn)),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    onPressed: () => _save(
                      validCat,
                      validAccountId,
                      validTargetAccountId,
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

  Future<void> _save(
    String categoryId,
    String accountId,
    String? targetAccountId,
  ) async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<BankTrackerProvider>();
    final amount = double.parse(_amountCtrl.text.replaceAll(',', '.'));
    final notes = _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim();

    if (_isTransfer) {
      if (targetAccountId == null || targetAccountId == accountId) return;
      await provider.addAccountTransfer(
        fromAccountId: accountId,
        toAccountId: targetAccountId,
        amount: amount,
        date: _selectedDate,
        notes: notes,
      );
      if (mounted) Navigator.of(context).pop();
      return;
    }

    final title = _titleCtrl.text.trim();

    final int? oneOffRemindDays =
        (_isExpense && !_isFixed && _isFutureDate && _enableFutureReminder)
            ? _futureRemindDays
            : null;

    if (_isEditing) {
      final original = widget.initialTransaction!;
      await provider.updateTransaction(
        original.copyWith(
          title: title,
          amount: amount,
          type: _isExpense ? TransactionType.expense : TransactionType.income,
          categoryId: categoryId,
          date: _selectedDate,
          accountId: accountId,
          isFixed: _isExpense ? _isFixed : false,
          notes: notes,
          remindDaysBefore: oneOffRemindDays,
          clearReminder: oneOffRemindDays == null,
        ),
      );
      if (_isExpense && _isFixed) {
        final linkedRec = provider.recurringById(original.recurringExpenseId);
        if (linkedRec != null) {
          final isPeriodic = !_isInstallment && _intervalMonths > 1;
          await provider.saveRecurringExpense(
            linkedRec.copyWith(
              accountId: accountId,
              intervalMonths: isPeriodic ? _intervalMonths : 1,
              anchorYear: isPeriodic ? _selectedDate.year : null,
              anchorMonth: isPeriodic ? _selectedDate.month : null,
              clearAnchor: !isPeriodic,
              totalInstallments: _isInstallment ? _totalInstallments : null,
              clearInstallments: !_isInstallment,
              reserveAllRemaining: _reserveAllRemaining,
            ),
          );
        }
      }
      if (_canLearnMerchantRule && _rememberMerchantRule) {
        await provider.learnMerchantRule(
          rawMerchant: original.title,
          displayName: title,
          categoryId: categoryId,
          isExpense: _isExpense,
        );
      }
    } else if (_isExpense && _isFixed) {
      await provider.createFixedExpenseFromTransaction(
        title: title,
        amount: amount,
        categoryId: categoryId,
        date: _selectedDate,
        accountId: accountId,
        intervalMonths: _isInstallment ? 1 : _intervalMonths,
        totalInstallments: _isInstallment ? _totalInstallments : null,
        reserveAllRemaining: _reserveAllRemaining,
        alreadyPaidThisMonth: _alreadyPaidThisMonth,
        notes: notes,
      );
    } else {
      await provider.addTransaction(
        title: title,
        amount: amount,
        type: _isExpense ? TransactionType.expense : TransactionType.income,
        categoryId: categoryId,
        date: _selectedDate,
        accountId: accountId,
        isFixed: false,
        notes: notes,
        remindDaysBefore: oneOffRemindDays,
      );
      if (_canLearnMerchantRule && _rememberMerchantRule) {
        await provider.learnMerchantRule(
          rawMerchant: title,
          displayName: title,
          categoryId: categoryId,
          isExpense: _isExpense,
        );
      }
    }

    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final tx = widget.initialTransaction;
    if (tx == null) return;
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteTransactionTitle),
        content: Text(l10n.deleteTransactionConfirm(tx.title)),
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
    if (ok == true && mounted) {
      await context.read<BankTrackerProvider>().deleteTransaction(tx.id);
      if (mounted) Navigator.of(context).pop();
    }
  }
}

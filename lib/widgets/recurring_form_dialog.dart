import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/l10n_ext.dart';
import '../models/recurring_expense.dart';
import '../providers/bank_tracker_provider.dart';
import '../theme/app_theme.dart';
import 'multiplier_stepper.dart';

class RecurringFormDialog extends StatefulWidget {
  final RecurringExpense? initial;

  const RecurringFormDialog({super.key, this.initial});

  @override
  State<RecurringFormDialog> createState() => _RecurringFormDialogState();
}

class _RecurringFormDialogState extends State<RecurringFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late TextEditingController _amountCtrl;
  late TextEditingController _patternCtrl;
  late TextEditingController _notesCtrl;

  late String _categoryId;
  late String _accountId;
  late int _dayOfMonth;
  late int _intervalMonths;
  late DateTime _nextDueDate;
  late bool _isInstallment;
  late int _totalInstallments;
  late int _initialPaidInstallments;
  late bool _reserveAllRemaining;
  late bool _autoInsert;
  late bool _enableNotification;
  late int _notifyDaysBefore;

  static const List<int> _notifyAdvanceOptions = [0, 1, 2, 3, 5, 7, 15, 30];

  @override
  void initState() {
    super.initState();
    final item = widget.initial;
    final provider = context.read<BankTrackerProvider>();
    final cats = provider.expenseCategories;
    final now = DateTime.now();
    _titleCtrl = TextEditingController(text: item?.title ?? '');
    _amountCtrl = TextEditingController(
      text: item != null ? item.amount.toStringAsFixed(2) : '',
    );
    _patternCtrl = TextEditingController(text: item?.merchantPattern ?? '');
    _notesCtrl = TextEditingController(text: item?.notes ?? '');
    _categoryId = item?.categoryId ?? (cats.isNotEmpty ? cats.first.id : 'casa');
    _accountId = item?.accountId ?? provider.defaultAccount.id;
    _dayOfMonth = item?.dayOfMonth ?? now.day;
    _intervalMonths = item?.intervalMonths ?? 1;
    if (item != null && item.isPeriodic) {
      _nextDueDate = item.nextDueDateInOrAfterMonth(now.year, now.month);
    } else {
      _nextDueDate = DateTime(now.year, now.month, _dayOfMonth.clamp(1, 28));
    }
    _isInstallment = item?.isInstallment ?? false;
    _totalInstallments = item?.totalInstallments ?? 3;
    _initialPaidInstallments = item?.initialPaidInstallments ?? 0;
    _reserveAllRemaining = item?.reserveAllRemaining ?? true;
    _autoInsert = item?.autoInsert ?? false;
    _enableNotification = item?.enableNotification ?? true;
    _notifyDaysBefore = item?.notifyDaysBefore ?? 2;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    _patternCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  double get _parsedAmount =>
      double.tryParse(_amountCtrl.text.replaceAll(',', '.')) ?? 0.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<BankTrackerProvider>();
    final l10n = context.l10n;
    final cats = provider.expenseCategories;
    final validCat = cats.any((c) => c.id == _categoryId)
        ? _categoryId
        : (cats.isNotEmpty ? cats.first.id : 'altro');
    final isEditing = widget.initial != null;

    final linkedCount = isEditing
        ? (provider.linkedInstallmentCounts[widget.initial!.id] ?? 0)
        : 0;
    final minTotalInstallments = linkedCount > 1 ? linkedCount : 1;
    final effectiveTotal = _totalInstallments < minTotalInstallments
        ? minTotalInstallments
        : _totalInstallments;
    final maxInitialPaid =
        (effectiveTotal - linkedCount).clamp(0, 60);
    final clampedInitialPaid =
        _initialPaidInstallments.clamp(0, maxInitialPaid);
    final remainingCount =
        (effectiveTotal - linkedCount - clampedInitialPaid).clamp(0, 60);
    final totalPlan = _parsedAmount * effectiveTotal;
    final remainingNow = _parsedAmount * remainingCount;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 720),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Form(
            key: _formKey,
            child: ListView(
              shrinkWrap: true,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.fixedAccent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.repeat_rounded, color: AppColors.fixedAccent),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isEditing ? l10n.editFixedTitle : l10n.newFixedTitle,
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // 2-Mode Switch: Infinite Recurring (Monthly/Periodic) vs Finite Installments ("A Rate")
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(
                      value: false,
                      label: Text(l10n.recurringModeLabel),
                      icon: const Icon(Icons.all_inclusive_rounded, size: 17),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text(l10n.installmentsModeLabel),
                      icon: const Icon(Icons.layers_rounded, size: 17),
                    ),
                  ],
                  selected: {_isInstallment},
                  onSelectionChanged: (sel) =>
                      setState(() => _isInstallment = sel.first),
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _titleCtrl,
                  decoration: InputDecoration(
                    labelText: _isInstallment
                        ? l10n.installmentExpenseNameLabel
                        : l10n.fixedExpenseNameLabel,
                    hintText: _isInstallment
                        ? l10n.installmentExpenseNameHint
                        : (_intervalMonths > 1
                            ? l10n.periodicExpenseNameHint
                            : l10n.monthlyExpenseNameHint),
                    prefixIcon: const Icon(Icons.edit_note_rounded),
                    isDense: true,
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? l10n.enterName : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d+[\.,]?\d{0,2}')),
                  ],
                  decoration: InputDecoration(
                    labelText: l10n.amountWithSymbol(provider.currency.symbol),
                    hintText: '0.00',
                    prefixIcon: const Icon(Icons.payments_outlined),
                    isDense: true,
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
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: validCat,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.category,
                    prefixIcon: const Icon(Icons.category_outlined),
                    isDense: true,
                  ),
                  items: cats.map((c) {
                    return DropdownMenuItem(
                      value: c.id,
                      child: Row(
                        children: [
                          Icon(c.icon, size: 18, color: c.color),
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
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: provider.accounts.any((a) => a.id == _accountId)
                        ? _accountId
                        : provider.defaultAccount.id,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.chargeAccount,
                      prefixIcon: const Icon(Icons.account_balance_outlined),
                      isDense: true,
                    ),
                    items: provider.accounts.map((a) {
                      return DropdownMenuItem(
                        value: a.id,
                        child: Row(
                          children: [
                            Icon(a.icon, size: 18, color: a.color),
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

                if (_isInstallment) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.fixedAccent.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.fixedAccent.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.layers_rounded, size: 18, color: AppColors.fixedAccent),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                l10n.totalInstallmentsLabel,
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                              ),
                            ),
                            MultiplierStepper(
                              value: effectiveTotal,
                              min: minTotalInstallments,
                              max: 60,
                              suffix: l10n.installmentWordPlural,
                              singularSuffix: l10n.installmentWordSingular,
                              onChanged: (val) => setState(() {
                                _totalInstallments = val;
                                final newMaxInitial =
                                    (val - linkedCount).clamp(0, 60);
                                if (_initialPaidInstallments > newMaxInitial) {
                                  _initialPaidInstallments = newMaxInitial;
                                }
                              }),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          children: [1, 3, 6, 10, 12, 24]
                              .where((val) => val >= minTotalInstallments)
                              .map((val) {
                            return ChoiceChip(
                              label: Text(
                                '$val ${val == 1 ? l10n.installmentWordSingular : l10n.installmentWordPlural}',
                              ),
                              selected: effectiveTotal == val,
                              visualDensity: VisualDensity.compact,
                              onSelected: (_) => setState(() {
                                _totalInstallments = val;
                                final newMaxInitial =
                                    (val - linkedCount).clamp(0, 60);
                                if (_initialPaidInstallments > newMaxInitial) {
                                  _initialPaidInstallments = newMaxInitial;
                                }
                              }),
                            );
                          }).toList(),
                        ),
                        if (_parsedAmount > 0) ...[
                          const SizedBox(height: 8),
                          Text(
                            '${l10n.planTotalSummary(MoneyFormatter.format(totalPlan), effectiveTotal, MoneyFormatter.format(_parsedAmount))}'
                            '${(clampedInitialPaid + linkedCount) > 0 ? " • ${l10n.budgetRemaining(MoneyFormatter.format(remainingNow))}" : ""}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.fixedAccent,
                            ),
                          ),
                        ],
                        const Divider(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.alreadyPaidBeforeToday,
                                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                                  ),
                                  if (linkedCount > 0)
                                    Text(
                                      l10n.alreadyLoggedInAppCount(linkedCount),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            MultiplierStepper(
                              value: clampedInitialPaid,
                              min: 0,
                              max: maxInitialPaid,
                              suffix: '',
                              onChanged: (val) =>
                                  setState(() => _initialPaidInstallments = val),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(
                            l10n.reserveAllRemainingTitle,
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            _reserveAllRemaining
                                ? l10n.reserveAllSubtitleOn
                                : l10n.reserveAllSubtitleOff,
                            style: const TextStyle(fontSize: 11),
                          ),
                          value: _reserveAllRemaining,
                          onChanged: (v) => setState(() => _reserveAllRemaining = v),
                        ),
                      ],
                    ),
                  ),
                ],

                if (!_isInstallment) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.event_repeat_rounded, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              l10n.frequencyLabel,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: RecurringExpense.supportedIntervals.map((months) {
                            return ChoiceChip(
                              label: Text(l10n.frequencyLabelFor(months)),
                              selected: _intervalMonths == months,
                              visualDensity: VisualDensity.compact,
                              onSelected: (_) {
                                setState(() {
                                  final prev = _intervalMonths;
                                  _intervalMonths = months;
                                  if (months > 1 && prev == 1 && !isEditing && _notifyDaysBefore == 2) {
                                    _notifyDaysBefore = 7;
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                        if (_intervalMonths > 1) ...[
                          const SizedBox(height: 8),
                          Text(
                            l10n.periodicNoSinkingInfo,
                            style: TextStyle(
                              fontSize: 11,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 12),

                // Day of month picker (Monthly / Installments) OR Next due date picker (Periodic)
                if (!_isInstallment && _intervalMonths > 1)
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () async {
                      final now = DateTime.now();
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _nextDueDate,
                        firstDate: DateTime(now.year - 1, 1, 1),
                        lastDate: DateTime(now.year + 5, 12, 31),
                      );
                      if (picked != null) {
                        setState(() {
                          _nextDueDate = picked;
                          _dayOfMonth = picked.day;
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.fixedAccent.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.fixedAccent.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_month_rounded,
                            size: 20,
                            color: AppColors.fixedAccent,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.nextDueDateLabel,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  DateFormat('d MMMM yyyy', provider.effectiveIntlLocale)
                                      .format(_nextDueDate),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                    color: AppColors.fixedAccent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.edit_calendar_rounded, size: 18),
                        ],
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded, size: 16),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                l10n.monthlyChargeDay,
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                              ),
                            ),
                            Text(
                              l10n.dayNumber(_dayOfMonth),
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: _dayOfMonth.toDouble(),
                          min: 1,
                          max: 31,
                          divisions: 30,
                          label: '$_dayOfMonth',
                          onChanged: (v) => setState(() => _dayOfMonth = v.round()),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _patternCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.bankKeywordDedup,
                    hintText: l10n.bankKeywordDedupHint,
                    prefixIcon: const Icon(Icons.sync_rounded),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 6),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.autoInsertTitle, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  subtitle: Text(l10n.autoInsertSubtitle, style: const TextStyle(fontSize: 11)),
                  value: _autoInsert,
                  onChanged: (v) => setState(() => _autoInsert = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.reminderNotifTitle, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  value: _enableNotification,
                  onChanged: (v) => setState(() => _enableNotification = v),
                ),
                if (_enableNotification)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: DropdownButtonFormField<int>(
                      initialValue: _notifyAdvanceOptions.contains(_notifyDaysBefore)
                          ? _notifyDaysBefore
                          : 2,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.reminderAdvanceLabel,
                        isDense: true,
                      ),
                      items: _notifyAdvanceOptions
                          .map((d) => DropdownMenuItem(
                                value: d,
                                child: Text(l10n.advanceDaysLabel(d)),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _notifyDaysBefore = v);
                      },
                    ),
                  ),
                TextFormField(
                  controller: _notesCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.notesOptional,
                    prefixIcon: const Icon(Icons.notes_rounded),
                    isDense: true,
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.cancel),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () {
                        if (!_formKey.currentState!.validate()) return;
                        final isPeriodic = !_isInstallment && _intervalMonths > 1;
                        final rec = RecurringExpense(
                          id: widget.initial?.id ?? '',
                          title: _titleCtrl.text.trim(),
                          merchantPattern: _patternCtrl.text.trim().isEmpty
                              ? null
                              : _patternCtrl.text.trim(),
                          amount: _parsedAmount,
                          categoryId: validCat,
                          accountId: provider.accounts.any((a) => a.id == _accountId)
                              ? _accountId
                              : provider.defaultAccount.id,
                          dayOfMonth: isPeriodic ? _nextDueDate.day : _dayOfMonth,
                          intervalMonths: isPeriodic ? _intervalMonths : 1,
                          anchorYear: isPeriodic ? _nextDueDate.year : null,
                          anchorMonth: isPeriodic ? _nextDueDate.month : null,
                          totalInstallments:
                              _isInstallment ? effectiveTotal : null,
                          initialPaidInstallments:
                              _isInstallment ? clampedInitialPaid : 0,
                          reserveAllRemaining: _reserveAllRemaining,
                          autoInsert: _autoInsert,
                          enableNotification: _enableNotification,
                          notifyDaysBefore: _notifyDaysBefore,
                          isActive: widget.initial?.isActive ?? true,
                          notes: _notesCtrl.text.trim().isEmpty
                              ? null
                              : _notesCtrl.text.trim(),
                          createdAt: widget.initial?.createdAt,
                        );
                        Navigator.of(context).pop(rec);
                      },
                      child: Text(isEditing ? l10n.saveChanges : l10n.save),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

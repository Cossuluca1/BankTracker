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

  const AddTransactionScreen({
    super.key,
    this.initialIsExpense = true,
    this.initialTransaction,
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

  bool get _isEditing => widget.initialTransaction != null;
  bool get _isExpense => _mode == _EntryMode.expense;
  bool get _isTransfer => _mode == _EntryMode.transfer;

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
      _titleCtrl = TextEditingController();
      _notesCtrl = TextEditingController();
      _categoryId = _isExpense ? 'spesa' : 'stipendio';
      _accountId = provider.selectedHomeAccountId ?? provider.defaultAccount.id;
      _selectedDate = DateTime.now();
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
                    autofocus: !_isEditing,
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
                          ? '${MoneyFormatter.currencyLabel('Importo singola rata')} *'
                          : '${l10n.amountWithSymbol(MoneyFormatter.currencySymbol)} *',
                      hintText: '0.00',
                      prefixIcon: Icon(MoneyFormatter.currencyIcon),
                    ),
                    onChanged: (_) => setState(() {}),
                    validator: (v) {
                      final parsed = double.tryParse((v ?? '').replaceAll(',', '.'));
                      if (parsed == null || parsed <= 0) {
                        return 'Inserisci un importo maggiore di 0';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  if (_isTransfer) ...[
                    DropdownButtonFormField<String>(
                      initialValue: validAccountId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Da conto',
                        prefixIcon: Icon(Icons.outbox_rounded),
                      ),
                      items: accounts
                          .map((a) => DropdownMenuItem(
                                value: a.id,
                                child: Text(
                                  '${a.name} (${MoneyFormatter.format(provider.balanceForAccount(a.id), discreet: provider.discreetMode)})',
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
                      decoration: const InputDecoration(
                        labelText: 'A conto',
                        prefixIcon: Icon(Icons.move_to_inbox_rounded),
                      ),
                      items: targetCandidates
                          .map((a) => DropdownMenuItem(
                                value: a.id,
                                child: Text(
                                  '${a.name} (${MoneyFormatter.format(provider.balanceForAccount(a.id), discreet: provider.discreetMode)})',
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
                      'Il giroconto sposta fondi tra i tuoi conti senza alterare spese, entrate o budget.',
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
                        labelText: 'Titolo / Esercente *',
                        hintText: _isExpense
                            ? 'Es. Conad, Affitto, PayPal 3 rate'
                            : 'Es. Stipendio, Rimborso',
                        prefixIcon: const Icon(Icons.storefront_outlined),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Inserisci un titolo'
                          : null,
                    ),
                    if (accounts.length > 1) ...[
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: validAccountId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Conto / Carta',
                          prefixIcon: Icon(Icons.account_balance_wallet_outlined),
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
                                          a.name,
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
                      'Categoria',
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
                          label: Text(cat.name),
                          selected: selected,
                          selectedColor: cat.color,
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : null,
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                            fontSize: 12.5,
                          ),
                          onSelected: (_) => setState(() => _categoryId = cat.id),
                        );
                      }).toList(),
                    ),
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
                      decoration: const InputDecoration(
                        labelText: 'Data',
                        prefixIcon: Icon(Icons.calendar_today_rounded),
                      ),
                      child: Text(DateFormat('EEEE d MMMM yyyy', provider.effectiveIntlLocale).format(_selectedDate)),
                    ),
                  ),
                  if (_isExpense) ...[
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Spesa fissa / A rate', style: TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(
                        _isEditing
                            ? 'Contrassegna come spesa fissa'
                            : 'Ricorrente ogni mese oppure divisa in N rate',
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
                              ? 'Nessun avviso prima della data scelta'
                              : effectiveTime != null
                                  ? 'Notifica il ${DateFormat('dd/MM/yyyy').format(effectiveTime)} alle ${effectiveTime.hour.toString().padLeft(2, '0')}:${effectiveTime.minute.toString().padLeft(2, '0')} + avviso in Home'
                                  : 'Avviso visibile nella schermata Home';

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
                                  title: const Text(
                                    'Notifica promemoria spesa futura',
                                    style: TextStyle(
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
                                    decoration: const InputDecoration(
                                      labelText: 'Anticipo notifica',
                                      isDense: true,
                                    ),
                                    items: const [
                                      DropdownMenuItem(
                                        value: 0,
                                        child: Text('Il giorno stesso'),
                                      ),
                                      DropdownMenuItem(
                                        value: 1,
                                        child: Text('1 giorno prima'),
                                      ),
                                      DropdownMenuItem(
                                        value: 2,
                                        child: Text('2 giorni prima'),
                                      ),
                                      DropdownMenuItem(
                                        value: 3,
                                        child: Text('3 giorni prima'),
                                      ),
                                      DropdownMenuItem(
                                        value: 5,
                                        child: Text('5 giorni prima'),
                                      ),
                                      DropdownMenuItem(
                                        value: 7,
                                        child: Text('7 giorni prima'),
                                      ),
                                    ],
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
                                  segments: const [
                                    ButtonSegment(
                                      value: false,
                                      label: Text('Ricorrente', style: TextStyle(fontSize: 12)),
                                      icon: Icon(Icons.all_inclusive_rounded, size: 16),
                                    ),
                                    ButtonSegment(
                                      value: true,
                                      label: Text('A Rate (N mesi)', style: TextStyle(fontSize: 12)),
                                      icon: Icon(Icons.layers_rounded, size: 16),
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
                                        const Expanded(
                                          child: Text(
                                            'Numero totale di rate',
                                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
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
                                              suffix: 'rate',
                                              singularSuffix: 'rata',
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
                                          ? 'Totale: ${MoneyFormatter.format(totalPlan)} ($_totalInstallments ${_totalInstallments == 1 ? "rata" : "rate"} da ${MoneyFormatter.format(enteredAmount)}). Al pagamento dell\'ultima rata si chiude da sola.'
                                          : 'Dura esattamente $_totalInstallments ${_totalInstallments == 1 ? "mese" : "mesi"} e si chiude da sola al termine.',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  SwitchListTile(
                                    contentPadding: EdgeInsets.zero,
                                    dense: true,
                                    title: const Text(
                                      'Blocca tutte le rate residue dal Saldo Spendibile',
                                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                                    ),
                                    subtitle: Text(
                                      _reserveAllRemaining
                                          ? 'Impegna subito tutte le rate residue sul saldo disponibile'
                                          : 'Scala solo la rata del mese corrente',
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
                                          RecurringExpense.labelForInterval(months),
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
                                        ? 'Si ripeterà ${l10n.frequencyUnitFor(_intervalMonths)} (${DateFormat('d MMM yyyy', provider.effectiveIntlLocale).format(_selectedDate)})'
                                        : 'Si ripeterà ogni mese il giorno ${_selectedDate.day} finché non la disattivi.',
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
                                          ? '1ª rata già pagata questo mese'
                                          : 'Già pagata questo mese',
                                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                                    ),
                                    subtitle: Text(
                                      _alreadyPaidThisMonth
                                          ? 'Registra subito il pagamento sul conto'
                                          : 'La mette in attesa nella tab Fisse per questo mese',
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
    }

    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final tx = widget.initialTransaction;
    if (tx == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Elimina movimento'),
        content: Text('Vuoi eliminare "${tx.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Annulla')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Elimina'),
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

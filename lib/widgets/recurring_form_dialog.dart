import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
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
  late bool _isInstallment;
  late int _totalInstallments;
  late int _initialPaidInstallments;
  late bool _reserveAllRemaining;
  late bool _autoInsert;
  late bool _enableNotification;
  late int _notifyDaysBefore;

  @override
  void initState() {
    super.initState();
    final item = widget.initial;
    final provider = context.read<BankTrackerProvider>();
    final cats = provider.expenseCategories;
    _titleCtrl = TextEditingController(text: item?.title ?? '');
    _amountCtrl = TextEditingController(
      text: item != null ? item.amount.toStringAsFixed(2) : '',
    );
    _patternCtrl = TextEditingController(text: item?.merchantPattern ?? '');
    _notesCtrl = TextEditingController(text: item?.notes ?? '');
    _categoryId = item?.categoryId ?? (cats.isNotEmpty ? cats.first.id : 'casa');
    _accountId = item?.accountId ?? provider.defaultAccount.id;
    _dayOfMonth = item?.dayOfMonth ?? 1;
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
                        isEditing ? 'Modifica Spesa Fissa' : 'Nuova Spesa Fissa',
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

                // 2-Mode Switch: Infinite Monthly vs Finite Installments ("A Rate")
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: false,
                      label: Text('Ricorrente mensile'),
                      icon: Icon(Icons.all_inclusive_rounded, size: 17),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text('A Rate (N mesi)'),
                      icon: Icon(Icons.layers_rounded, size: 17),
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
                        ? 'Nome spesa a rate *'
                        : 'Nome spesa fissa *',
                    hintText: _isInstallment
                        ? 'Es. PayPal 3 rate, Finanziamento Auto'
                        : 'Es. Affitto, Palestra, Netflix',
                    prefixIcon: const Icon(Icons.edit_note_rounded),
                    isDense: true,
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Inserisci un nome' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d+[\.,]?\d{0,2}')),
                  ],
                  decoration: InputDecoration(
                    labelText: _isInstallment
                        ? 'Importo singola rata mensile (€) *'
                        : 'Importo mensile (€) *',
                    hintText: '0.00',
                    prefixIcon: const Icon(Icons.euro_rounded),
                    isDense: true,
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: (v) {
                    final parsed = double.tryParse((v ?? '').replaceAll(',', '.'));
                    if (parsed == null || parsed <= 0) {
                      return 'Inserisci un importo valido > 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: validCat,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Categoria',
                    prefixIcon: Icon(Icons.category_outlined),
                    isDense: true,
                  ),
                  items: cats.map((c) {
                    return DropdownMenuItem(
                      value: c.id,
                      child: Row(
                        children: [
                          Icon(c.icon, size: 18, color: c.color),
                          const SizedBox(width: 8),
                          Expanded(child: Text(c.name, overflow: TextOverflow.ellipsis)),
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
                    decoration: const InputDecoration(
                      labelText: 'Conto di addebito',
                      prefixIcon: Icon(Icons.account_balance_outlined),
                      isDense: true,
                    ),
                    items: provider.accounts.map((a) {
                      return DropdownMenuItem(
                        value: a.id,
                        child: Row(
                          children: [
                            Icon(a.icon, size: 18, color: a.color),
                            const SizedBox(width: 8),
                            Expanded(child: Text(a.name, overflow: TextOverflow.ellipsis)),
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
                            const Expanded(
                              child: Text(
                                'Numero totale di rate (mesi)',
                                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                              ),
                            ),
                            MultiplierStepper(
                              value: effectiveTotal,
                              min: minTotalInstallments,
                              max: 60,
                              suffix: 'rate',
                              singularSuffix: 'rata',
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
                              label: Text('$val ${val == 1 ? "rata" : "rate"}'),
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
                            'Totale piano: ${MoneyFormatter.format(totalPlan)} ($effectiveTotal × ${MoneyFormatter.format(_parsedAmount)})'
                            '${(clampedInitialPaid + linkedCount) > 0 ? " • Residuo: ${MoneyFormatter.format(remainingNow)}" : ""}',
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
                                  const Text(
                                    'Rate già pagate prima di oggi',
                                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                                  ),
                                  if (linkedCount > 0)
                                    Text(
                                      'Già registrate nell\'app: $linkedCount',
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
                          title: const Text(
                            'Blocca tutte le rate residue dal Saldo Spendibile',
                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            _reserveAllRemaining
                                ? 'Sottrae subito l\'intero residuo dal saldo disponibile (ideale per 3–6 rate)'
                                : 'Scala solo la rata del mese corrente (ideale per finanziamenti lunghi)',
                            style: const TextStyle(fontSize: 11),
                          ),
                          value: _reserveAllRemaining,
                          onChanged: (v) => setState(() => _reserveAllRemaining = v),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 12),

                // Day of month picker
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
                          const Expanded(
                            child: Text(
                              'Giorno di addebito mensile',
                              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                            ),
                          ),
                          Text(
                            'Giorno $_dayOfMonth',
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
                  decoration: const InputDecoration(
                    labelText: 'Parola chiave banca per deduplicazione (opzionale)',
                    hintText: 'Es. netflix, klarna, paypal, affitto',
                    prefixIcon: Icon(Icons.sync_rounded),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 6),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Auto-inserimento a scadenza', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  subtitle: const Text('Se la notifica bancaria arriva prima, evita il duplicato', style: TextStyle(fontSize: 11)),
                  value: _autoInsert,
                  onChanged: (v) => setState(() => _autoInsert = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Notifica promemoria', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  value: _enableNotification,
                  onChanged: (v) => setState(() => _enableNotification = v),
                ),
                if (_enableNotification)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: DropdownButtonFormField<int>(
                      initialValue: _notifyDaysBefore,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Anticipo promemoria',
                        isDense: true,
                      ),
                      items: const [
                        DropdownMenuItem(value: 0, child: Text('Il giorno stesso')),
                        DropdownMenuItem(value: 1, child: Text('1 giorno prima')),
                        DropdownMenuItem(value: 2, child: Text('2 giorni prima')),
                        DropdownMenuItem(value: 3, child: Text('3 giorni prima')),
                        DropdownMenuItem(value: 5, child: Text('5 giorni prima')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _notifyDaysBefore = v);
                      },
                    ),
                  ),
                TextFormField(
                  controller: _notesCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Note (opzionale)',
                    prefixIcon: Icon(Icons.notes_rounded),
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
                      child: const Text('Annulla'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () {
                        if (!_formKey.currentState!.validate()) return;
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
                          dayOfMonth: _dayOfMonth,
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
                      child: Text(isEditing ? 'Salva modifiche' : 'Salva'),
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

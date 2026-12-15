import 'dart:async';
import 'dart:convert';
import 'dart:ui' show PlatformDispatcher;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/account_item.dart';
import '../models/analytics_models.dart';
import '../models/app_locale_config.dart';
import '../models/bank_source_app.dart';
import '../models/category_item.dart';
import '../models/merchant_rule.dart';
import '../models/recurring_expense.dart';
import '../models/savings_pot.dart';
import '../models/transaction_item.dart';
import '../services/bank_notification_parser.dart';
import '../services/database_helper.dart';
import '../services/finance_engine.dart';
import '../services/import_export_service.dart';
import '../services/native_bridge_service.dart';
import '../services/notification_service.dart';
import '../services/reminder_planner.dart';
import '../theme/app_theme.dart';

class BankTrackerProvider extends ChangeNotifier {
  final DatabaseHelper _db;
  final NotificationService _notifications;
  final NativeBridgeService _native;
  final _uuid = const Uuid();

  StreamSubscription<RawBankNotification>? _liveNotifSub;

  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
  bool _isLoading = true;

  // Settings
  String _accountName = 'Conto Principale';
  double _initialBalance = 0.0;
  ThemeMode _themeMode = ThemeMode.system;
  String _languagePreference = AppLocaleConfig.systemCode;
  AppCurrency _currency = AppCurrency.eur;
  bool _discreetMode = false;
  bool _bankSyncEnabled = true;
  bool _promptWhenAmountMissing = true;
  bool _hasAndroidBankSync = false;
  bool _androidListenerGranted = false;
  bool _androidListenerConnected = false;
  Set<String> _monitoredPackages = BankSourceApp.defaultMonitoredPackages;
  int _reminderHour = 9;
  int _reminderMinute = 0;

  // Global Monthly Spending Budget
  double? _monthlySpendingBudget;
  bool _monthlyBudgetIncludeFixed = true;
  bool _monthlyBudgetAlertsEnabled = true;
  String? _monthlyBudgetAlerted80Month;
  String? _monthlyBudgetAlerted100Month;
  MonthlyBudgetAlertEvent? _pendingInAppBudgetAlert;
  final StreamController<MonthlyBudgetAlertEvent> _budgetAlertController =
      StreamController<MonthlyBudgetAlertEvent>.broadcast();

  // Data
  List<AccountItem> _accounts = [];
  String? _selectedHomeAccountId;
  List<CategoryItem> _categories = List.of(CategoryItem.defaultCategories);
  List<SavingsPot> _savingsPots = [];
  List<RecurringExpense> _recurringExpenses = [];
  List<TransactionItem> _allTransactions = [];
  List<MerchantRule> _merchantRules = [];

  // Analytics period (6 or 12 months)
  int _analyticsMonths = 6;

  BankTrackerProvider({
    DatabaseHelper? db,
    NotificationService? notifications,
    NativeBridgeService? native,
    bool autoInit = true,
  })  : _db = db ?? DatabaseHelper.instance,
        _notifications = notifications ?? NotificationService.instance,
        _native = native ?? NativeBridgeService.instance {
    if (autoInit) {
      init();
    }
  }

  // --- GETTERS ---

  DateTime get selectedMonth => _selectedMonth;
  int get selectedYear => _selectedMonth.year;
  int get selectedMonthNumber => _selectedMonth.month;
  bool get isLoading => _isLoading;

  String get accountName => defaultAccount.name;
  double get initialBalance => defaultAccount.initialBalance;
  double get totalInitialBalance => _accounts.isEmpty
      ? _initialBalance
      : _accounts.fold(0.0, (sum, a) => sum + a.initialBalance);
  List<AccountItem> get accounts => _accounts;
  String? get selectedHomeAccountId => _selectedHomeAccountId;
  AccountItem get defaultAccount {
    for (final a in _accounts) {
      if (a.isDefault) return a;
    }
    if (_accounts.isNotEmpty) return _accounts.first;
    return AccountItem(
      id: AccountItem.defaultAccountId,
      name: _accountName,
      initialBalance: _initialBalance,
      isDefault: true,
    );
  }

  AccountItem? get selectedHomeAccount => _selectedHomeAccountId == null
      ? null
      : accountById(_selectedHomeAccountId!);

  AccountItem accountById(String id) {
    for (final a in _accounts) {
      if (a.id == id) return a;
    }
    return defaultAccount;
  }
  ThemeMode get themeMode => _themeMode;
  String get languagePreference => _languagePreference;
  AppCurrency get currency => _currency;
  Locale get effectiveLocale => AppLocaleConfig.resolveEffectiveLocale(
        _languagePreference,
        PlatformDispatcher.instance.locale,
      );
  String get effectiveLanguageCode => effectiveLocale.languageCode;
  String get effectiveIntlLocale =>
      AppLocaleConfig.intlLocaleFor(effectiveLanguageCode);
  Locale? get materialAppLocale =>
      _languagePreference == AppLocaleConfig.systemCode
          ? effectiveLocale
          : Locale(_languagePreference);
  bool get discreetMode => _discreetMode;
  bool get bankSyncEnabled => _bankSyncEnabled;
  bool get promptWhenAmountMissing => _promptWhenAmountMissing;
  bool get androidListenerGranted => _androidListenerGranted;
  bool get androidListenerConnected => _androidListenerConnected;
  bool get supportsAndroidBankSync => _hasAndroidBankSync;
  bool get supportsApplePayShortcuts => _native.supportsApplePayShortcuts;
  Set<String> get monitoredPackages => Set.unmodifiable(_monitoredPackages);
  int get reminderHour => _reminderHour;
  int get reminderMinute => _reminderMinute;
  TimeOfDay get reminderTime =>
      TimeOfDay(hour: _reminderHour, minute: _reminderMinute);
  int get analyticsMonths => _analyticsMonths;

  double? get monthlySpendingBudget => _monthlySpendingBudget;
  bool get hasMonthlySpendingBudget =>
      _monthlySpendingBudget != null && _monthlySpendingBudget! > 0;
  bool get monthlyBudgetIncludeFixed => _monthlyBudgetIncludeFixed;
  bool get monthlyBudgetAlertsEnabled => _monthlyBudgetAlertsEnabled;
  Stream<MonthlyBudgetAlertEvent> get budgetAlertEvents =>
      _budgetAlertController.stream;

  MonthlyBudgetAlertEvent? consumePendingInAppBudgetAlert() {
    final event = _pendingInAppBudgetAlert;
    _pendingInAppBudgetAlert = null;
    return event;
  }

  MonthlyBudgetStatus? get currentMonthBudgetStatus =>
      FinanceEngine.computeMonthlyBudgetStatus(
        monthlyBudget: _monthlySpendingBudget,
        includeFixed: _monthlyBudgetIncludeFixed,
        allTransactions: _allTransactions,
        now: DateTime.now(),
      );

  List<CategoryItem> get categories => _categories;
  List<CategoryItem> get expenseCategories =>
      _categories.where((c) => !c.isIncome && c.id != 'risparmi').toList();
  List<CategoryItem> get incomeCategories =>
      _categories.where((c) => c.isIncome || c.id == 'altro').toList();
  List<SavingsPot> get savingsPots => _savingsPots;
  List<RecurringExpense> get recurringExpenses => _recurringExpenses;
  List<TransactionItem> get allTransactions => _allTransactions;
  List<MerchantRule> get merchantRules => _merchantRules;

  CategoryItem categoryById(String id) {
    for (final c in _categories) {
      if (c.id == id) return c;
    }
    return CategoryItem.fallback;
  }

  RecurringExpense? recurringById(String? id) {
    if (id == null) return null;
    for (final r in _recurringExpenses) {
      if (r.id == id) return r;
    }
    return null;
  }

  // --- COMPUTED FINANCIAL METRICS ---

  /// Real continuous balance of a single account up to end of today.
  double balanceForAccount(String accountId) =>
      FinanceEngine.computeAccountBalance(
        account: accountById(accountId),
        allTransactions: _allTransactions,
        upToExclusive: FinanceEngine.endOfTodayExclusive(DateTime.now()),
      );

  /// Real continuous liquid balance across all accounts up to end of today
  /// (actual money on cards/cash, without subtracting unpaid fixed, future installments, or future expenses).
  double get currentMainBalance => _accounts.isEmpty
      ? FinanceEngine.computeMainBalance(
          initialBalance: _initialBalance,
          allTransactions: _allTransactions,
          upToExclusive: FinanceEngine.endOfTodayExclusive(DateTime.now()),
        )
      : FinanceEngine.computeAllAccountsBalance(
          accounts: _accounts,
          allTransactions: _allTransactions,
          upToExclusive: FinanceEngine.endOfTodayExclusive(DateTime.now()),
        );

  /// Actual balance for the currently selected Home scope (all accounts or a single account).
  double get activeHomeBalance => _selectedHomeAccountId == null
      ? currentMainBalance
      : balanceForAccount(_selectedHomeAccountId!);

  /// Future-dated expenses within the next 40 days (excluded from Conto Principale,
  /// deducted from Spendable Balance).
  double get futureExpensesReserve =>
      FinanceEngine.computeFutureExpensesWithinDays(
        allTransactions: _allTransactions,
        now: DateTime.now(),
      );

  double futureExpensesReserveForAccount(String? accountId) =>
      FinanceEngine.computeFutureExpensesWithinDays(
        allTransactions: _allTransactions,
        now: DateTime.now(),
        accountId: accountId,
      );

  double get activeHomeFutureExpensesReserve =>
      futureExpensesReserveForAccount(_selectedHomeAccountId);

  /// Paid recurring expense IDs in the CURRENT real calendar month (for live spendable balance).
  Set<String> get paidRecurringIdsCurrentMonth {
    final now = DateTime.now();
    return FinanceEngine.paidRecurringIdsForMonth(_allTransactions, now.year, now.month);
  }

  /// Paid recurring expense IDs in the SELECTED calendar month (for viewing any month).
  Set<String> get paidRecurringIdsSelectedMonth =>
      FinanceEngine.paidRecurringIdsForMonth(
        _allTransactions,
        selectedYear,
        selectedMonthNumber,
      );

  /// Count of linked transactions per recurringExpenseId across all time (for installment progress).
  Map<String, int> get linkedInstallmentCounts =>
      FinanceEngine.countLinkedTransactionsByRecurringId(_allTransactions);

  /// Upcoming unpaid fixed expenses + future one-off expenses with reminders due within their advance window.
  List<DueSoonAlert> dueSoonAlerts({DateTime? now}) {
    final ref = now ?? DateTime.now();
    final nextMonth = DateTime(ref.year, ref.month + 1, 1);
    return ReminderPlanner.findDueSoon(
      expenses: _recurringExpenses,
      futureTransactions: _allTransactions,
      paidRecurringIdsInCurrentMonth:
          FinanceEngine.paidRecurringIdsForMonth(_allTransactions, ref.year, ref.month),
      paidRecurringIdsInNextMonth: FinanceEngine.paidRecurringIdsForMonth(
        _allTransactions,
        nextMonth.year,
        nextMonth.month,
      ),
      linkedInstallmentCounts: linkedInstallmentCounts,
      now: ref,
      languageCode: effectiveLanguageCode,
    );
  }

  /// True if a specific occurrence [dueDate] of [rec] has already been paid
  /// (including early payment within the 40-day reserve window for periodic expenses).
  bool isRecurringPaidForOccurrence(RecurringExpense rec, DateTime dueDate) {
    return FinanceEngine.isRecurringOccurrencePaid(
      recurring: rec,
      dueDate: dueDate,
      allTransactions: _allTransactions,
    );
  }

  /// Live reserve breakdown (current month pending + future installment reserves +
  /// upcoming non-monthly periodic bills within 40 days).
  RecurringReserveBreakdown get liveRecurringReserve =>
      FinanceEngine.computeRecurringReserve(
        recurringExpenses: _recurringExpenses,
        paidRecurringIds: paidRecurringIdsCurrentMonth,
        linkedCountsByRecurringId: linkedInstallmentCounts,
        now: DateTime.now(),
        allTransactions: _allTransactions,
      );

  RecurringReserveBreakdown recurringReserveForAccount(String? accountId) =>
      FinanceEngine.computeRecurringReserve(
        recurringExpenses: _recurringExpenses,
        paidRecurringIds: paidRecurringIdsCurrentMonth,
        linkedCountsByRecurringId: linkedInstallmentCounts,
        accountId: accountId,
        now: DateTime.now(),
        allTransactions: _allTransactions,
      );

  RecurringReserveBreakdown get activeHomeRecurringReserve =>
      recurringReserveForAccount(_selectedHomeAccountId);

  /// Selected month reserve breakdown.
  RecurringReserveBreakdown get selectedMonthRecurringReserve =>
      FinanceEngine.computeRecurringReserve(
        recurringExpenses: _recurringExpenses,
        paidRecurringIds: paidRecurringIdsSelectedMonth,
        linkedCountsByRecurringId: linkedInstallmentCounts,
        now: DateTime.now(),
        allTransactions: _allTransactions,
        targetYear: selectedYear,
        targetMonth: selectedMonthNumber,
      );

  /// Real disposable spendable money right now (across all accounts).
  double get spendableBalance => FinanceEngine.computeSpendableBalance(
        currentMainBalance: currentMainBalance,
        recurringReserve: liveRecurringReserve,
        futurePlannedExpenses: futureExpensesReserve,
      );

  double spendableBalanceForAccount(String? accountId) =>
      FinanceEngine.computeSpendableBalance(
        currentMainBalance: accountId == null
            ? currentMainBalance
            : balanceForAccount(accountId),
        recurringReserve: recurringReserveForAccount(accountId),
        futurePlannedExpenses: futureExpensesReserveForAccount(accountId),
      );

  double get activeHomeSpendableBalance =>
      spendableBalanceForAccount(_selectedHomeAccountId);

  double get totalSavings => FinanceEngine.computeTotalSavings(_savingsPots);

  double get totalNetWorth => currentMainBalance + totalSavings;

  List<TransactionItem> get selectedMonthTransactions =>
      FinanceEngine.filterByMonth(
        _allTransactions,
        selectedYear,
        selectedMonthNumber,
      );

  MonthFinancialSummary get selectedMonthSummary {
    final now = DateTime.now();
    final isPastMonth = selectedYear < now.year ||
        (selectedYear == now.year && selectedMonthNumber < now.month);
    return FinanceEngine.computeMonthSummary(
      monthTransactions: selectedMonthTransactions,
      recurringExpenses: _recurringExpenses,
      paidRecurringIdsInMonth: paidRecurringIdsSelectedMonth,
      includePendingFixed: !isPastMonth,
      linkedCountsByRecurringId: linkedInstallmentCounts,
      year: selectedYear,
      month: selectedMonthNumber,
      allTransactions: _allTransactions,
    );
  }

  List<MonthlyCashFlow> get cashFlowHistory => FinanceEngine.computeMonthlyCashFlows(
        allTransactions: _allTransactions,
        initialBalance: totalInitialBalance,
        currentTotalSavings: totalSavings,
        monthsCount: _analyticsMonths,
        anchorDate: DateTime.now(),
        localeTag: effectiveIntlLocale,
      );

  List<CategoryBudgetStatus> get currentMonthCategoryBudgets {
    final now = DateTime.now();
    return FinanceEngine.computeCategoryBudgets(
      allTransactions: _allTransactions,
      categories: _categories,
      year: now.year,
      month: now.month,
    );
  }

  List<CategoryBudgetStatus> get currentMonthBudgetAlerts =>
      currentMonthCategoryBudgets.where((b) => b.needsAlert).toList();

  List<CategoryBudgetStatus> get selectedMonthCategoryBudgets =>
      FinanceEngine.computeCategoryBudgets(
        allTransactions: _allTransactions,
        categories: _categories,
        year: selectedYear,
        month: selectedMonthNumber,
      );

  List<CategoryStat> get selectedMonthCategoryStats =>
      FinanceEngine.computeCategoryStats(
        allTransactions: _allTransactions,
        categories: _categories,
        year: selectedYear,
        month: selectedMonthNumber,
        now: DateTime.now(),
      );

  List<MerchantStat> get selectedMonthTopMerchants =>
      FinanceEngine.computeTopMerchants(
        transactions: selectedMonthTransactions,
        limit: 8,
      );

  MonthComparison get selectedMonthComparison =>
      FinanceEngine.computeMonthComparison(
        allTransactions: _allTransactions,
        year: selectedYear,
        month: selectedMonthNumber,
        now: DateTime.now(),
      );

  // --- LIFECYCLE & INITIALIZATION ---

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _notifications.init();
      await reloadAll();
      await checkAndApplyAutoRecurring();
      await syncNativeNotificationListener();
      if (_hasAndroidBankSync &&
          _androidListenerGranted &&
          !_androidListenerConnected) {
        await _native.requestNotificationListenerRebind();
        _androidListenerConnected =
            await _native.isNotificationListenerConnected();
      }
      await drainBackgroundBankNotifications();
      await _evaluateMonthlyBudgetThresholds();

      _liveNotifSub?.cancel();
      _liveNotifSub = _native.liveNotifications.listen((raw) async {
        final drained = await drainBackgroundBankNotifications();
        if (drained == 0) {
          await ingestRawBankNotification(raw);
        }
      });
    } catch (e) {
      debugPrint('BankTrackerProvider init error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> onAppResumed() async {
    await refreshAndroidPermissionState();
    await drainBackgroundBankNotifications();
    await checkAndApplyAutoRecurring();
    await _evaluateMonthlyBudgetThresholds();
  }

  @override
  void dispose() {
    _liveNotifSub?.cancel();
    _budgetAlertController.close();
    super.dispose();
  }

  Future<void> reloadAll() async {
    final settings = await _db.getAllSettings();
    _accountName = settings['account_name'] ?? 'Conto Principale';
    _initialBalance = double.tryParse(settings['initial_balance'] ?? '0') ?? 0.0;
    _discreetMode = settings['discreet_mode'] == 'true';
    _bankSyncEnabled = settings['bank_sync_enabled'] != 'false';
    _promptWhenAmountMissing = settings['prompt_when_amount_missing'] != 'false';
    _reminderHour = int.tryParse(settings['reminder_hour'] ?? '9') ?? 9;
    _reminderMinute = int.tryParse(settings['reminder_minute'] ?? '0') ?? 0;
    final rawMonthlyBudget =
        double.tryParse(settings['monthly_spending_budget'] ?? '');
    _monthlySpendingBudget =
        (rawMonthlyBudget != null && rawMonthlyBudget > 0)
            ? rawMonthlyBudget
            : null;
    _monthlyBudgetIncludeFixed =
        settings['monthly_budget_include_fixed'] != 'false';
    _monthlyBudgetAlertsEnabled =
        settings['monthly_budget_alerts_enabled'] != 'false';
    final alerted80 = settings['monthly_budget_alerted_80_month']?.trim() ?? '';
    _monthlyBudgetAlerted80Month = alerted80.isEmpty ? null : alerted80;
    final alerted100 =
        settings['monthly_budget_alerted_100_month']?.trim() ?? '';
    _monthlyBudgetAlerted100Month = alerted100.isEmpty ? null : alerted100;
    _themeMode = switch (settings['theme_mode']) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    _languagePreference =
        AppLocaleConfig.normalizePreference(settings['app_language']);
    _currency = AppCurrency.fromCode(settings['currency_code']);
    _applyLocaleAndCurrencyFormatter();

    final savedPkgs = settings['monitored_packages'];
    if (savedPkgs != null && savedPkgs.isNotEmpty) {
      try {
        final decoded = jsonDecode(savedPkgs);
        if (decoded is List) {
          final loaded = decoded.map((e) => e.toString()).toSet();
          bool migrated = false;
          // Auto-merge new official packages for users who already had legacy ones saved
          if (loaded.contains('it.bper.smartbanking') &&
              !loaded.contains('it.gruppobper.ams.android.bper')) {
            loaded.add('it.gruppobper.ams.android.bper');
            migrated = true;
          }
          if ((loaded.contains('posteitaliane.posteapp.apppostepay') ||
                  loaded.contains('posteitaliane.posteapp.appbpol') ||
                  loaded.contains('it.poste.postepay')) &&
              !loaded.contains('com.posteitaliane.spim')) {
            loaded.add('com.posteitaliane.spim');
            migrated = true;
          }
          if (loaded.contains('com.google.android.apps.walletnfcrel') &&
              !loaded.contains('com.samsung.android.spay')) {
            loaded.add('com.samsung.android.spay');
            migrated = true;
          }
          if (migrated) {
            await _db.setSetting('monitored_packages', jsonEncode(loaded.toList()));
          }
          _monitoredPackages = loaded;
        }
      } catch (_) {}
    }

    _accounts = await _db.getAccounts();
    if (_selectedHomeAccountId != null &&
        !_accounts.any((a) => a.id == _selectedHomeAccountId)) {
      _selectedHomeAccountId = null;
    }
    if (_accounts.isNotEmpty) {
      final def = defaultAccount;
      _accountName = def.name;
      _initialBalance = def.initialBalance;
    }
    _categories = await _db.getCategories();
    _savingsPots = await _db.getSavingsPots();
    _recurringExpenses = await _db.getRecurringExpenses();
    _allTransactions = await _db.getAllTransactions();
    _merchantRules = await _db.getMerchantRules();

    if (_native.supportsBankNotificationListener) {
      _hasAndroidBankSync = await _native.hasNotificationListenerFeature();
      _androidListenerGranted = _hasAndroidBankSync
          ? await _native.isNotificationListenerEnabled()
          : false;
      _androidListenerConnected = _androidListenerGranted
          ? await _native.isNotificationListenerConnected()
          : false;
    }

    _isLoading = false;
    await _syncHomeWidget(forceSyncHidden: false);
    notifyListeners();
  }

  void _applyLocaleAndCurrencyFormatter() {
    MoneyFormatter.configure(
      localeTag: effectiveIntlLocale,
      currency: _currency,
    );
  }

  String _localizedWidgetSubtitle({required bool multiAccount}) {
    final code = effectiveLanguageCode;
    if (multiAccount) {
      return switch (code) {
        'en' => 'Spendable • All accounts',
        'es' => 'Disponible • Todas las cuentas',
        'fr' => 'Disponible • Tous les comptes',
        'de' => 'Verfügbar • Alle Konten',
        _ => 'Spendibile • Tutti i conti',
      };
    }
    return switch (code) {
      'en' => 'Real Spendable',
      'es' => 'Disponible Real',
      'fr' => 'Disponible Réel',
      'de' => 'Verfügbar',
      _ => 'Spendibile Reale',
    };
  }

  Future<void> _syncHomeWidget({bool forceSyncHidden = false}) async {
    final spendable = spendableBalance;
    final subtitle = _localizedWidgetSubtitle(
      multiAccount: _accounts.length > 1,
    );
    await _native.updateHomeWidget(
      spendableFormatted: MoneyFormatter.format(spendable, discreet: false),
      isNegative: spendable < 0,
      discreetMode: _discreetMode,
      forceSyncHidden: forceSyncHidden,
      subtitle: subtitle,
    );
  }

  // --- NAVIGATION & UI PREFERENCES ---

  void setSelectedMonth(DateTime date) {
    _selectedMonth = DateTime(date.year, date.month, 1);
    notifyListeners();
  }

  void previousMonth() {
    _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1, 1);
    notifyListeners();
  }

  void nextMonth() {
    _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 1);
    notifyListeners();
  }

  void setAnalyticsMonths(int months) {
    _analyticsMonths = months;
    notifyListeners();
  }

  Future<void> toggleDiscreetMode() async {
    _discreetMode = !_discreetMode;
    await _db.setSetting('discreet_mode', _discreetMode.toString());
    await _syncHomeWidget(forceSyncHidden: true);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final val = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _db.setSetting('theme_mode', val);
    notifyListeners();
  }

  Future<void> setLanguagePreference(String preference) async {
    _languagePreference = AppLocaleConfig.normalizePreference(preference);
    _applyLocaleAndCurrencyFormatter();
    notifyListeners();
    await _db.setSetting('app_language', _languagePreference);
    await _syncActiveReminders();
    await _syncHomeWidget(forceSyncHidden: false);
    await syncNativeNotificationListener();
  }

  Future<void> setCurrency(AppCurrency currency) async {
    _currency = currency;
    _applyLocaleAndCurrencyFormatter();
    notifyListeners();
    await _db.setSetting('currency_code', currency.code);
    await _syncActiveReminders();
    await _syncHomeWidget(forceSyncHidden: false);
  }

  void setSelectedHomeAccount(String? accountId) {
    _selectedHomeAccountId = accountId;
    notifyListeners();
  }

  Future<void> saveAccount(AccountItem account, {bool isNew = false}) async {
    final toSave = isNew
        ? account.copyWith(
            id: 'acc_${_uuid.v4().substring(0, 8)}',
            sortOrder: _accounts.length,
          )
        : account;
    await _db.upsertAccount(toSave);
    await reloadAll();
  }

  Future<void> setDefaultAccount(String accountId) async {
    final acc = accountById(accountId);
    await _db.upsertAccount(acc.copyWith(isDefault: true));
    await reloadAll();
  }

  Future<void> setAccountCurrentBalance(
    String accountId,
    double desiredCurrent,
  ) async {
    final acc = accountById(accountId);
    final newInitial = FinanceEngine.solveInitialBalanceForAccount(
      accountId: acc.id,
      desiredCurrentBalance: desiredCurrent,
      allTransactions: _allTransactions,
      upToExclusive: FinanceEngine.endOfTodayExclusive(DateTime.now()),
    );
    await _db.upsertAccount(acc.copyWith(initialBalance: newInitial));
    await reloadAll();
  }

  Future<bool> deleteAccount(String id) async {
    final deleted = await _db.deleteAccount(id);
    if (deleted) {
      if (_selectedHomeAccountId == id) {
        _selectedHomeAccountId = null;
      }
      await reloadAll();
    }
    return deleted;
  }

  Future<void> setAccountName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _accountName = trimmed;
    await _db.setSetting('account_name', trimmed);
    if (_accounts.isNotEmpty) {
      await _db.upsertAccount(defaultAccount.copyWith(name: trimmed));
    } else {
      await _db.touchLastModified();
    }
    await reloadAll();
  }

  Future<void> setInitialBalance(double value) async {
    _initialBalance = value;
    await _db.setSetting('initial_balance', value.toString());
    if (_accounts.isNotEmpty) {
      await _db.upsertAccount(defaultAccount.copyWith(initialBalance: value));
    } else {
      await _db.touchLastModified();
    }
    await reloadAll();
  }

  Future<void> setReminderTime(TimeOfDay time) async {
    _reminderHour = time.hour;
    _reminderMinute = time.minute;
    await _db.setSetting('reminder_hour', time.hour.toString());
    await _db.setSetting('reminder_minute', time.minute.toString());
    await _syncActiveReminders();
    notifyListeners();
  }

  /// Sets, updates, or clears (when [amount] is null or <= 0) the global monthly
  /// spending budget, its fixed-expense inclusion mode, and threshold alert toggle.
  Future<void> setMonthlySpendingBudget({
    required double? amount,
    bool? includeFixed,
    bool? alertsEnabled,
  }) async {
    final normalized =
        (amount != null && amount.isFinite && amount > 0) ? amount : null;
    _monthlySpendingBudget = normalized;
    if (includeFixed != null) {
      _monthlyBudgetIncludeFixed = includeFixed;
    }
    if (alertsEnabled != null) {
      _monthlyBudgetAlertsEnabled = alertsEnabled;
    }

    await _db.setSetting(
      'monthly_spending_budget',
      normalized == null ? '' : normalized.toStringAsFixed(2),
    );
    await _db.setSetting(
      'monthly_budget_include_fixed',
      _monthlyBudgetIncludeFixed.toString(),
    );
    await _db.setSetting(
      'monthly_budget_alerts_enabled',
      _monthlyBudgetAlertsEnabled.toString(),
    );

    if (normalized == null) {
      _monthlyBudgetAlerted80Month = null;
      _monthlyBudgetAlerted100Month = null;
      _pendingInAppBudgetAlert = null;
      await _db.setSetting('monthly_budget_alerted_80_month', '');
      await _db.setSetting('monthly_budget_alerted_100_month', '');
      notifyListeners();
      return;
    }

    notifyListeners();
    await _evaluateMonthlyBudgetThresholds();
  }

  Future<void> _evaluateMonthlyBudgetThresholds({DateTime? now}) async {
    final ref = now ?? DateTime.now();
    final status = FinanceEngine.computeMonthlyBudgetStatus(
      monthlyBudget: _monthlySpendingBudget,
      includeFixed: _monthlyBudgetIncludeFixed,
      allTransactions: _allTransactions,
      now: ref,
    );
    if (status == null) return;

    final monthKey = '${ref.year}-${ref.month.toString().padLeft(2, '0')}';

    // Reset fired markers if user raised the budget or deleted expenses so they are back below threshold
    if (!status.isExceeded && _monthlyBudgetAlerted100Month == monthKey) {
      _monthlyBudgetAlerted100Month = null;
      await _db.setSetting('monthly_budget_alerted_100_month', '');
    }
    if (!status.needsAlert && _monthlyBudgetAlerted80Month == monthKey) {
      _monthlyBudgetAlerted80Month = null;
      await _db.setSetting('monthly_budget_alerted_80_month', '');
    }

    if (!_monthlyBudgetAlertsEnabled) return;

    if (status.isExceeded && _monthlyBudgetAlerted100Month != monthKey) {
      _monthlyBudgetAlerted100Month = monthKey;
      _monthlyBudgetAlerted80Month = monthKey;
      await _db.setSetting('monthly_budget_alerted_100_month', monthKey);
      await _db.setSetting('monthly_budget_alerted_80_month', monthKey);
      final event = MonthlyBudgetAlertEvent(
        threshold: MonthlyBudgetThreshold.exceeded100,
        status: status,
        monthKey: monthKey,
      );
      _pendingInAppBudgetAlert = event;
      if (!_budgetAlertController.isClosed) {
        _budgetAlertController.add(event);
      }
      await _notifications.showBudgetThresholdAlert(
        event: event,
        languageCode: effectiveLanguageCode,
      );
      return;
    }

    if (status.isWarning && _monthlyBudgetAlerted80Month != monthKey) {
      _monthlyBudgetAlerted80Month = monthKey;
      await _db.setSetting('monthly_budget_alerted_80_month', monthKey);
      final event = MonthlyBudgetAlertEvent(
        threshold: MonthlyBudgetThreshold.warning80,
        status: status,
        monthKey: monthKey,
      );
      _pendingInAppBudgetAlert = event;
      if (!_budgetAlertController.isClosed) {
        _budgetAlertController.add(event);
      }
      await _notifications.showBudgetThresholdAlert(
        event: event,
        languageCode: effectiveLanguageCode,
      );
    }
  }

  // --- WI-FI LAN SYNC ---

  Future<void> setCurrentMainBalance(double desiredCurrent) async {
    await setAccountCurrentBalance(defaultAccount.id, desiredCurrent);
  }

  // --- TRANSACTIONS ---

  Future<void> addTransaction({
    required String title,
    required double amount,
    required TransactionType type,
    required String categoryId,
    required DateTime date,
    String? accountId,
    String? targetAccountId,
    bool isFixed = false,
    String? recurringExpenseId,
    TransactionSource source = TransactionSource.manual,
    String? sourceApp,
    String? notes,
    String? externalHash,
    int? remindDaysBefore,
  }) async {
    final item = TransactionItem(
      id: _uuid.v4(),
      title: title.trim(),
      amount: amount,
      type: type,
      categoryId: categoryId,
      date: date,
      accountId: accountId ?? defaultAccount.id,
      targetAccountId: targetAccountId,
      isFixed: isFixed,
      recurringExpenseId: recurringExpenseId,
      source: source,
      sourceApp: sourceApp,
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
      externalHash: externalHash,
      remindDaysBefore: remindDaysBefore,
    );
    await _db.insertTransaction(item);
    await reloadAll();
    if (recurringExpenseId != null || remindDaysBefore != null) {
      await _syncActiveReminders();
    }
    if (item.isExpense) {
      await _evaluateMonthlyBudgetThresholds();
    }
  }

  /// Transfers money between two own accounts (excluded from expenses/income/budgets).
  Future<void> addAccountTransfer({
    required String fromAccountId,
    required String toAccountId,
    required double amount,
    DateTime? date,
    String? notes,
  }) async {
    if (fromAccountId == toAccountId || amount <= 0) return;
    final fromAcc = accountById(fromAccountId);
    final toAcc = accountById(toAccountId);
    await addTransaction(
      title: 'Giroconto: ${fromAcc.name} → ${toAcc.name}',
      amount: amount,
      type: TransactionType.accountTransfer,
      categoryId: 'altro',
      date: date ?? DateTime.now(),
      accountId: fromAcc.id,
      targetAccountId: toAcc.id,
      source: TransactionSource.manual,
      notes: notes,
    );
  }

  Future<void> updateTransaction(TransactionItem item) async {
    await _db.updateTransaction(item);
    await reloadAll();
    await _syncActiveReminders();
    await _evaluateMonthlyBudgetThresholds();
  }

  Future<void> dismissOneOffReminder(TransactionItem item) async {
    await _db.updateTransaction(item.copyWith(clearReminder: true));
    await reloadAll();
    await _syncActiveReminders();
  }

  Future<void> deleteTransaction(String id) async {
    await _db.deleteTransaction(id);
    await reloadAll();
    await _syncActiveReminders();
    await _evaluateMonthlyBudgetThresholds();
  }

  // --- RECURRING EXPENSES ---

  Future<void> checkAndApplyAutoRecurring() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final linked = linkedInstallmentCounts;
    bool changed = false;

    for (final rec in _recurringExpenses) {
      if (!rec.isActive || !rec.autoInsert) continue;
      if (rec.isCompleted(linked[rec.id] ?? 0)) continue;
      if (!rec.isDueInMonth(now.year, now.month)) continue;
      final dueDate = rec.dueDateForMonth(now.year, now.month);
      if (today.isBefore(dueDate)) continue;

      final alreadyPaid = rec.isPeriodic
          ? FinanceEngine.isRecurringOccurrencePaid(
              recurring: rec,
              dueDate: dueDate,
              allTransactions: _allTransactions,
            )
          : await _db.isRecurringRegisteredForMonth(
              rec.id,
              now.year,
              now.month,
            );
      if (alreadyPaid) continue;

      final autoTx = TransactionItem(
        id: _uuid.v4(),
        title: rec.title,
        amount: rec.amount,
        type: TransactionType.expense,
        categoryId: rec.categoryId,
        date: dueDate,
        accountId: rec.accountId,
        recurringExpenseId: rec.id,
        isFixed: true,
        source: TransactionSource.autoRecurring,
        sourceApp: rec.isInstallment
            ? 'Rata Fissa'
            : (rec.isPeriodic ? 'Scadenza ${rec.frequencyLabel}' : 'Spesa Fissa'),
        notes: 'Inserimento automatico (giorno ${rec.dayOfMonth})',
      );
      await _db.insertTransaction(autoTx);
      changed = true;
    }

    if (changed) {
      await reloadAll();
      await _evaluateMonthlyBudgetThresholds();
    }
    await _syncActiveReminders();
  }

  Future<void> _syncActiveReminders() async {
    await _notifications.syncRecurringReminders(
      expenses: _recurringExpenses,
      futureTransactions: _allTransactions,
      paidRecurringIdsInCurrentMonth: paidRecurringIdsCurrentMonth,
      linkedInstallmentCounts: linkedInstallmentCounts,
      reminderHour: _reminderHour,
      reminderMinute: _reminderMinute,
      languageCode: effectiveLanguageCode,
      currencySymbol: _currency.symbol,
    );
  }

  Future<void> registerRecurringManually(
    RecurringExpense rec, {
    int? year,
    int? month,
    DateTime? transactionDate,
  }) async {
    final linked = linkedInstallmentCounts[rec.id] ?? 0;
    if (rec.isCompleted(linked)) return;

    final y = year ?? selectedYear;
    final m = month ?? selectedMonthNumber;
    final dueDate = rec.dueDateForMonth(y, m);
    final alreadyPaid = rec.isPeriodic
        ? FinanceEngine.isRecurringOccurrencePaid(
            recurring: rec,
            dueDate: dueDate,
            allTransactions: _allTransactions,
          )
        : await _db.isRecurringRegisteredForMonth(rec.id, y, m);
    if (alreadyPaid) return;

    final txDate = transactionDate ?? dueDate;
    await addTransaction(
      title: rec.title,
      amount: rec.amount,
      type: TransactionType.expense,
      categoryId: rec.categoryId,
      date: txDate,
      accountId: rec.accountId,
      isFixed: true,
      recurringExpenseId: rec.id,
      source: TransactionSource.manual,
      sourceApp: rec.isInstallment
          ? 'Rata Fissa'
          : (rec.isPeriodic ? 'Scadenza ${rec.frequencyLabel}' : 'Spesa Fissa'),
      notes: rec.isInstallment
          ? 'Rata ${rec.paidCount(linked) + 1}/${rec.totalInstallments}'
          : (rec.isPeriodic
              ? 'Registrata manualmente (${rec.frequencyLabel})'
              : 'Registrata manualmente da Spese Fisse'),
    );
    await _syncActiveReminders();
  }

  Future<void> saveRecurringExpense(RecurringExpense item, {bool isNew = false}) async {
    final toSave = isNew
        ? item.copyWith(id: _uuid.v4())
        : item;
    await _db.upsertRecurringExpense(toSave);
    await reloadAll();
    await checkAndApplyAutoRecurring();
  }

  Future<void> updateRecurringInstallments(
    RecurringExpense item,
    int? totalInstallments,
  ) async {
    final RecurringExpense updated;
    if (totalInstallments == null || totalInstallments < 1) {
      updated = item.copyWith(clearInstallments: true);
    } else {
      final linked = linkedInstallmentCounts[item.id] ?? 0;
      final paid = item.paidCount(linked);
      final minAllowed = paid > 1 ? paid : 1;
      updated = item.copyWith(
        totalInstallments: totalInstallments.clamp(minAllowed, 60),
      );
    }
    await _db.upsertRecurringExpense(updated);
    await reloadAll();
    await _syncActiveReminders();
  }

  Future<void> toggleRecurringReserveAll(
    RecurringExpense item,
    bool reserveAll,
  ) async {
    await _db.upsertRecurringExpense(item.copyWith(reserveAllRemaining: reserveAll));
    await reloadAll();
  }

  /// Creates a recurring fixed expense (monthly, periodic, or finite installments) from "Nuova Spesa".
  Future<void> createFixedExpenseFromTransaction({
    required String title,
    required double amount,
    required String categoryId,
    required DateTime date,
    String? accountId,
    int intervalMonths = 1,
    int? totalInstallments,
    int initialPaidInstallments = 0,
    bool reserveAllRemaining = true,
    required bool alreadyPaidThisMonth,
    String? notes,
  }) async {
    final recId = _uuid.v4();
    final effectiveAccountId = accountId ?? defaultAccount.id;
    final isPeriodic = (totalInstallments == null || totalInstallments < 1) &&
        intervalMonths > 1;

    final rec = RecurringExpense(
      id: recId,
      title: title.trim(),
      amount: amount,
      categoryId: categoryId,
      accountId: effectiveAccountId,
      dayOfMonth: date.day,
      intervalMonths: isPeriodic ? intervalMonths : 1,
      anchorYear: isPeriodic ? date.year : null,
      anchorMonth: isPeriodic ? date.month : null,
      totalInstallments: totalInstallments,
      initialPaidInstallments: initialPaidInstallments,
      reserveAllRemaining: reserveAllRemaining,
      autoInsert: false,
      enableNotification: true,
      notifyDaysBefore: isPeriodic ? 7 : 2,
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
    );
    await _db.upsertRecurringExpense(rec);

    if (alreadyPaidThisMonth) {
      final tx = TransactionItem(
        id: _uuid.v4(),
        title: title.trim(),
        amount: amount,
        type: TransactionType.expense,
        categoryId: categoryId,
        date: date,
        accountId: effectiveAccountId,
        isFixed: true,
        recurringExpenseId: recId,
        source: TransactionSource.manual,
        sourceApp: rec.isInstallment
            ? 'Rata Fissa'
            : (rec.isPeriodic ? 'Scadenza ${rec.frequencyLabel}' : 'Spesa Fissa'),
        notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
      );
      await _db.insertTransaction(tx);
    }

    await reloadAll();
    await _syncActiveReminders();
  }

  Future<void> toggleRecurringActive(RecurringExpense item) async {
    await _db.upsertRecurringExpense(item.copyWith(isActive: !item.isActive));
    await reloadAll();
    await _syncActiveReminders();
  }

  Future<void> deleteRecurringExpense(String id) async {
    await _db.deleteRecurringExpense(id);
    await reloadAll();
    await _syncActiveReminders();
  }

  // --- SAVINGS POTS (Separate accounts from Main Account) ---

  Future<void> saveSavingsPot(SavingsPot pot, {bool isNew = false}) async {
    final toSave = isNew ? pot.copyWith(id: _uuid.v4()) : pot;
    await _db.upsertSavingsPot(toSave);
    await reloadAll();
  }

  Future<void> deleteSavingsPot(String id) async {
    await _db.deleteSavingsPot(id);
    await reloadAll();
  }

  /// Transfers money from an Account -> Savings Pot (reduces account balance, adds to pot).
  Future<void> depositToSavingsPot({
    required SavingsPot pot,
    required double amount,
    String? accountId,
    DateTime? date,
    String? notes,
  }) async {
    final tx = TransactionItem(
      id: _uuid.v4(),
      title: 'Versamento: ${pot.name}',
      amount: amount,
      type: TransactionType.savingsDeposit,
      categoryId: 'risparmi',
      date: date ?? DateTime.now(),
      accountId: accountId ?? defaultAccount.id,
      savingsPotId: pot.id,
      source: TransactionSource.manual,
      sourceApp: pot.name,
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
    );
    await _db.executeSavingsTransfer(pot: pot, transferTx: tx);
    await reloadAll();
  }

  /// Transfers money from Savings Pot -> an Account (reduces pot, increases account balance).
  Future<void> withdrawFromSavingsPot({
    required SavingsPot pot,
    required double amount,
    String? accountId,
    DateTime? date,
    String? notes,
  }) async {
    final tx = TransactionItem(
      id: _uuid.v4(),
      title: 'Prelievo: ${pot.name}',
      amount: amount,
      type: TransactionType.savingsWithdrawal,
      categoryId: 'risparmi',
      date: date ?? DateTime.now(),
      accountId: accountId ?? defaultAccount.id,
      savingsPotId: pot.id,
      source: TransactionSource.manual,
      sourceApp: pot.name,
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
    );
    await _db.executeSavingsTransfer(pot: pot, transferTx: tx);
    await reloadAll();
  }

  // --- UNIVERSAL BANK NOTIFICATIONS & HYBRID INBOX ---

  Future<void> refreshAndroidPermissionState() async {
    if (!_native.supportsBankNotificationListener) return;
    _androidListenerGranted = await _native.isNotificationListenerEnabled();
    _androidListenerConnected = _androidListenerGranted
        ? await _native.isNotificationListenerConnected()
        : false;
    if (_hasAndroidBankSync &&
        _androidListenerGranted &&
        !_androidListenerConnected) {
      await _native.requestNotificationListenerRebind();
      _androidListenerConnected = await _native.isNotificationListenerConnected();
    }
    notifyListeners();
  }

  Future<bool> rebindAndroidNotificationListener() async {
    if (!_native.supportsBankNotificationListener) return false;
    final requested = await _native.requestNotificationListenerRebind();
    _androidListenerGranted = await _native.isNotificationListenerEnabled();
    _androidListenerConnected = _androidListenerGranted
        ? await _native.isNotificationListenerConnected()
        : false;
    notifyListeners();
    return requested;
  }

  Future<void> openNotificationListenerSettings() async {
    await _native.openNotificationListenerSettings();
  }

  Future<void> openAutostartOrAppSettings() async {
    await _native.openAutostartOrAppSettings();
  }

  Future<void> setBankSyncEnabled(bool enabled) async {
    _bankSyncEnabled = enabled;
    await _db.setSetting('bank_sync_enabled', enabled.toString());
    await syncNativeNotificationListener();
    notifyListeners();
  }

  Future<void> setPromptWhenAmountMissing(bool enabled) async {
    _promptWhenAmountMissing = enabled;
    await _db.setSetting('prompt_when_amount_missing', enabled.toString());
    await syncNativeNotificationListener();
    notifyListeners();
  }

  Future<void> toggleMonitoredPackage(String packageName, bool enabled) async {
    final updated = Set<String>.from(_monitoredPackages);
    if (enabled) {
      updated.add(packageName);
    } else {
      updated.remove(packageName);
    }
    _monitoredPackages = updated;
    await _db.setSetting('monitored_packages', jsonEncode(updated.toList()));
    await syncNativeNotificationListener();
    notifyListeners();
  }

  Future<void> syncNativeNotificationListener() async {
    if (!_native.supportsBankNotificationListener) return;
    await _native.syncNotificationConfig(
      enabled: _bankSyncEnabled,
      monitoredPackages: _monitoredPackages,
      promptWhenAmountMissing: _promptWhenAmountMissing,
      languageCode: effectiveLanguageCode,
    );
  }

  Future<List<InstalledAppInfo>> loadInstalledAndroidApps() {
    return _native.getInstalledApps();
  }

  Future<List<NotificationDiagnosticEntry>> loadNotificationDiagnostics() {
    return _native.getNotificationDiagnosticLog();
  }

  Future<void> clearNotificationDiagnostics() {
    return _native.clearNotificationDiagnosticLog();
  }

  /// Matches an Apple Pay card name (e.g. "Revolut Visa") to a local account by name,
  /// falling back to the default account when no clear match exists.
  String resolveAccountIdForCardName(String? cardName) {
    final normalizedCard = _normalizeCardMatchText(cardName);
    if (normalizedCard.isEmpty) return defaultAccount.id;

    for (final account in _accounts) {
      final normalizedAccount = _normalizeCardMatchText(account.name);
      if (normalizedAccount.isEmpty) continue;
      if (normalizedCard == normalizedAccount ||
          normalizedCard.contains(normalizedAccount) ||
          normalizedAccount.contains(normalizedCard)) {
        return account.id;
      }
    }
    return defaultAccount.id;
  }

  String _normalizeCardMatchText(String? raw) {
    if (raw == null) return '';
    final cleaned = raw
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where(
          (w) =>
              w.length >= 2 &&
              !const {'carta', 'card', 'conto', 'apple', 'pay', 'debit', 'credit'}
                  .contains(w),
        )
        .join(' ')
        .trim();
    return cleaned;
  }

  Future<int> drainBackgroundBankNotifications() async {
    final canDrainAndroid =
        _native.supportsBankNotificationListener && _bankSyncEnabled;
    final canDrainIos = _native.supportsApplePayShortcuts;
    if (!canDrainAndroid && !canDrainIos) return 0;
    final rawList = await _native.drainPendingNotifications();
    int processed = 0;
    for (final raw in rawList) {
      final ok = await ingestRawBankNotification(raw);
      if (ok) processed++;
    }
    return processed;
  }

  /// Processes a raw bank/wallet notification (real Android event, Apple Pay Shortcut, or Settings simulator).
  /// Returns true if a transaction was saved.
  Future<bool> ingestRawBankNotification(RawBankNotification raw) async {
    final paidInMonth = FinanceEngine.paidRecurringIdsForMonth(
      _allTransactions,
      raw.timestamp.year,
      raw.timestamp.month,
    );

    final linked = linkedInstallmentCounts;
    final rawDay = DateTime(raw.timestamp.year, raw.timestamp.month, raw.timestamp.day);
    final rawWindowEnd = DateTime(
      raw.timestamp.year,
      raw.timestamp.month,
      raw.timestamp.day + FinanceEngine.futureExpenseReserveWindowDays + 1,
    );
    final eligibleRecurring = _recurringExpenses.where((r) {
      if (!r.isActive || r.isCompleted(linked[r.id] ?? 0)) return false;
      if (!r.isPeriodic) return true;
      if (r.isDueInMonth(raw.timestamp.year, raw.timestamp.month)) {
        final due = r.dueDateForMonth(raw.timestamp.year, raw.timestamp.month);
        return !FinanceEngine.isRecurringOccurrencePaid(
          recurring: r,
          dueDate: due,
          allTransactions: _allTransactions,
        );
      }
      final nextDue = r.nextDueDateOnOrAfter(
        DateTime(raw.timestamp.year, raw.timestamp.month + 1, 1),
      );
      return !nextDue.isBefore(rawDay) &&
          nextDue.isBefore(rawWindowEnd) &&
          !FinanceEngine.isRecurringOccurrencePaid(
            recurring: r,
            dueDate: nextDue,
            allTransactions: _allTransactions,
          );
    }).toList();

    final parsed = raw.isStructuredQuickReply
        ? BankNotificationParser.parseQuickReply(
            amount: raw.structuredAmount!,
            merchant: raw.structuredMerchant!,
            isExpense: raw.structuredIsExpense!,
            sourceApp: BankSourceApp.resolveAppName(raw.packageName, raw.appName),
            receivedAt: raw.timestamp,
            rules: _merchantRules,
            activeRecurring: eligibleRecurring,
            paidRecurringIdsThisMonth: paidInMonth,
          )
        : raw.isStructuredApplePay
            ? BankNotificationParser.parseApplePay(
                amount: raw.structuredAmount!,
                merchant: raw.structuredMerchant!,
                cardName: raw.cardName,
                receivedAt: raw.timestamp,
                rules: _merchantRules,
                activeRecurring: eligibleRecurring,
                paidRecurringIdsThisMonth: paidInMonth,
              )
            : BankNotificationParser.parse(
                packageName: raw.packageName,
                appName: raw.appName,
                title: raw.title,
                body: raw.body,
                receivedAt: raw.timestamp,
                rules: _merchantRules,
                activeRecurring: eligibleRecurring,
                paidRecurringIdsThisMonth: paidInMonth,
              );

    if (parsed == null) return false;

    final resolvedAccountId = raw.isStructuredApplePay
        ? resolveAccountIdForCardName(raw.cardName)
        : defaultAccount.id;

    final minuteKey = raw.timestamp.millisecondsSinceEpoch ~/ 60000;
    final extHash = 'notif|${raw.packageName}|${parsed.amount.toStringAsFixed(2)}|$minuteKey';
    if (await _db.hasTransactionWithExternalHash(extHash)) {
      return false;
    }

    // Cross-app deduplication (e.g. Google Wallet + BPER, PayPal + BPER) within ±60 seconds
    const crossAppWindow = Duration(seconds: 60);
    TransactionItem? matchingCrossAppTx;
    for (final tx in _allTransactions) {
      if (tx.source != TransactionSource.notification) continue;
      final sameDirection = (parsed.isExpense && tx.isExpense) ||
          (!parsed.isExpense && tx.isIncome);
      if (!sameDirection) continue;
      if ((tx.amount - parsed.amount).abs() >= 0.005) continue;
      if (tx.date.difference(raw.timestamp).abs() > crossAppWindow) {
        continue;
      }
      final hashParts = tx.externalHash?.split('|');
      final txPkg = (hashParts != null &&
              hashParts.length >= 2 &&
              hashParts[0] == 'notif')
          ? hashParts[1]
          : null;
      final isDifferentApp = txPkg != null
          ? txPkg != raw.packageName
          : (tx.sourceApp != null && tx.sourceApp != parsed.sourceApp);
      if (isDifferentApp) {
        matchingCrossAppTx = tx;
        break;
      }
    }
    if (matchingCrossAppTx != null) {
      final existingIsGeneric = BankNotificationParser.isGenericMerchantName(
        matchingCrossAppTx.title,
      );
      final incomingIsGeneric = BankNotificationParser.isGenericMerchantName(
        parsed.merchant,
      );
      if (existingIsGeneric && !incomingIsGeneric) {
        await updateTransaction(
          matchingCrossAppTx.copyWith(
            title: parsed.merchant,
            categoryId: parsed.suggestedCategoryId,
            isFixed: matchingCrossAppTx.isFixed || parsed.matchedRecurringId != null,
            recurringExpenseId:
                parsed.matchedRecurringId ?? matchingCrossAppTx.recurringExpenseId,
          ),
        );
      }
      return false;
    }

    await addTransaction(
      title: parsed.merchant,
      amount: parsed.amount,
      type: parsed.isExpense ? TransactionType.expense : TransactionType.income,
      categoryId: parsed.suggestedCategoryId,
      date: raw.timestamp,
      accountId: resolvedAccountId,
      isFixed: parsed.matchedRecurringId != null,
      recurringExpenseId: parsed.matchedRecurringId,
      source: TransactionSource.notification,
      sourceApp: parsed.sourceApp,
      notes: 'Sincronizzato da ${parsed.sourceApp}',
      externalHash: extHash,
    );
    return true;
  }

  /// Learns or updates a merchant rule so future transactions for the same merchant
  /// automatically use the chosen display name and category, and backfills all past
  /// matching transactions of the same type to the same category.
  Future<void> learnMerchantRule({
    required String rawMerchant,
    required String displayName,
    required String categoryId,
    required bool isExpense,
  }) async {
    final cleanedDisplay =
        displayName.trim().isEmpty ? rawMerchant.trim() : displayName.trim();
    final patternSource = BankNotificationParser.isGenericMerchantName(rawMerchant)
        ? cleanedDisplay
        : rawMerchant;
    final pattern = TransactionItem.normalizeMerchantKey(patternSource);
    final displayKey = TransactionItem.normalizeMerchantKey(cleanedDisplay);
    if (pattern.length < 3 ||
        pattern == 'altro' ||
        BankNotificationParser.isGenericMerchantName(pattern)) {
      return;
    }

    MerchantRule? existing;
    for (final r in _merchantRules) {
      if (r.isExpense != isExpense) continue;
      final ruleDisplayKey = TransactionItem.normalizeMerchantKey(r.displayName);
      if (r.merchantPattern == pattern ||
          ruleDisplayKey == pattern ||
          r.merchantPattern == displayKey ||
          ruleDisplayKey == displayKey) {
        existing = r;
        break;
      }
    }

    final rule = MerchantRule(
      id: existing?.id ?? _uuid.v4(),
      merchantPattern: existing?.merchantPattern ?? pattern,
      displayName: cleanedDisplay,
      categoryId: categoryId,
      isExpense: isExpense,
      autoSave: true,
    );
    await _db.upsertMerchantRule(rule);

    final keysToBackfill = <String>{
      rule.merchantPattern,
      pattern,
      displayKey,
      if (existing != null) existing.merchantPattern,
      if (existing != null)
        TransactionItem.normalizeMerchantKey(existing.displayName),
    }..removeWhere(
        (k) => k.length < 3 || k == 'altro' || BankNotificationParser.isGenericMerchantName(k),
      );

    await _db.recategorizeTransactionsByMerchantKeys(
      merchantKeys: keysToBackfill,
      type: isExpense ? TransactionType.expense : TransactionType.income,
      categoryId: categoryId,
    );
    await reloadAll();
  }

  Future<void> saveMerchantRule(MerchantRule rule, {bool isNew = false}) async {
    final previous = isNew
        ? null
        : _merchantRules.where((r) => r.id == rule.id).firstOrNull;
    final toSave = isNew
        ? MerchantRule(
            id: _uuid.v4(),
            merchantPattern: rule.merchantPattern,
            displayName: rule.displayName,
            categoryId: rule.categoryId,
            isExpense: rule.isExpense,
            autoSave: rule.autoSave,
          )
        : rule;
    await _db.upsertMerchantRule(toSave);

    final keysToBackfill = <String>{
      TransactionItem.normalizeMerchantKey(toSave.merchantPattern),
      TransactionItem.normalizeMerchantKey(toSave.displayName),
      if (previous != null)
        TransactionItem.normalizeMerchantKey(previous.merchantPattern),
      if (previous != null)
        TransactionItem.normalizeMerchantKey(previous.displayName),
    }..removeWhere(
        (k) => k.length < 3 || k == 'altro' || BankNotificationParser.isGenericMerchantName(k),
      );

    await _db.recategorizeTransactionsByMerchantKeys(
      merchantKeys: keysToBackfill,
      type: toSave.isExpense ? TransactionType.expense : TransactionType.income,
      categoryId: toSave.categoryId,
    );
    await reloadAll();
  }

  /// Suggests a category for a merchant name using learned rules first, then built-in hints.
  /// Returns null when no specific match is found.
  String? suggestedCategoryForMerchant(
    String merchant, {
    required bool isExpense,
  }) {
    final trimmed = merchant.trim();
    if (trimmed.length < 2) return null;
    final key = TransactionItem.normalizeMerchantKey(trimmed);
    if (key == 'altro') return null;

    final matched = BankNotificationParser.matchBestRule(
      rules: _merchantRules,
      merchantKey: key,
      isExpense: isExpense,
    );
    if (matched != null) return matched.categoryId;

    if (isExpense) {
      final guessed = BankNotificationParser.guessCategory(key, isExpense: true);
      return guessed == 'altro' ? null : guessed;
    }
    return null;
  }

  Future<void> deleteMerchantRule(String id) async {
    await _db.deleteMerchantRule(id);
    await reloadAll();
  }

  // --- CATEGORIES ---

  Future<void> saveCategory(CategoryItem cat, {bool isNew = false}) async {
    final toSave = isNew
        ? cat.copyWith(id: 'cat_${_uuid.v4().substring(0, 8)}', isSystem: false)
        : cat;
    await _db.upsertCategory(toSave);
    await reloadAll();
  }

  Future<void> setCategoryMonthlyBudget(
    CategoryItem cat,
    double? monthlyBudget,
  ) async {
    final updated = (monthlyBudget == null || monthlyBudget <= 0)
        ? cat.copyWith(clearBudget: true)
        : cat.copyWith(monthlyBudget: monthlyBudget);
    await _db.upsertCategory(updated);
    await reloadAll();
  }

  Future<void> deleteCategory(String id) async {
    await _db.deleteCategory(id);
    await reloadAll();
  }

  // --- IMPORT CSV / EXPORT CSV / BACKUP JSON ---

  Future<CsvImportPreview?> pickAndPreviewCsv() async {
    final content = await _native.pickTextFile(dialogTitle: 'Seleziona estratto conto CSV');
    if (content == null || content.trim().isEmpty) return null;
    final existingHashes = await _db.getExistingExternalHashes();
    return ImportExportService.parseBankCsv(
      csvContent: content,
      existingHashes: existingHashes,
      rules: _merchantRules,
    );
  }

  Future<int> commitCsvImport(List<TransactionItem> items) async {
    if (items.isEmpty) return 0;
    await _db.insertTransactionsBatch(items);
    await reloadAll();
    await _evaluateMonthlyBudgetThresholds();
    return items.length;
  }

  Future<String?> exportCsvFile() async {
    final catMap = {for (final c in _categories) c.id: c.name};
    final csv = ImportExportService.exportTransactionsToCsv(
      transactions: _allTransactions,
      categoryNamesById: catMap,
    );
    final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    return _native.saveTextFile(
      fileName: 'BankTracker_Movimenti_$stamp.csv',
      mimeType: 'text/csv',
      content: csv,
    );
  }

  Future<String?> exportJsonBackupFile() async {
    final map = await _db.exportFullBackup();
    final json = ImportExportService.encodeBackupJson(map);
    final stamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    return _native.saveTextFile(
      fileName: 'BankTracker_Backup_$stamp.json',
      mimeType: 'application/json',
      content: json,
    );
  }

  Future<bool> pickAndRestoreJsonBackup() async {
    final content = await _native.pickTextFile(dialogTitle: 'Seleziona backup JSON BankTracker');
    if (content == null || content.trim().isEmpty) return false;
    final decoded = ImportExportService.decodeBackupJson(content);
    if (decoded == null) return false;
    await _db.restoreFullBackup(decoded);
    await reloadAll();
    await syncNativeNotificationListener();
    await _syncActiveReminders();
    return true;
  }

  Future<void> resetAllData() async {
    await _db.resetAllData();
    await reloadAll();
    await _syncActiveReminders();
  }

  /// Loads clean realistic demo data so the user can test every screen immediately.
  Future<void> loadDemoData() async {
    final now = DateTime.now();
    await setInitialBalance(2400.0);

    await saveRecurringExpense(
      RecurringExpense(
        id: '',
        title: 'Affitto Casa',
        merchantPattern: 'affitto',
        amount: 650.0,
        categoryId: 'casa',
        dayOfMonth: 5,
        autoInsert: false,
        enableNotification: true,
        notifyDaysBefore: 2,
      ),
      isNew: true,
    );

    await saveRecurringExpense(
      RecurringExpense(
        id: '',
        title: 'Acquisto Tech (PayPal 3 Rate)',
        merchantPattern: 'paypal',
        amount: 120.0,
        categoryId: 'shopping',
        dayOfMonth: 18,
        totalInstallments: 3,
        reserveAllRemaining: true,
        autoInsert: false,
        enableNotification: true,
        notifyDaysBefore: 1,
      ),
      isNew: true,
    );

    await saveRecurringExpense(
      RecurringExpense(
        id: '',
        title: 'Fibra & Luce',
        merchantPattern: 'enel',
        amount: 65.0,
        categoryId: 'utenze',
        dayOfMonth: 15,
        autoInsert: false,
        enableNotification: true,
        notifyDaysBefore: 1,
      ),
      isNew: true,
    );

    await saveRecurringExpense(
      RecurringExpense(
        id: '',
        title: 'Netflix & Spotify',
        merchantPattern: 'netflix',
        amount: 23.98,
        categoryId: 'abbonamenti',
        dayOfMonth: 27,
        autoInsert: false,
        enableNotification: true,
        notifyDaysBefore: 1,
      ),
      isNew: true,
    );

    // Savings pots
    final emergencyPot = SavingsPot(
      id: _uuid.v4(),
      name: 'Fondo Emergenze',
      iconKey: 'shield',
      colorValue: 0xFF059669,
      balance: 3500.0,
      targetAmount: 5000.0,
    );
    final travelPot = SavingsPot(
      id: _uuid.v4(),
      name: 'Vacanze Estate',
      iconKey: 'beach_access',
      colorValue: 0xFF0284C7,
      balance: 620.0,
      targetAmount: 1500.0,
    );
    await _db.upsertSavingsPot(emergencyPot);
    await _db.upsertSavingsPot(travelPot);

    // Current & previous month transactions for rich analytics
    final demoTxs = [
      TransactionItem(
        id: _uuid.v4(),
        title: 'Stipendio',
        amount: 2100.0,
        type: TransactionType.income,
        categoryId: 'stipendio',
        date: DateTime(now.year, now.month, 1),
        source: TransactionSource.notification,
        sourceApp: 'BPER Banca',
      ),
      TransactionItem(
        id: _uuid.v4(),
        title: 'Conad Superstore',
        amount: 84.50,
        type: TransactionType.expense,
        categoryId: 'spesa',
        date: DateTime(now.year, now.month, now.day > 3 ? now.day - 2 : 1),
        source: TransactionSource.notification,
        sourceApp: 'Google Wallet',
      ),
      TransactionItem(
        id: _uuid.v4(),
        title: 'Q8 Carburante',
        amount: 55.00,
        type: TransactionType.expense,
        categoryId: 'trasporti',
        date: DateTime(now.year, now.month, now.day > 5 ? now.day - 4 : 1),
        source: TransactionSource.notification,
        sourceApp: 'BPER Banca',
      ),
      TransactionItem(
        id: _uuid.v4(),
        title: 'Pizzeria Da Ciro',
        amount: 34.00,
        type: TransactionType.expense,
        categoryId: 'ristoranti',
        date: DateTime(now.year, now.month, now.day > 2 ? now.day - 1 : 1),
        source: TransactionSource.manual,
      ),
      // Previous month data
      TransactionItem(
        id: _uuid.v4(),
        title: 'Stipendio',
        amount: 2100.0,
        type: TransactionType.income,
        categoryId: 'stipendio',
        date: DateTime(now.year, now.month - 1, 1),
      ),
      TransactionItem(
        id: _uuid.v4(),
        title: 'Affitto Casa',
        amount: 650.0,
        type: TransactionType.expense,
        categoryId: 'casa',
        isFixed: true,
        date: DateTime(now.year, now.month - 1, 5),
      ),
      TransactionItem(
        id: _uuid.v4(),
        title: 'Conad Superstore',
        amount: 245.0,
        type: TransactionType.expense,
        categoryId: 'spesa',
        date: DateTime(now.year, now.month - 1, 14),
      ),
      TransactionItem(
        id: _uuid.v4(),
        title: 'Amazon',
        amount: 79.90,
        type: TransactionType.expense,
        categoryId: 'shopping',
        date: DateTime(now.year, now.month - 1, 19),
      ),
    ];

    await _db.insertTransactionsBatch(demoTxs);
    await reloadAll();
    await checkAndApplyAutoRecurring();
  }
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'BankTracker';

  @override
  String get navHome => 'Home';

  @override
  String get navFixed => 'Fixed';

  @override
  String get navTransactions => 'Activity';

  @override
  String get navSavings => 'Savings';

  @override
  String get navAnalytics => 'Analytics';

  @override
  String get tooltipWifiSync => 'Local Wi-Fi Sync (Android ↔ Linux)';

  @override
  String get tooltipShowAmounts => 'Show amounts';

  @override
  String get tooltipHideAmounts => 'Hide amounts';

  @override
  String get tooltipSettings => 'Settings';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get delete => 'Delete';

  @override
  String get close => 'Close';

  @override
  String get confirm => 'Confirm';

  @override
  String get ignore => 'Ignore';

  @override
  String get edit => 'Edit';

  @override
  String get ok => 'OK';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get all => 'All';

  @override
  String get allAccounts => 'All accounts';

  @override
  String get system => 'System';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get manage => 'Manage';

  @override
  String get seeAll => 'See all';

  @override
  String get newLabel => 'New';

  @override
  String get defaultBadge => 'Default';

  @override
  String get notesOptional => 'Notes (optional)';

  @override
  String get category => 'Category';

  @override
  String get accountCard => 'Account / Card';

  @override
  String amountWithSymbol(Object symbol) {
    return 'Amount ($symbol)';
  }

  @override
  String get enterValidAmount => 'Enter a valid amount > 0';

  @override
  String get enterName => 'Enter a name';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get newExpense => 'New Expense';

  @override
  String get realSpendableBalance => 'Real Spendable Balance';

  @override
  String get availableStatus => 'Available';

  @override
  String get underReserveStatus => 'Under reserve';

  @override
  String get monthIncome => 'Month income';

  @override
  String get monthExpenses => 'Month expenses';

  @override
  String get monthSurplus => 'Month net';

  @override
  String get transfer => 'Transfer';

  @override
  String get newAccount => 'New account';

  @override
  String get totalNetWorth => 'Total Net Worth';

  @override
  String get savingsPotsTitle => 'Savings Pots';

  @override
  String get dueSoonTitle => 'Due soon';

  @override
  String get markPaid => 'Mark paid';

  @override
  String get plannedSuffix => 'Planned';

  @override
  String get monthlyBudgetAlertTitle => 'Monthly Budget Alert';

  @override
  String get budgetExceededShort => 'Exceeded';

  @override
  String get budgetNearLimitShort => 'Near limit';

  @override
  String pendingBankNotificationsTitle(Object count) {
    return '$count bank notifications to confirm';
  }

  @override
  String get pendingBankNotificationsSubtitle =>
      'Tap to confirm in 1 tap and learn the rule';

  @override
  String get upcomingFixedTitle => 'Upcoming Fixed Bills';

  @override
  String get noFixedConfiguredHint =>
      'No fixed expenses configured. Add them in the Fixed tab to protect your real balance.';

  @override
  String get allFixedPaidThisMonth =>
      'All fixed expenses for this month are already paid!';

  @override
  String dueOnDate(Object date) {
    return 'Due $date';
  }

  @override
  String get markPaidNowTooltip => 'Mark as paid now';

  @override
  String get recentTransactions => 'Recent Activity';

  @override
  String get noTransactionsYet => 'No transactions yet';

  @override
  String get noTransactionsHint =>
      'Add your first expense or enable bank notification sync in Settings.';

  @override
  String spendableNetOnlyPending(Object amount) {
    return 'Net of fixed bills still pending this month ($amount)';
  }

  @override
  String spendableNetPrefix(Object parts) {
    return 'Net of $parts';
  }

  @override
  String spendablePartPending(Object amount) {
    return 'pending fixed ($amount)';
  }

  @override
  String spendablePartInstallments(Object amount) {
    return 'reserved installments ($amount)';
  }

  @override
  String spendablePartPeriodic(Object amount) {
    return 'periodic ≤40d ($amount)';
  }

  @override
  String spendablePartFuture(Object amount) {
    return 'future expenses ≤40d ($amount)';
  }

  @override
  String get fixedAndInstallmentsTitle => 'Fixed & Installments';

  @override
  String get newFixed => 'New Fixed';

  @override
  String get monthlyFixedCommitment => 'Monthly Fixed Total';

  @override
  String activeCountBadge(Object count) {
    return '$count active';
  }

  @override
  String get dueThisMonthPill => 'Due this month';

  @override
  String get periodicReservePill => 'Periodic ≤40d';

  @override
  String get installmentsAndPeriodicPill => 'Installm. + Period.';

  @override
  String get futureInstallmentsReservePill => 'Installments reserve';

  @override
  String totalReservedOnSpendable(Object amount) {
    return 'Total reserved from Spendable Balance: $amount';
  }

  @override
  String get noFixedEmptyTitle => 'No fixed expenses yet';

  @override
  String get noFixedEmptySubtitle =>
      'Add recurring expenses (monthly, bimonthly, quarterly, semi-annual or annual) or installment plans to protect your real balance.';

  @override
  String upcomingPeriodicSection(Object count) {
    return 'Upcoming periodic bills ($count)';
  }

  @override
  String completedInstallmentsTitle(Object count) {
    return 'Completed Plans ($count)';
  }

  @override
  String get completedInstallmentsSubtitle =>
      'Finished installment plans — no longer affect balance';

  @override
  String get freqMonthly => 'Monthly';

  @override
  String get freqBimonthly => 'Bimonthly';

  @override
  String get freqQuarterly => 'Quarterly';

  @override
  String get freqSemiannual => 'Semi-annual';

  @override
  String get freqAnnual => 'Annual';

  @override
  String get unitMonthly => 'per month';

  @override
  String get unitBimonthly => 'every 2 months';

  @override
  String get unitQuarterly => 'every 3 months';

  @override
  String get unitSemiannual => 'every 6 months';

  @override
  String get unitAnnual => 'per year';

  @override
  String get unitPerMonthInstallment => 'per month';

  @override
  String dayNumber(Object day) {
    return 'Day $day';
  }

  @override
  String installmentPlanProgress(Object paid, Object total) {
    return 'Installment Plan ($paid/$total paid)';
  }

  @override
  String get recurringMonthlyTitle => 'Monthly recurring';

  @override
  String get recurringMonthlySubtitle => 'Repeats every month indefinitely';

  @override
  String periodicWithin40Subtitle(Object days) {
    return 'In $days days — already reserved from Spendable (≤40d)';
  }

  @override
  String periodicFarSubtitle(Object unit) {
    return 'Repeats $unit • won\'t affect Spendable until ≤40d';
  }

  @override
  String periodicDueThisMonthSubtitle(Object unit) {
    return 'Due this month ($unit)';
  }

  @override
  String get switchToInstallments => 'Switch to plan';

  @override
  String get paidEarlyTag => 'Paid early';

  @override
  String get paidThisMonthTag => 'Paid this month';

  @override
  String reservedTag(Object date) {
    return 'Reserved • $date';
  }

  @override
  String expectedOnTag(Object date) {
    return 'Expected $date';
  }

  @override
  String get autoTag => 'Auto';

  @override
  String get remindSameDayTag => 'Same-day alert';

  @override
  String remindDaysBeforeTag(Object days) {
    return 'Alert -${days}d';
  }

  @override
  String registerInstallmentBtn(Object next, Object total) {
    return 'Log $next/$total';
  }

  @override
  String get registerEarlyBtn => 'Log early';

  @override
  String get registerNowBtn => 'Log now';

  @override
  String get deleteFixedTitle => 'Delete fixed expense';

  @override
  String deleteFixedContent(Object title) {
    return 'Remove \"$title\"?\nAlready logged transactions will stay in history.';
  }

  @override
  String get installmentWordSingular => 'inst.';

  @override
  String get installmentWordPlural => 'inst.';

  @override
  String get editFixedTitle => 'Edit Fixed Expense';

  @override
  String get newFixedTitle => 'New Fixed Expense';

  @override
  String get recurringModeLabel => 'Recurring';

  @override
  String get installmentsModeLabel => 'Installments';

  @override
  String get frequencyLabel => 'Frequency';

  @override
  String get periodicNoSinkingInfo =>
      'No monthly sinking fund: deducted from Spendable in the due month or within 40 days before.';

  @override
  String get nextDueDateLabel => 'Next due date';

  @override
  String get monthlyChargeDay => 'Monthly charge day';

  @override
  String get chargeAccount => 'Debit account';

  @override
  String get totalInstallmentsLabel => 'Total installments (months)';

  @override
  String get alreadyPaidBeforeToday => 'Installments paid before today';

  @override
  String get reserveAllRemainingTitle =>
      'Reserve all remaining installments from Spendable';

  @override
  String get autoInsertTitle => 'Auto-insert on due date';

  @override
  String get autoInsertSubtitle =>
      'Avoids duplicates if the bank notification arrives first';

  @override
  String get reminderNotifTitle => 'Reminder notification';

  @override
  String get reminderAdvanceLabel => 'Reminder lead time';

  @override
  String get advSameDay => 'Same day';

  @override
  String get advOneDay => '1 day before';

  @override
  String advDaysBefore(Object days) {
    return '$days days before';
  }

  @override
  String get bankKeywordDedup => 'Bank keyword for deduplication (optional)';

  @override
  String get expenseLabel => 'Expense';

  @override
  String get incomeLabel => 'Income';

  @override
  String get editExpenseTitle => 'Edit Expense';

  @override
  String get editIncomeTitle => 'Edit Income';

  @override
  String get newIncomeTitle => 'New Income';

  @override
  String get transferBetweenAccountsTitle => 'Transfer Between Accounts';

  @override
  String get fromAccount => 'From account';

  @override
  String get toAccount => 'To account';

  @override
  String get saveExpenseBtn => 'Save Expense';

  @override
  String get saveIncomeBtn => 'Save Income';

  @override
  String get confirmTransferBtn => 'Confirm Transfer';

  @override
  String get fixedExpenseSwitch => 'Fixed / Recurring Expense';

  @override
  String get alreadyPaidThisMonth => 'Already paid this month';

  @override
  String get firstInstallmentAlreadyPaid => '1st installment already paid';

  @override
  String get deleteTransactionTitle => 'Delete transaction';

  @override
  String deleteTransactionConfirm(Object title) {
    return 'Delete \"$title\"?';
  }

  @override
  String get merchantTitleLabel => 'Title / Merchant *';

  @override
  String get dateLabel => 'Date';

  @override
  String get searchMerchantHint => 'Search merchant or category...';

  @override
  String get filterExpenses => 'Expenses';

  @override
  String get filterVariable => 'Variable';

  @override
  String get filterFixed => 'Fixed';

  @override
  String get filterIncome => 'Income';

  @override
  String get filterSavings => 'Savings';

  @override
  String netLabel(Object amount) {
    return 'Net: $amount';
  }

  @override
  String txCountLabel(Object count) {
    return '$count transactions';
  }

  @override
  String get noTxThisMonth => 'No transactions this month';

  @override
  String get importCsvTooltip => 'Import bank CSV';

  @override
  String get inboxTooltip => 'Bank notifications inbox';

  @override
  String get confirmCsvTitle => 'Confirm CSV Import';

  @override
  String get importBtn => 'Import';

  @override
  String get fixedBadge => 'Fixed';

  @override
  String get reminderBadge => 'Reminder';

  @override
  String deletedSnack(Object title) {
    return '\"$title\" deleted';
  }

  @override
  String get savingsTitle => 'Savings Pots';

  @override
  String get newPotBtn => 'New Pot';

  @override
  String get totalSavingsLabel => 'Total Savings';

  @override
  String get depositBtn => 'Deposit';

  @override
  String get withdrawBtn => 'Withdraw';

  @override
  String get noSavingsTitle => 'No savings pots yet';

  @override
  String get analyticsTitle => 'Analytics & Insights';

  @override
  String get incomeVsExpenses => 'Income vs Expenses';

  @override
  String get fixedVsVariable => 'Fixed vs Variable';

  @override
  String get monthlyBudgetsTitle => 'Monthly Budgets (Variable)';

  @override
  String get categoriesBreakdown => 'Spending by Category';

  @override
  String get topMerchantsTitle => 'Top Merchants';

  @override
  String get netWorthTrendTitle => 'Total Net Worth Trend';

  @override
  String get noDataThisMonth => 'No data for this month';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get sectionAccounts => 'Accounts & Cards';

  @override
  String get sectionBankSync => 'Android Bank Notifications';

  @override
  String get sectionCategories => 'Categories & Budgets';

  @override
  String get sectionAppearance => 'Appearance, Language, Privacy & Reminders';

  @override
  String get sectionSyncBackup => 'Local Wi-Fi Sync & Offline Backup';

  @override
  String get sectionData => 'Data & Demo';

  @override
  String get appThemeLabel => 'App theme';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSystemSubtitle => 'Follows device language';

  @override
  String get currencyLabel => 'Currency';

  @override
  String get currencySubtitle => 'Display only, no exchange conversion';

  @override
  String get discreetModeTitle => 'Discreet mode';

  @override
  String discreetModeSubtitle(Object symbol) {
    return 'Hide $symbol amounts across the app';
  }

  @override
  String get reminderTimeTitle => 'Reminder notification time';

  @override
  String reminderTimeSubtitle(Object time) {
    return 'Fixed and planned bills at $time';
  }

  @override
  String get sendTestNotification => 'Send test reminder notification';

  @override
  String get testNotificationSent => 'Test notification sent!';

  @override
  String get addAccountCard => 'Add account / card';

  @override
  String get transferBetweenAccountsItem => 'Transfer between accounts';

  @override
  String get manageCategoriesTitle => 'Manage categories & variable budgets';

  @override
  String get wifiSyncTitle => 'Sync via Local Wi-Fi (iOS / Android ↔ Linux)';

  @override
  String get wifiSyncSubtitle =>
      'Connect phone & PC on the same Wi-Fi with a 6-digit PIN (zero cloud)';

  @override
  String get exportBackupJson => 'Export Full Backup (JSON)';

  @override
  String get restoreBackupJson => 'Restore Backup (JSON)';

  @override
  String get exportCsv => 'Export Transactions (CSV)';

  @override
  String get loadDemoData => 'Load demo data';

  @override
  String get resetAllData => 'Reset all data';

  @override
  String get listenerDisconnectedWarning => 'Notification service disconnected';

  @override
  String get reconnectBtn => 'Reconnect';

  @override
  String get autostartBatteryBtn => 'Autostart / Battery';

  @override
  String get inboxTitle => 'Bank Notifications to Confirm';

  @override
  String get inboxSubtitle =>
      'Confirming teaches the app to auto-log them next time';

  @override
  String get inboxAllSynced => 'All caught up!';

  @override
  String get inboxEmpty => 'No pending bank notifications.';

  @override
  String get merchantTitleField => 'Merchant / Title';

  @override
  String get rememberMerchantCheckbox =>
      'Remember merchant (auto-save next time)';

  @override
  String get wifiSyncScreenTitle => 'Local Wi-Fi Sync';

  @override
  String get hostModeTab => 'Host (Receive)';

  @override
  String get clientModeTab => 'Client (Connect)';

  @override
  String get startServerBtn => 'Start Sync Server';

  @override
  String get stopServerBtn => 'Stop Server';

  @override
  String get syncNowBtn => 'Sync Now';

  @override
  String get editBalanceTitle => 'Adjust Balance';

  @override
  String get realBalanceToday => 'Actual Balance Today';

  @override
  String get initialBalanceLabel => 'Initial Balance';
}

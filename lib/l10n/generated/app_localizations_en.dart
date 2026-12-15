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
  String get sectionSyncBackup => 'Offline Backup & Data';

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
  String get rememberMerchantCheckbox =>
      'Remember category and name for this merchant';

  @override
  String get rememberMerchantEditSubtitle =>
      'Updates all past and future expenses with the same name';

  @override
  String get editBalanceTitle => 'Adjust Balance';

  @override
  String get realBalanceToday => 'Actual Balance Today';

  @override
  String get initialBalanceLabel => 'Initial Balance';

  @override
  String get catHomeRent => 'Home & Rent';

  @override
  String get catUtilitiesBills => 'Utilities & Bills';

  @override
  String get catGroceriesFood => 'Groceries & Food';

  @override
  String get catDiningBars => 'Dining & Bars';

  @override
  String get catTransportCar => 'Transport & Car';

  @override
  String get catSubscriptionsTech => 'Subscriptions & Tech';

  @override
  String get catHealthSport => 'Health & Fitness';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catSalaryIncome => 'Salary & Income';

  @override
  String get catRefundsBonus => 'Refunds & Bonus';

  @override
  String get catSavingsTransfer => 'Savings Transfer';

  @override
  String get catOther => 'Other';

  @override
  String get defaultMainAccountName => 'Main Account';

  @override
  String get dailyAvgLabel => 'Daily avg';

  @override
  String get dailyExpensesSubtitle => 'Daily expenses';

  @override
  String fixedAmountPct(Object amount, Object pct) {
    return 'Fixed: $amount ($pct%)';
  }

  @override
  String variableAmountPct(Object amount, Object pct) {
    return 'Variable: $amount ($pct%)';
  }

  @override
  String get budgetEmptyHint =>
      'Set a monthly budget for variable categories (e.g. Dining, Shopping, Leisure) and get a visual alert on Home at 80%.';

  @override
  String budgetOverBy(Object amount) {
    return 'Over by $amount';
  }

  @override
  String budgetRemaining(Object amount) {
    return 'Remaining: $amount';
  }

  @override
  String get noExpensesThisMonth => 'No expenses recorded this month';

  @override
  String categoryStatDetails(Object pct, Object dailyAvg, Object monthlyAvg) {
    return '$pct% • Avg $dailyAvg/day • 6M avg $monthlyAvg/mo';
  }

  @override
  String get topMerchantsOfMonthTitle => 'Top Merchants of the Month';

  @override
  String get noMerchantsThisMonth => 'No merchants this month';

  @override
  String merchantTxCountSingle(Object category) {
    return '1 transaction • $category';
  }

  @override
  String merchantTxCountPlural(Object count, Object category) {
    return '$count transactions • $category';
  }

  @override
  String get allAccountsPlusSavings => 'All accounts + Savings Pots';

  @override
  String get mainAccountPlusSavings => 'Main account + Savings Pots';

  @override
  String get manageBudgetsSheetTitle => 'Monthly Budgets by Category';

  @override
  String get manageBudgetsSheetSubtitle =>
      'Counts only variable expenses for the month (excluding fixed bills and transfers).';

  @override
  String budgetLimitPerMonth(Object amount) {
    return 'Limit: $amount / month';
  }

  @override
  String get noBudgetSet => 'No budget set';

  @override
  String budgetDialogTitle(Object category) {
    return '$category Budget';
  }

  @override
  String budgetDialogDescription(Object category) {
    return 'Set the monthly cap for variable expenses in \"$category\". Leave empty to remove the budget.';
  }

  @override
  String monthlyBudgetField(Object symbol) {
    return 'Monthly budget ($symbol)';
  }

  @override
  String get budgetHintExample => 'e.g. 250.00';

  @override
  String get removeBtn => 'Remove';

  @override
  String get vsPrevMonthEmpty => 'vs prev. month —';

  @override
  String get noDataShort => 'No data';

  @override
  String cashFlowBarSemantics(Object month, Object income, Object expenses) {
    return '$month: Income $income, Expenses $expenses';
  }

  @override
  String get totalExpensesLabel => 'Total Expenses';

  @override
  String get insufficientData => 'Insufficient data';

  @override
  String netWorthRangeSemantics(Object start, Object end) {
    return 'Net worth from $start to $end';
  }

  @override
  String get dueSoonCountSingle => '1 expense due in the next few days';

  @override
  String dueSoonCountPlural(Object count) {
    return '$count expenses due in the next few days';
  }

  @override
  String remainingInstallmentsLabel(Object count, Object unit, Object amount) {
    return 'Remaining: $count $unit ($amount)';
  }

  @override
  String completedPlanSummary(
    Object paid,
    Object total,
    Object unit,
    Object amount,
  ) {
    return 'Completed ($paid/$total $unit • Total $amount)';
  }

  @override
  String get reserveAllTooltipOn =>
      'Reserving all remaining installments (tap to deduct only this month)';

  @override
  String get reserveAllTooltipOff =>
      'Deducting only this month (tap to reserve all remaining installments)';

  @override
  String get installmentExpenseNameLabel => 'Installment plan name *';

  @override
  String get fixedExpenseNameLabel => 'Fixed expense name *';

  @override
  String get installmentExpenseNameHint => 'e.g. PayPal Pay in 3, Car Loan';

  @override
  String get periodicExpenseNameHint => 'e.g. Car Tax, Insurance, Annual Fee';

  @override
  String get monthlyExpenseNameHint => 'e.g. Rent, Gym, Netflix';

  @override
  String planTotalSummary(Object total, Object count, Object single) {
    return 'Plan total: $total ($count × $single)';
  }

  @override
  String alreadyLoggedInAppCount(Object count) {
    return 'Already logged in app: $count';
  }

  @override
  String get reserveAllSubtitleOn =>
      'Immediately deducts the entire remaining balance from Spendable (ideal for 3–6 installments)';

  @override
  String get reserveAllSubtitleOff =>
      'Deducts only the current month\'s installment (ideal for long loans)';

  @override
  String get bankKeywordDedupHint => 'e.g. netflix, klarna, paypal, rent';

  @override
  String get decreaseTooltip => 'Decrease';

  @override
  String get increaseTooltip => 'Increase';

  @override
  String csvAllDuplicatesSnack(Object count) {
    return 'All $count transactions are already imported!';
  }

  @override
  String get csvNoValidRowsSnack =>
      'No valid transactions found in the CSV file.';

  @override
  String csvConfirmContent(Object newCount, Object duplicates, Object skipped) {
    return 'Found $newCount new transactions to import.\nDuplicates skipped: $duplicates\nInvalid rows skipped: $skipped';
  }

  @override
  String csvImportedSuccessSnack(Object count) {
    return '$count transactions imported successfully!';
  }

  @override
  String accountTransferInfoDialog(Object date) {
    return 'Account transfer on $date.\nIf you delete it, both account balances will be updated automatically.';
  }

  @override
  String savingsTransferInfoDialog(Object date) {
    return 'Savings pot transfer on $date.\nIf you delete it, the savings pot balance will be restored automatically.';
  }

  @override
  String get savingsHeroHint =>
      'Each deposit moves money from your account to the savings pot without counting as an expense in analytics.';

  @override
  String get noSavingsSubtitle =>
      'Create separate savings pots (e.g. Emergency Fund, Travel, House) and move funds in one tap.';

  @override
  String goalAmountLabel(Object amount) {
    return 'Goal: $amount';
  }

  @override
  String percentReachedLabel(Object pct) {
    return '$pct% reached';
  }

  @override
  String depositToPotTitle(Object pot) {
    return 'Deposit to $pot';
  }

  @override
  String withdrawFromPotTitle(Object pot) {
    return 'Withdraw from $pot';
  }

  @override
  String depositTransferDesc(Object account, Object pot) {
    return 'Money will be moved from $account to $pot.';
  }

  @override
  String withdrawTransferDesc(Object pot, Object account) {
    return 'Money will be moved back from $pot to $account.';
  }

  @override
  String get editPotTitle => 'Edit Savings Pot';

  @override
  String get nameRequiredLabel => 'Name *';

  @override
  String get potNameHint => 'e.g. Emergency Fund, Savings Account';

  @override
  String currentBalanceWithSymbol(Object symbol) {
    return 'Current balance ($symbol)';
  }

  @override
  String optionalGoalWithSymbol(Object symbol) {
    return 'Optional goal ($symbol)';
  }

  @override
  String get leaveEmptyIfNotNeeded => 'Leave empty if not needed';

  @override
  String get iconLabel => 'Icon';

  @override
  String get colorLabel => 'Color';

  @override
  String get deletePotTitle => 'Delete savings pot';

  @override
  String deletePotConfirm(Object name) {
    return 'Delete \"$name\"?';
  }

  @override
  String singleInstallmentAmountWithSymbol(Object symbol) {
    return 'Single installment amount ($symbol)';
  }

  @override
  String get transferExplanation =>
      'A transfer moves funds between your accounts without affecting expenses, income, or budgets.';

  @override
  String get expenseTitleHint => 'e.g. Supermarket, Rent, PayPal 3x';

  @override
  String get incomeTitleHint => 'e.g. Salary, Refund';

  @override
  String get enterTitleError => 'Enter a title';

  @override
  String get fixedSwitchEditSubtitle => 'Mark as fixed expense';

  @override
  String get fixedSwitchNewSubtitle =>
      'Recurring periodically or split into N installments';

  @override
  String get futureReminderTitle => 'Future expense reminder';

  @override
  String get futureReminderDisabledSubtitle =>
      'No alert before the chosen date';

  @override
  String futureReminderScheduledSubtitle(Object date, Object time) {
    return 'Notification on $date at $time + Home alert';
  }

  @override
  String get futureReminderHomeOnlySubtitle => 'Alert shown on Home screen';

  @override
  String get reminderLeadTimeShort => 'Reminder lead time';

  @override
  String get totalInstallmentsShort => 'Total installments';

  @override
  String installmentTotalClosedSummary(
    Object total,
    Object count,
    Object unit,
    Object single,
  ) {
    return 'Total: $total ($count $unit of $single). Closes automatically after the last installment.';
  }

  @override
  String get installmentDurationSummarySingle =>
      'Lasts 1 month and closes automatically when finished.';

  @override
  String installmentDurationSummaryPlural(Object count) {
    return 'Lasts $count months and closes automatically when finished.';
  }

  @override
  String get reserveAllShortSubtitleOn =>
      'Immediately reserves all remaining installments on Spendable Balance';

  @override
  String get reserveAllShortSubtitleOff =>
      'Deducts only the current month\'s installment';

  @override
  String repeatsPeriodicSummary(Object unit, Object date) {
    return 'Repeats $unit ($date)';
  }

  @override
  String repeatsMonthlyDaySummary(Object day) {
    return 'Repeats every month on day $day until disabled.';
  }

  @override
  String get alreadyPaidSubtitleYes =>
      'Logs the payment on your account immediately';

  @override
  String get alreadyPaidSubtitleNo =>
      'Keeps it pending in the Fixed tab for this month';

  @override
  String get realBalanceHelper =>
      'Enter the actual balance you see today on this card/account:';

  @override
  String get initialBalanceHelper =>
      'Historical starting balance before recorded transactions:';

  @override
  String get newAccountDialogTitle => 'New Account / Card';

  @override
  String get editAccountDialogTitle => 'Edit Account';

  @override
  String get accountNameRequiredLabel => 'Account name *';

  @override
  String get accountNameHint => 'e.g. Revolut, Checking, Credit Card, Cash';

  @override
  String realBalanceTodayWithSymbol(Object symbol) {
    return 'Actual balance today ($symbol)';
  }

  @override
  String get defaultAccountTitle => 'Default account';

  @override
  String get defaultAccountSubtitle =>
      'Used by default for bank notifications and new expenses';

  @override
  String get deleteAccountTitle => 'Delete account';

  @override
  String deleteAccountConfirm(Object name) {
    return 'Delete \"$name\"?\nLinked transactions and fixed bills will be moved to the default account.';
  }

  @override
  String get transferDialogDesc =>
      'Move money between two accounts without counting it as an expense or income in analytics.';

  @override
  String get transferBtn => 'Transfer';

  @override
  String currentBalanceColon(Object amount) {
    return 'Current balance: $amount';
  }

  @override
  String get setBalanceTooltip => 'Set balance';

  @override
  String get addAccountSubtitle =>
      'Manage multiple bank accounts, cards, or cash';

  @override
  String get transferAccountsSubtitle =>
      'Move funds between accounts without counting them as expenses';

  @override
  String get sectionApplePay => 'Apple Pay Automation & Rules';

  @override
  String get applePayAutomationTitle => 'Apple Pay Automation (Shortcuts)';

  @override
  String get applePayAutomationSubtitle =>
      'Automatically log every Apple Pay payment in the background, 100% offline (iOS 16+)';

  @override
  String get learnedMerchantRulesTitle => 'Learned merchant rules';

  @override
  String learnedRulesApplePaySubtitle(Object count) {
    return '$count rules used for Apple Pay and CSV import';
  }

  @override
  String learnedRulesAutoSubtitle(Object count) {
    return '$count rules used to categorize notifications & CSV';
  }

  @override
  String get sectionBankSyncFull => 'Bank Notification Sync (Universal)';

  @override
  String get bankPermissionNotGrantedTitle =>
      'Bank notification permission not enabled';

  @override
  String get bankPermissionGrantedTitle => 'Android notification access active';

  @override
  String get bankPermissionNotGrantedSubtitle =>
      'Tap to enable BankTracker in Android settings.';

  @override
  String get bankPermissionGrantedSubtitle =>
      'BankTracker listens locally to notifications from selected apps.';

  @override
  String get bankListenerDisconnectedSubtitle =>
      'Permission is granted, but Android/MIUI disconnected the service. Tap Reconnect and enable Autostart.';

  @override
  String get enableBtn => 'Enable';

  @override
  String get autostartBatterySubtitle =>
      'On Xiaomi/MIUI enable Autostart and set Battery Saver to \"No restrictions\"';

  @override
  String get publicEditionTitle => 'Public Edition';

  @override
  String get publicEditionSubtitle =>
      'This edition does not require sensitive notification-reading permission (so it installs without Play Protect warnings). You can use CSV Import, JSON Backup, and the Parser Simulator.';

  @override
  String get autoCaptureBankNotifTitle => 'Auto-capture bank notifications';

  @override
  String get autoCaptureBankNotifSubtitle =>
      'Recognizes both payments (expenses) and transfers/deposits (income) from any bank or wallet';

  @override
  String get monitoredAppsTitle => 'Monitored bank & wallet apps';

  @override
  String monitoredAppsSubtitle(Object count) {
    return '$count apps selected (Revolut, N26, PayPal, Wallet...)';
  }

  @override
  String get simulateNotifTitle => 'Simulate / Test notification parser';

  @override
  String get simulateNotifSubtitle =>
      'Paste a bank notification text to test how it is recognized';

  @override
  String categoriesActiveSubtitle(Object count) {
    return '$count active categories (create, edit, or delete)';
  }

  @override
  String get exportBackupSubtitle =>
      'Save everything to transfer or restore data across Android and iPhone';

  @override
  String backupSavedSnack(Object path) {
    return 'Backup saved: $path';
  }

  @override
  String get restoreBackupSubtitle =>
      'Replaces current data with a BankTracker backup file';

  @override
  String get backupRestoredSnack => 'Backup restored successfully!';

  @override
  String get noValidBackupSelectedSnack => 'No valid backup selected.';

  @override
  String get exportCsvSubtitle => 'Compatible with Excel and LibreOffice Calc';

  @override
  String csvExportedSnack(Object path) {
    return 'CSV exported: $path';
  }

  @override
  String get loadDemoSubtitle =>
      'Populates sample accounts, fixed bills, savings pots, and charts';

  @override
  String get demoDataLoadedSnack => 'Demo data loaded!';

  @override
  String get offlinePrivateFooter => 'BankTracker • 100% Offline & Private';

  @override
  String get applePayGuideTitle => 'Apple Pay Automation (iOS 16+)';

  @override
  String get applePayGuideIntro =>
      'iOS does not allow apps to read bank notifications, but you can automatically log every Apple Pay payment (iPhone & Apple Watch) in 30 seconds using Shortcuts:';

  @override
  String get applePayGuideStep1 =>
      'Open the Shortcuts app on iPhone → Automation tab → tap + → choose Transaction.';

  @override
  String get applePayGuideStep2 =>
      'Select the Apple Wallet cards to monitor, choose Run Immediately, and tap Next.';

  @override
  String get applePayGuideStep3 =>
      'Tap New Blank Automation → search BankTracker → add the Log Apple Pay Expense action.';

  @override
  String get applePayGuideStep4 =>
      'Link the 3 fields to the Transaction input: Amount → Amount, Merchant → Merchant, Card → Card or Pass, then tap Done.';

  @override
  String get applePayGuideHowItWorks =>
      'How it works: every expense is saved immediately and silently in the background. If the card name matches one of your accounts (e.g. Revolut), BankTracker selects that account automatically; editing an expense\'s name or category lets you save a rule for next time.';

  @override
  String get gotItBtn => 'Got it';

  @override
  String get notifSimulatorTitle => 'Bank Notification Simulator';

  @override
  String get notifTitleField => 'Notification title';

  @override
  String get notifBodyField => 'Notification text';

  @override
  String get processNowBtn => 'Process now';

  @override
  String get notifAutoLoggedSnack => 'Recognized and logged automatically!';

  @override
  String get notifNoValidAmountSnack =>
      'No valid amount recognized in the notification.';

  @override
  String get resetAllConfirmTitle => 'Reset all data?';

  @override
  String get resetAllConfirmContent =>
      'All transactions, fixed bills, savings pots, and rules will be permanently deleted. Create a JSON backup first if you want to keep them.';

  @override
  String get resetAllBtn => 'Reset all';

  @override
  String get monitoredAppsPageTitle => 'Monitored Bank Apps';

  @override
  String get searchBankAppHint => 'Search bank, wallet, or app...';

  @override
  String get loadInstalledAppsBtn => 'Load all apps installed on device';

  @override
  String get preconfiguredBanksHeader => 'Preconfigured Banks & Wallets';

  @override
  String get otherInstalledAppsHeader => 'Other installed apps';

  @override
  String get merchantRulesPageTitle => 'Merchant Rules';

  @override
  String get merchantRulesEmptyHint =>
      'When you edit an automatic expense\'s name or category and check \"Remember\", BankTracker saves the merchant here to categorize it automatically next time.';

  @override
  String merchantRuleSubtitle(Object pattern, Object category) {
    return 'Match: \"$pattern\" → $category';
  }

  @override
  String get categoriesPageTitle => 'Categories';

  @override
  String get newCategoryBtn => 'New Category';

  @override
  String get editCategoryTitle => 'Edit Category';

  @override
  String categoryBudgetSubtitle(Object expense, Object amount) {
    return '$expense • Variable budget: $amount/mo';
  }

  @override
  String categoryNoBudgetSubtitle(Object expense) {
    return '$expense • No budget';
  }

  @override
  String get incomeCategorySwitch => 'Income category';

  @override
  String variableMonthlyBudgetField(Object symbol) {
    return 'Monthly variable budget ($symbol, optional)';
  }

  @override
  String get variableBudgetHelper =>
      'Counts variable expenses only (excludes fixed)';

  @override
  String get monthlyBudgetTitle => 'Monthly Spending Budget';

  @override
  String get monthlyBudgetCardTitle => 'Monthly Budget';

  @override
  String get monthlyBudgetRemainingLabel => 'Remaining to spend';

  @override
  String monthlyBudgetOverspentLabel(Object amount) {
    return 'Over budget by $amount';
  }

  @override
  String monthlyBudgetSpentOf(Object spent, Object budget) {
    return 'Spent $spent / $budget';
  }

  @override
  String monthlyBudgetDailyAllowance(Object amount) {
    return '$amount/day';
  }

  @override
  String get monthlyBudgetModeAllTag => 'Incl. fixed';

  @override
  String get monthlyBudgetModeVariableTag => 'Variable only';

  @override
  String get monthlyBudgetNotSetSubtitle =>
      'Not set · Tap to set a monthly spending cap on Home';

  @override
  String monthlyBudgetActiveSubtitle(Object amount, Object mode) {
    return '$amount/month • $mode';
  }

  @override
  String monthlyBudgetAmountField(Object symbol) {
    return 'Max monthly budget ($symbol)';
  }

  @override
  String get monthlyBudgetIncludeFixedTitle => 'Include fixed expenses';

  @override
  String get monthlyBudgetIncludeFixedOnSubtitle =>
      'Counts variable expenses + fixed bills paid this month';

  @override
  String get monthlyBudgetIncludeFixedOffSubtitle =>
      'Counts only variable expenses this month';

  @override
  String get monthlyBudgetAlertsSwitchTitle => 'Threshold alerts (80% & 100%)';

  @override
  String get monthlyBudgetAlertsSwitchSubtitle =>
      'Heads-up notification and in-app alert once per threshold per month';

  @override
  String get monthlyBudgetRemoveBtn => 'Remove';

  @override
  String monthlyBudgetWarningBanner(
    Object pct,
    Object spent,
    Object budget,
    Object remaining,
  ) {
    return 'Monthly budget at $pct%: spent $spent of $budget ($remaining left)';
  }

  @override
  String monthlyBudgetExceededBanner(Object pct, Object overspent) {
    return 'Monthly budget exceeded ($pct%): over by $overspent';
  }

  @override
  String get notifDiagnosticsTitle => 'Notification diagnostics';

  @override
  String get notifDiagnosticsSubtitle =>
      'Recent bank/wallet notifications seen by your phone (local only)';

  @override
  String get notifDiagnosticsEmpty =>
      'No bank or wallet notifications received yet. On Samsung One UI, set Battery to \"Unrestricted\" and check that Notification Access is enabled.';

  @override
  String get notifDiagRedactedBadge => 'Hidden by Android 15';

  @override
  String get notifDiagUnmonitoredBadge => 'Not monitored';

  @override
  String get notifDiagParsedOkBadge => 'Parsed OK';

  @override
  String get notifDiagParserRejectedBadge => 'Ignored by parser';

  @override
  String get notifDiagRedactedHint =>
      'Android 15 / Samsung One UI 7 is hiding sensitive notification text from sideloaded apps. You can unlock it via adb (RECEIVE_SENSITIVE_NOTIFICATIONS) or use Google Wallet / CSV.';

  @override
  String get notifDiagEnableAppBtn => 'Monitor this app';

  @override
  String get promptMissingAmountTitle => 'Prompt when amount is missing';

  @override
  String get promptMissingAmountSubtitle =>
      'Send a quick-reply notification when a payment alert (e.g. PostePay) omits the amount';

  @override
  String get notifDiagAmountlessPromptBadge => 'Missing amount (prompted)';
}

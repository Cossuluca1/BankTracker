// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'BankTracker';

  @override
  String get navHome => 'Start';

  @override
  String get navFixed => 'Fixkosten';

  @override
  String get navTransactions => 'Umsätze';

  @override
  String get navSavings => 'Sparen';

  @override
  String get navAnalytics => 'Analyse';

  @override
  String get tooltipShowAmounts => 'Beträge anzeigen';

  @override
  String get tooltipHideAmounts => 'Beträge ausblenden';

  @override
  String get tooltipSettings => 'Einstellungen';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get save => 'Speichern';

  @override
  String get saveChanges => 'Änderungen speichern';

  @override
  String get delete => 'Löschen';

  @override
  String get close => 'Schließen';

  @override
  String get confirm => 'Bestätigen';

  @override
  String get ignore => 'Ignorieren';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get ok => 'OK';

  @override
  String get today => 'Heute';

  @override
  String get yesterday => 'Gestern';

  @override
  String get all => 'Alle';

  @override
  String get allAccounts => 'Alle Konten';

  @override
  String get system => 'System';

  @override
  String get light => 'Hell';

  @override
  String get dark => 'Dunkel';

  @override
  String get manage => 'Verwalten';

  @override
  String get seeAll => 'Alle anzeigen';

  @override
  String get newLabel => 'Neu';

  @override
  String get defaultBadge => 'Standard';

  @override
  String get notesOptional => 'Notizen (optional)';

  @override
  String get category => 'Kategorie';

  @override
  String get accountCard => 'Konto / Karte';

  @override
  String amountWithSymbol(Object symbol) {
    return 'Betrag ($symbol)';
  }

  @override
  String get enterValidAmount => 'Gültigen Betrag > 0 eingeben';

  @override
  String get enterName => 'Namen eingeben';

  @override
  String get previousMonth => 'Vorheriger Monat';

  @override
  String get nextMonth => 'Nächster Monat';

  @override
  String get newExpense => 'Neue Ausgabe';

  @override
  String get realSpendableBalance => 'Verfügbares Guthaben';

  @override
  String get availableStatus => 'Verfügbar';

  @override
  String get underReserveStatus => 'Unter Reserve';

  @override
  String get monthIncome => 'Monatseinnahmen';

  @override
  String get monthExpenses => 'Monatsausgaben';

  @override
  String get monthSurplus => 'Monatsbilanz';

  @override
  String get transfer => 'Umbuchung';

  @override
  String get newAccount => 'Neues Konto';

  @override
  String get totalNetWorth => 'Gesamtvermögen';

  @override
  String get savingsPotsTitle => 'Spartöpfe';

  @override
  String get dueSoonTitle => 'Bald fällig';

  @override
  String get markPaid => 'Als bezahlt';

  @override
  String get plannedSuffix => 'Geplant';

  @override
  String get monthlyBudgetAlertTitle => 'Monatsbudget-Hinweis';

  @override
  String get budgetExceededShort => 'Überschritten';

  @override
  String get budgetNearLimitShort => 'Fast am Limit';

  @override
  String get upcomingFixedTitle => 'Anstehende Fixkosten';

  @override
  String get noFixedConfiguredHint =>
      'Keine Fixkosten eingerichtet. Im Tab Fixkosten hinzufügen, um dein Guthaben zu schützen.';

  @override
  String get allFixedPaidThisMonth =>
      'Alle Fixkosten für diesen Monat sind bereits bezahlt!';

  @override
  String dueOnDate(Object date) {
    return 'Fällig am $date';
  }

  @override
  String get markPaidNowTooltip => 'Jetzt als bezahlt markieren';

  @override
  String get recentTransactions => 'Letzte Umsätze';

  @override
  String get noTransactionsYet => 'Noch keine Umsätze';

  @override
  String get noTransactionsHint =>
      'Füge deine erste Ausgabe hinzu oder aktiviere die Bankbenachrichtigungen in den Einstellungen.';

  @override
  String spendableNetOnlyPending(Object amount) {
    return 'Abzüglich noch offener Fixkosten diesen Monat ($amount)';
  }

  @override
  String spendableNetPrefix(Object parts) {
    return 'Abzüglich $parts';
  }

  @override
  String spendablePartPending(Object amount) {
    return 'offener Fixkosten ($amount)';
  }

  @override
  String spendablePartInstallments(Object amount) {
    return 'reservierter Raten ($amount)';
  }

  @override
  String spendablePartPeriodic(Object amount) {
    return 'periodischer ≤40T ($amount)';
  }

  @override
  String spendablePartFuture(Object amount) {
    return 'geplanter Ausgaben ≤40T ($amount)';
  }

  @override
  String get fixedAndInstallmentsTitle => 'Fixkosten & Raten';

  @override
  String get newFixed => 'Neue Fixkosten';

  @override
  String get monthlyFixedCommitment => 'Monatliche Fixkosten';

  @override
  String activeCountBadge(Object count) {
    return '$count aktiv';
  }

  @override
  String get dueThisMonthPill => 'Diesen Monat offen';

  @override
  String get periodicReservePill => 'Periodisch ≤40T';

  @override
  String get installmentsAndPeriodicPill => 'Raten + Period.';

  @override
  String get futureInstallmentsReservePill => 'Raten-Reserve';

  @override
  String totalReservedOnSpendable(Object amount) {
    return 'Gesamt reserviert vom Verfügbaren: $amount';
  }

  @override
  String get noFixedEmptyTitle => 'Keine Fixkosten eingerichtet';

  @override
  String get noFixedEmptySubtitle =>
      'Füge wiederkehrende Ausgaben (monatlich bis jährlich) oder Ratenzahlungen hinzu, um dein Guthaben zu schützen.';

  @override
  String upcomingPeriodicSection(Object count) {
    return 'Anstehende periodische Zahlungen ($count)';
  }

  @override
  String completedInstallmentsTitle(Object count) {
    return 'Abgeschlossene Raten ($count)';
  }

  @override
  String get completedInstallmentsSubtitle =>
      'Beendete Ratenpläne — beeinflussen Guthaben nicht mehr';

  @override
  String get freqMonthly => 'Monatlich';

  @override
  String get freqBimonthly => 'Zweimonatlich';

  @override
  String get freqQuarterly => 'Vierteljährlich';

  @override
  String get freqSemiannual => 'Halbjährlich';

  @override
  String get freqAnnual => 'Jährlich';

  @override
  String get unitMonthly => 'pro Monat';

  @override
  String get unitBimonthly => 'alle 2 Monate';

  @override
  String get unitQuarterly => 'alle 3 Monate';

  @override
  String get unitSemiannual => 'alle 6 Monate';

  @override
  String get unitAnnual => 'pro Jahr';

  @override
  String get unitPerMonthInstallment => 'pro Monat';

  @override
  String dayNumber(Object day) {
    return 'Tag $day';
  }

  @override
  String installmentPlanProgress(Object paid, Object total) {
    return 'Ratenplan ($paid/$total bezahlt)';
  }

  @override
  String get recurringMonthlyTitle => 'Monatlich wiederkehrend';

  @override
  String get recurringMonthlySubtitle =>
      'Wiederholt sich monatlich ohne Enddatum';

  @override
  String periodicWithin40Subtitle(Object days) {
    return 'In $days Tagen — bereits reserviert (≤40T)';
  }

  @override
  String periodicFarSubtitle(Object unit) {
    return 'Wiederholt sich $unit • zählt erst ab ≤40T';
  }

  @override
  String periodicDueThisMonthSubtitle(Object unit) {
    return 'Diesen Monat fällig ($unit)';
  }

  @override
  String get switchToInstallments => 'Als Raten';

  @override
  String get paidEarlyTag => 'Vorab bezahlt';

  @override
  String get paidThisMonthTag => 'Diesen Monat bezahlt';

  @override
  String reservedTag(Object date) {
    return 'Reserviert • $date';
  }

  @override
  String expectedOnTag(Object date) {
    return 'Geplant $date';
  }

  @override
  String get autoTag => 'Auto';

  @override
  String get remindSameDayTag => 'Am Fälligkeitstag';

  @override
  String remindDaysBeforeTag(Object days) {
    return 'Hinweis -${days}T';
  }

  @override
  String registerInstallmentBtn(Object next, Object total) {
    return 'Rate $next/$total buchen';
  }

  @override
  String get registerEarlyBtn => 'Vorab buchen';

  @override
  String get registerNowBtn => 'Jetzt buchen';

  @override
  String get deleteFixedTitle => 'Fixkosten löschen';

  @override
  String deleteFixedContent(Object title) {
    return '\"$title\" entfernen?\nBereits gebuchte Umsätze bleiben im Verlauf erhalten.';
  }

  @override
  String get installmentWordSingular => 'Rate';

  @override
  String get installmentWordPlural => 'Raten';

  @override
  String get editFixedTitle => 'Fixkosten bearbeiten';

  @override
  String get newFixedTitle => 'Neue Fixkosten';

  @override
  String get recurringModeLabel => 'Wiederkehrend';

  @override
  String get installmentsModeLabel => 'Raten (N Mon.)';

  @override
  String get frequencyLabel => 'Häufigkeit';

  @override
  String get periodicNoSinkingInfo =>
      'Keine monatliche Rücklage: wird im Fälligkeitsmonat oder ab 40 Tagen vorher reserviert.';

  @override
  String get nextDueDateLabel => 'Nächstes Fälligkeitsdatum';

  @override
  String get monthlyChargeDay => 'Monatlicher Abbuchungstag';

  @override
  String get chargeAccount => 'Belastungskonto';

  @override
  String get totalInstallmentsLabel => 'Gesamtanzahl Raten (Monate)';

  @override
  String get alreadyPaidBeforeToday => 'Vorab bezahlte Raten';

  @override
  String get reserveAllRemainingTitle =>
      'Alle offenen Raten vom Verfügbaren reservieren';

  @override
  String get autoInsertTitle => 'Automatisch bei Fälligkeit buchen';

  @override
  String get autoInsertSubtitle =>
      'Vermeidet Duplikate, falls die Bankbenachrichtigung früher eintrifft';

  @override
  String get reminderNotifTitle => 'Erinnerungsbenachrichtigung';

  @override
  String get reminderAdvanceLabel => 'Vorlaufzeit Erinnerung';

  @override
  String get advSameDay => 'Am selben Tag';

  @override
  String get advOneDay => '1 Tag vorher';

  @override
  String advDaysBefore(Object days) {
    return '$days Tage vorher';
  }

  @override
  String get bankKeywordDedup =>
      'Bank-Stichwort zur Duplikaterkennung (optional)';

  @override
  String get expenseLabel => 'Ausgabe';

  @override
  String get incomeLabel => 'Einnahme';

  @override
  String get editExpenseTitle => 'Ausgabe bearbeiten';

  @override
  String get editIncomeTitle => 'Einnahme bearbeiten';

  @override
  String get newIncomeTitle => 'Neue Einnahme';

  @override
  String get transferBetweenAccountsTitle => 'Umbuchung zwischen Konten';

  @override
  String get fromAccount => 'Von Konto';

  @override
  String get toAccount => 'Auf Konto';

  @override
  String get saveExpenseBtn => 'Ausgabe speichern';

  @override
  String get saveIncomeBtn => 'Einnahme speichern';

  @override
  String get confirmTransferBtn => 'Umbuchung bestätigen';

  @override
  String get fixedExpenseSwitch => 'Fixkosten / Wiederkehrend';

  @override
  String get alreadyPaidThisMonth => 'Diesen Monat bereits bezahlt';

  @override
  String get firstInstallmentAlreadyPaid => '1. Rate bereits bezahlt';

  @override
  String get deleteTransactionTitle => 'Umsatz löschen';

  @override
  String deleteTransactionConfirm(Object title) {
    return '\"$title\" löschen?';
  }

  @override
  String get merchantTitleLabel => 'Titel / Händler *';

  @override
  String get dateLabel => 'Datum';

  @override
  String get searchMerchantHint => 'Händler oder Kategorie suchen...';

  @override
  String get filterExpenses => 'Ausgaben';

  @override
  String get filterVariable => 'Variabel';

  @override
  String get filterFixed => 'Fix';

  @override
  String get filterIncome => 'Einnahmen';

  @override
  String get filterSavings => 'Sparen';

  @override
  String netLabel(Object amount) {
    return 'Netto: $amount';
  }

  @override
  String txCountLabel(Object count) {
    return '$count Umsätze';
  }

  @override
  String get noTxThisMonth => 'Keine Umsätze in diesem Monat';

  @override
  String get importCsvTooltip => 'CSV-Kontoauszug importieren';

  @override
  String get confirmCsvTitle => 'CSV-Import bestätigen';

  @override
  String get importBtn => 'Importieren';

  @override
  String get fixedBadge => 'Fix';

  @override
  String get reminderBadge => 'Erinnerung';

  @override
  String deletedSnack(Object title) {
    return '\"$title\" gelöscht';
  }

  @override
  String get savingsTitle => 'Spartöpfe & Ersparnisse';

  @override
  String get newPotBtn => 'Neuer Spartopf';

  @override
  String get totalSavingsLabel => 'Gesamtersparnisse';

  @override
  String get depositBtn => 'Einzahlen';

  @override
  String get withdrawBtn => 'Abheben';

  @override
  String get noSavingsTitle => 'Noch keine Spartöpfe';

  @override
  String get analyticsTitle => 'Analyse & Statistik';

  @override
  String get incomeVsExpenses => 'Einnahmen vs Ausgaben';

  @override
  String get fixedVsVariable => 'Fix vs Variabel';

  @override
  String get monthlyBudgetsTitle => 'Monatsbudgets (Variabel)';

  @override
  String get categoriesBreakdown => 'Ausgaben nach Kategorie';

  @override
  String get topMerchantsTitle => 'Top Händler';

  @override
  String get netWorthTrendTitle => 'Vermögensentwicklung';

  @override
  String get noDataThisMonth => 'Keine Daten für diesen Monat';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get sectionAccounts => 'Konten & Karten';

  @override
  String get sectionBankSync => 'Android-Bankbenachrichtigungen';

  @override
  String get sectionCategories => 'Kategorien & Budgets';

  @override
  String get sectionAppearance =>
      'Darstellung, Sprache, Datenschutz & Erinnerungen';

  @override
  String get sectionSyncBackup => 'Offline-Backup & Daten';

  @override
  String get sectionData => 'Daten & Demo';

  @override
  String get appThemeLabel => 'App-Design';

  @override
  String get languageLabel => 'Sprache';

  @override
  String get languageSystemSubtitle => 'Folgt der Gerätesprache';

  @override
  String get currencyLabel => 'Währung';

  @override
  String get currencySubtitle => 'Nur Anzeige, keine Währungsumrechnung';

  @override
  String get discreetModeTitle => 'Diskretmodus';

  @override
  String discreetModeSubtitle(Object symbol) {
    return 'Blendet $symbol-Beträge in der ganzen App aus';
  }

  @override
  String get reminderTimeTitle => 'Uhrzeit Erinnerungen';

  @override
  String reminderTimeSubtitle(Object time) {
    return 'Fixe und geplante Ausgaben um $time';
  }

  @override
  String get sendTestNotification => 'Test-Erinnerung senden';

  @override
  String get testNotificationSent => 'Testbenachrichtigung gesendet!';

  @override
  String get addAccountCard => 'Konto / Karte hinzufügen';

  @override
  String get transferBetweenAccountsItem => 'Umbuchung zwischen Konten';

  @override
  String get manageCategoriesTitle => 'Kategorien & Budgets verwalten';

  @override
  String get exportBackupJson => 'Vollständiges Backup exportieren (JSON)';

  @override
  String get restoreBackupJson => 'Backup wiederherstellen (JSON)';

  @override
  String get exportCsv => 'Umsätze exportieren (CSV)';

  @override
  String get loadDemoData => 'Demodaten laden';

  @override
  String get resetAllData => 'Alle Daten zurücksetzen';

  @override
  String get listenerDisconnectedWarning => 'Benachrichtigungsdienst getrennt';

  @override
  String get reconnectBtn => 'Neu verbinden';

  @override
  String get autostartBatteryBtn => 'Autostart / Akku';

  @override
  String get rememberMerchantCheckbox =>
      'Kategorie und Name für diesen Händler merken';

  @override
  String get rememberMerchantEditSubtitle =>
      'Aktualisiert alle vergangenen und künftigen Ausgaben mit demselben Namen';

  @override
  String get editBalanceTitle => 'Saldo anpassen';

  @override
  String get realBalanceToday => 'Aktueller Saldo heute';

  @override
  String get initialBalanceLabel => 'Anfangssaldo';

  @override
  String get catHomeRent => 'Wohnen & Miete';

  @override
  String get catUtilitiesBills => 'Nebenkosten & Strom';

  @override
  String get catGroceriesFood => 'Lebensmittel';

  @override
  String get catDiningBars => 'Restaurants & Bars';

  @override
  String get catTransportCar => 'Transport & Auto';

  @override
  String get catSubscriptionsTech => 'Abos & Technik';

  @override
  String get catHealthSport => 'Gesundheit & Sport';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catSalaryIncome => 'Gehalt & Einkommen';

  @override
  String get catRefundsBonus => 'Erstattungen & Boni';

  @override
  String get catSavingsTransfer => 'Sparübertrag';

  @override
  String get catOther => 'Sonstiges';

  @override
  String get defaultMainAccountName => 'Hauptkonto';

  @override
  String get dailyAvgLabel => 'Ø / Tag';

  @override
  String get dailyExpensesSubtitle => 'Tägliche Ausgaben';

  @override
  String fixedAmountPct(Object amount, Object pct) {
    return 'Fix: $amount ($pct%)';
  }

  @override
  String variableAmountPct(Object amount, Object pct) {
    return 'Variabel: $amount ($pct%)';
  }

  @override
  String get budgetEmptyHint =>
      'Lege ein Monatsbudget für variable Kategorien fest (z. B. Restaurants, Shopping) und erhalte ab 80 % einen Hinweis auf dem Startbildschirm.';

  @override
  String budgetOverBy(Object amount) {
    return 'Überschritten um $amount';
  }

  @override
  String budgetRemaining(Object amount) {
    return 'Verbleibend: $amount';
  }

  @override
  String get noExpensesThisMonth => 'Keine Ausgaben in diesem Monat';

  @override
  String categoryStatDetails(Object pct, Object dailyAvg, Object monthlyAvg) {
    return '$pct% • Ø $dailyAvg/Tag • 6M-Ø $monthlyAvg/Mon.';
  }

  @override
  String get topMerchantsOfMonthTitle => 'Top Händler des Monats';

  @override
  String get noMerchantsThisMonth => 'Keine Händler in diesem Monat';

  @override
  String merchantTxCountSingle(Object category) {
    return '1 Umsatz • $category';
  }

  @override
  String merchantTxCountPlural(Object count, Object category) {
    return '$count Umsätze • $category';
  }

  @override
  String get allAccountsPlusSavings => 'Alle Konten + Spartöpfe';

  @override
  String get mainAccountPlusSavings => 'Hauptkonto + Spartöpfe';

  @override
  String get manageBudgetsSheetTitle => 'Monatsbudgets pro Kategorie';

  @override
  String get manageBudgetsSheetSubtitle =>
      'Zählt nur variable Ausgaben des Monats (ohne Fixkosten und Umbuchungen).';

  @override
  String budgetLimitPerMonth(Object amount) {
    return 'Limit: $amount / Monat';
  }

  @override
  String get noBudgetSet => 'Kein Budget festgelegt';

  @override
  String budgetDialogTitle(Object category) {
    return 'Budget $category';
  }

  @override
  String budgetDialogDescription(Object category) {
    return 'Lege das monatliche Limit für variable Ausgaben in \"$category\" fest. Leer lassen zum Entfernen.';
  }

  @override
  String monthlyBudgetField(Object symbol) {
    return 'Monatsbudget ($symbol)';
  }

  @override
  String get budgetHintExample => 'z. B. 250.00';

  @override
  String get removeBtn => 'Entfernen';

  @override
  String get vsPrevMonthEmpty => 'vs Vormonat —';

  @override
  String get noDataShort => 'Keine Daten';

  @override
  String cashFlowBarSemantics(Object month, Object income, Object expenses) {
    return '$month: Einnahmen $income, Ausgaben $expenses';
  }

  @override
  String get totalExpensesLabel => 'Ausgaben gesamt';

  @override
  String get insufficientData => 'Unzureichende Daten';

  @override
  String netWorthRangeSemantics(Object start, Object end) {
    return 'Vermögen von $start bis $end';
  }

  @override
  String get dueSoonCountSingle => '1 Ausgabe in den nächsten Tagen fällig';

  @override
  String dueSoonCountPlural(Object count) {
    return '$count Ausgaben in den nächsten Tagen fällig';
  }

  @override
  String remainingInstallmentsLabel(Object count, Object unit, Object amount) {
    return 'Verbleibend: $count $unit ($amount)';
  }

  @override
  String completedPlanSummary(
    Object paid,
    Object total,
    Object unit,
    Object amount,
  ) {
    return 'Abgeschlossen ($paid/$total $unit • Gesamt $amount)';
  }

  @override
  String get reserveAllTooltipOn =>
      'Reserviert alle offenen Raten (tippen, um nur diesen Monat abzuziehen)';

  @override
  String get reserveAllTooltipOff =>
      'Zieht nur diesen Monat ab (tippen, um alle offenen Raten zu reservieren)';

  @override
  String get installmentExpenseNameLabel => 'Name der Ratenzahlung *';

  @override
  String get fixedExpenseNameLabel => 'Name der Fixkosten *';

  @override
  String get installmentExpenseNameHint =>
      'z. B. PayPal Ratenzahlung, Autokredit';

  @override
  String get periodicExpenseNameHint => 'z. B. Kfz-Steuer, Versicherung, Strom';

  @override
  String get monthlyExpenseNameHint => 'z. B. Miete, Fitnessstudio, Netflix';

  @override
  String planTotalSummary(Object total, Object count, Object single) {
    return 'Gesamtbetrag: $total ($count × $single)';
  }

  @override
  String alreadyLoggedInAppCount(Object count) {
    return 'Bereits in der App gebucht: $count';
  }

  @override
  String get reserveAllSubtitleOn =>
      'Zieht sofort den gesamten Restbetrag vom Verfügbaren ab (ideal für 3–6 Raten)';

  @override
  String get reserveAllSubtitleOff =>
      'Zieht nur die Rate des aktuellen Monats ab (ideal für lange Kredite)';

  @override
  String get bankKeywordDedupHint => 'z. B. netflix, klarna, paypal, miete';

  @override
  String get decreaseTooltip => 'Verringern';

  @override
  String get increaseTooltip => 'Erhöhen';

  @override
  String csvAllDuplicatesSnack(Object count) {
    return 'Alle $count Umsätze wurden bereits importiert!';
  }

  @override
  String get csvNoValidRowsSnack =>
      'Keine gültigen Umsätze in der CSV-Datei gefunden.';

  @override
  String csvConfirmContent(Object newCount, Object duplicates, Object skipped) {
    return '$newCount neue Umsätze zum Importieren gefunden.\nÜbersprungene Duplikate: $duplicates\nIgnorierte Zeilen: $skipped';
  }

  @override
  String csvImportedSuccessSnack(Object count) {
    return '$count Umsätze erfolgreich importiert!';
  }

  @override
  String accountTransferInfoDialog(Object date) {
    return 'Umbuchung zwischen Konten vom $date.\nBeim Löschen werden beide Kontostände automatisch aktualisiert.';
  }

  @override
  String savingsTransferInfoDialog(Object date) {
    return 'Spartopf-Übertrag vom $date.\nBeim Löschen wird der Stand des Spartopfs automatisch wiederhergestellt.';
  }

  @override
  String get savingsHeroHint =>
      'Jede Einzahlung verschiebt Geld vom Konto in den Spartopf, ohne als Ausgabe in der Analyse zu zählen.';

  @override
  String get noSavingsSubtitle =>
      'Erstelle getrennte Spartöpfe (z. B. Notgroschen, Urlaub) und verschiebe Geld mit einem Tipp.';

  @override
  String goalAmountLabel(Object amount) {
    return 'Ziel: $amount';
  }

  @override
  String percentReachedLabel(Object pct) {
    return '$pct% erreicht';
  }

  @override
  String depositToPotTitle(Object pot) {
    return 'Einzahlen in $pot';
  }

  @override
  String withdrawFromPotTitle(Object pot) {
    return 'Abheben von $pot';
  }

  @override
  String depositTransferDesc(Object account, Object pot) {
    return 'Das Geld wird von $account nach $pot verschoben.';
  }

  @override
  String withdrawTransferDesc(Object pot, Object account) {
    return 'Das Geld wird von $pot zurück auf $account verschoben.';
  }

  @override
  String get editPotTitle => 'Spartopf bearbeiten';

  @override
  String get nameRequiredLabel => 'Name *';

  @override
  String get potNameHint => 'z. B. Notgroschen, Tagesgeld';

  @override
  String currentBalanceWithSymbol(Object symbol) {
    return 'Aktueller Saldo ($symbol)';
  }

  @override
  String optionalGoalWithSymbol(Object symbol) {
    return 'Optionales Ziel ($symbol)';
  }

  @override
  String get leaveEmptyIfNotNeeded => 'Leer lassen, falls nicht benötigt';

  @override
  String get iconLabel => 'Symbol';

  @override
  String get colorLabel => 'Farbe';

  @override
  String get deletePotTitle => 'Spartopf löschen';

  @override
  String deletePotConfirm(Object name) {
    return '\"$name\" löschen?';
  }

  @override
  String singleInstallmentAmountWithSymbol(Object symbol) {
    return 'Betrag pro Rate ($symbol)';
  }

  @override
  String get transferExplanation =>
      'Eine Umbuchung verschiebt Geld zwischen deinen Konten, ohne Ausgaben, Einnahmen oder Budgets zu verändern.';

  @override
  String get expenseTitleHint => 'z. B. Supermarkt, Miete, PayPal 3 Raten';

  @override
  String get incomeTitleHint => 'z. B. Gehalt, Erstattung';

  @override
  String get enterTitleError => 'Titel eingeben';

  @override
  String get fixedSwitchEditSubtitle => 'Als Fixkosten markieren';

  @override
  String get fixedSwitchNewSubtitle =>
      'Wiederkehrend oder auf N Raten aufgeteilt';

  @override
  String get futureReminderTitle => 'Erinnerung für geplante Ausgabe';

  @override
  String get futureReminderDisabledSubtitle =>
      'Keine Erinnerung vor dem gewählten Datum';

  @override
  String futureReminderScheduledSubtitle(Object date, Object time) {
    return 'Benachrichtigung am $date um $time + Hinweis auf Start';
  }

  @override
  String get futureReminderHomeOnlySubtitle =>
      'Hinweis sichtbar auf dem Startbildschirm';

  @override
  String get reminderLeadTimeShort => 'Vorlaufzeit';

  @override
  String get totalInstallmentsShort => 'Gesamtanzahl Raten';

  @override
  String installmentTotalClosedSummary(
    Object total,
    Object count,
    Object unit,
    Object single,
  ) {
    return 'Gesamt: $total ($count $unit à $single). Endet automatisch nach der letzten Rate.';
  }

  @override
  String get installmentDurationSummarySingle =>
      'Dauert genau 1 Monat und endet automatisch.';

  @override
  String installmentDurationSummaryPlural(Object count) {
    return 'Dauert genau $count Monate und endet automatisch.';
  }

  @override
  String get reserveAllShortSubtitleOn =>
      'Reserviert sofort alle offenen Raten vom verfügbaren Guthaben';

  @override
  String get reserveAllShortSubtitleOff =>
      'Zieht nur die Rate des aktuellen Monats ab';

  @override
  String repeatsPeriodicSummary(Object unit, Object date) {
    return 'Wiederholt sich $unit ($date)';
  }

  @override
  String repeatsMonthlyDaySummary(Object day) {
    return 'Wiederholt sich jeden Monat am Tag $day bis zur Deaktivierung.';
  }

  @override
  String get alreadyPaidSubtitleYes => 'Bucht die Zahlung sofort auf dem Konto';

  @override
  String get alreadyPaidSubtitleNo =>
      'Hält sie für diesen Monat im Tab Fixkosten offen';

  @override
  String get realBalanceHelper =>
      'Gib den tatsächlichen Stand ein, den du heute auf dieser Karte/diesem Konto siehst:';

  @override
  String get initialBalanceHelper =>
      'Historischer Anfangssaldo vor den erfassten Umsätzen:';

  @override
  String get newAccountDialogTitle => 'Neues Konto / Karte';

  @override
  String get editAccountDialogTitle => 'Konto bearbeiten';

  @override
  String get accountNameRequiredLabel => 'Kontoname *';

  @override
  String get accountNameHint => 'z. B. Girokonto, Revolut, Karte, Bargeld';

  @override
  String realBalanceTodayWithSymbol(Object symbol) {
    return 'Aktueller Saldo heute ($symbol)';
  }

  @override
  String get defaultAccountTitle => 'Standardkonto';

  @override
  String get defaultAccountSubtitle =>
      'Standardmäßig für Bankbenachrichtigungen und neue Ausgaben genutzt';

  @override
  String get deleteAccountTitle => 'Konto löschen';

  @override
  String deleteAccountConfirm(Object name) {
    return '\"$name\" löschen?\nVerknüpfte Umsätze und Fixkosten werden auf das Standardkonto verschoben.';
  }

  @override
  String get transferDialogDesc =>
      'Verschiebe Geld zwischen zwei Konten, ohne es in der Analyse als Ausgabe oder Einnahme zu zählen.';

  @override
  String get transferBtn => 'Umbuchen';

  @override
  String currentBalanceColon(Object amount) {
    return 'Aktueller Saldo: $amount';
  }

  @override
  String get setBalanceTooltip => 'Saldo festlegen';

  @override
  String get addAccountSubtitle =>
      'Verwalte mehrere Bankkonten, Karten oder Bargeld';

  @override
  String get transferAccountsSubtitle =>
      'Verschiebe Geld zwischen Konten, ohne es als Ausgabe zu zählen';

  @override
  String get sectionApplePay => 'Apple Pay Automation & Regeln';

  @override
  String get applePayAutomationTitle => 'Apple Pay Automation (Kurzbefehle)';

  @override
  String get applePayAutomationSubtitle =>
      'Erfasst jede Apple Pay-Zahlung automatisch im Hintergrund, 100 % offline (iOS 16+)';

  @override
  String get learnedMerchantRulesTitle => 'Gelernte Händlerregeln';

  @override
  String learnedRulesApplePaySubtitle(Object count) {
    return '$count Regeln für Apple Pay und CSV-Import';
  }

  @override
  String learnedRulesAutoSubtitle(Object count) {
    return '$count Regeln zum Kategorisieren von Benachrichtigungen & CSV';
  }

  @override
  String get sectionBankSyncFull =>
      'Bankbenachrichtigungen synchronisieren (Universal)';

  @override
  String get bankPermissionNotGrantedTitle =>
      'Berechtigung für Bankbenachrichtigungen inaktiv';

  @override
  String get bankPermissionGrantedTitle =>
      'Android-Benachrichtigungszugriff aktiv';

  @override
  String get bankPermissionNotGrantedSubtitle =>
      'Tippen, um BankTracker in den Android-Einstellungen zu aktivieren.';

  @override
  String get bankPermissionGrantedSubtitle =>
      'BankTracker liest lokal die Benachrichtigungen der ausgewählten Apps.';

  @override
  String get bankListenerDisconnectedSubtitle =>
      'Berechtigung aktiv, aber Android/MIUI hat den Dienst getrennt. Tippe auf Neu verbinden und aktiviere Autostart.';

  @override
  String get enableBtn => 'Aktivieren';

  @override
  String get autostartBatterySubtitle =>
      'Auf Xiaomi/MIUI Autostart aktivieren und Energiesparmodus auf \"Keine Beschränkungen\" stellen';

  @override
  String get publicEditionTitle => 'Öffentliche Edition';

  @override
  String get publicEditionSubtitle =>
      'Diese Edition benötigt keine sensible Benachrichtigungs-Berechtigung. Du kannst CSV-Import, JSON-Backup und den Simulator nutzen.';

  @override
  String get autoCaptureBankNotifTitle =>
      'Bankbenachrichtigungen automatisch erfassen';

  @override
  String get autoCaptureBankNotifSubtitle =>
      'Erkennt sowohl Zahlungen (Ausgaben) als auch Gutschriften/Überweisungen (Einnahmen)';

  @override
  String get monitoredAppsTitle => 'Überwachte Bank- & Wallet-Apps';

  @override
  String monitoredAppsSubtitle(Object count) {
    return '$count Apps ausgewählt (Revolut, N26, PayPal, Wallet...)';
  }

  @override
  String get simulateNotifTitle =>
      'Benachrichtigungs-Parser simulieren / testen';

  @override
  String get simulateNotifSubtitle =>
      'Füge einen Bankbenachrichtigungs-Text ein, um die Erkennung zu testen';

  @override
  String categoriesActiveSubtitle(Object count) {
    return '$count aktive Kategorien (erstellen, bearbeiten oder löschen)';
  }

  @override
  String get exportBackupSubtitle =>
      'Speichere alles, um Daten auf Android und iPhone zu übertragen oder wiederherzustellen';

  @override
  String backupSavedSnack(Object path) {
    return 'Backup gespeichert: $path';
  }

  @override
  String get restoreBackupSubtitle =>
      'Ersetzt aktuelle Daten durch eine BankTracker-Backup-Datei';

  @override
  String get backupRestoredSnack => 'Backup erfolgreich wiederhergestellt!';

  @override
  String get noValidBackupSelectedSnack => 'Kein gültiges Backup ausgewählt.';

  @override
  String get exportCsvSubtitle => 'Kompatibel mit Excel und LibreOffice Calc';

  @override
  String csvExportedSnack(Object path) {
    return 'CSV exportiert: $path';
  }

  @override
  String get loadDemoSubtitle =>
      'Füllt Beispielkonten, Fixkosten, Spartöpfe und Diagramme';

  @override
  String get demoDataLoadedSnack => 'Demodaten geladen!';

  @override
  String get offlinePrivateFooter => 'BankTracker • 100 % Offline & Privat';

  @override
  String get applePayGuideTitle => 'Apple Pay Automation (iOS 16+)';

  @override
  String get applePayGuideIntro =>
      'iOS erlaubt Apps keinen Zugriff auf Bankbenachrichtigungen, aber du kannst jede Apple Pay-Zahlung (iPhone & Apple Watch) in 30 Sekunden per Kurzbefehle automatisch erfassen:';

  @override
  String get applePayGuideStep1 =>
      'Öffne die Kurzbefehle-App auf dem iPhone → Tab Automation → tippe auf + → wähle Transaktion.';

  @override
  String get applePayGuideStep2 =>
      'Wähle die gewünschten Apple Wallet-Karten, wähle Sofort ausführen und tippe auf Weiter.';

  @override
  String get applePayGuideStep3 =>
      'Tippe auf Neue leere Automation → suche BankTracker → füge die Aktion Apple Pay-Ausgabe erfassen hinzu.';

  @override
  String get applePayGuideStep4 =>
      'Verknüpfe die 3 Felder mit der Transaktion: Betrag → Betrag, Händler → Händler, Karte → Karte oder Pass, dann Fertig.';

  @override
  String get applePayGuideHowItWorks =>
      'So funktioniert es: Jede Ausgabe wird sofort und lautlos im Hintergrund gespeichert. Passt der Kartenname zu einem Konto (z. B. Revolut), wählt BankTracker dieses Konto automatisch; beim Bearbeiten von Name oder Kategorie kannst du eine Regel für künftige Buchungen speichern.';

  @override
  String get gotItBtn => 'Verstanden';

  @override
  String get notifSimulatorTitle => 'Bankbenachrichtigungs-Simulator';

  @override
  String get notifTitleField => 'Benachrichtigungstitel';

  @override
  String get notifBodyField => 'Benachrichtigungstext';

  @override
  String get processNowBtn => 'Jetzt prüfen';

  @override
  String get notifAutoLoggedSnack => 'Erkannt und automatisch gebucht!';

  @override
  String get notifNoValidAmountSnack =>
      'Kein gültiger Betrag in der Benachrichtigung erkannt.';

  @override
  String get resetAllConfirmTitle => 'Alle Daten zurücksetzen?';

  @override
  String get resetAllConfirmContent =>
      'Alle Umsätze, Fixkosten, Spartöpfe und Regeln werden dauerhaft gelöscht. Erstelle vorher ein JSON-Backup, um sie zu sichern.';

  @override
  String get resetAllBtn => 'Alles zurücksetzen';

  @override
  String get monitoredAppsPageTitle => 'Überwachte Bank-Apps';

  @override
  String get searchBankAppHint => 'Bank, Wallet oder App suchen...';

  @override
  String get loadInstalledAppsBtn =>
      'Alle auf dem Gerät installierten Apps laden';

  @override
  String get preconfiguredBanksHeader => 'Vorkonfigurierte Banken & Wallets';

  @override
  String get otherInstalledAppsHeader => 'Weitere installierte Apps';

  @override
  String get merchantRulesPageTitle => 'Händlerregeln';

  @override
  String get merchantRulesEmptyHint =>
      'Wenn du Name oder Kategorie einer automatischen Ausgabe bearbeitest und „Merken“ aktivierst, speichert BankTracker den Händler hier für automatische Kategorisierung beim nächsten Mal.';

  @override
  String merchantRuleSubtitle(Object pattern, Object category) {
    return 'Treffer: \"$pattern\" → $category';
  }

  @override
  String get categoriesPageTitle => 'Kategorien';

  @override
  String get newCategoryBtn => 'Neue Kategorie';

  @override
  String get editCategoryTitle => 'Kategorie bearbeiten';

  @override
  String categoryBudgetSubtitle(Object expense, Object amount) {
    return '$expense • Variables Budget: $amount/Mon.';
  }

  @override
  String categoryNoBudgetSubtitle(Object expense) {
    return '$expense • Kein Budget';
  }

  @override
  String get incomeCategorySwitch => 'Einnahmenkategorie';

  @override
  String variableMonthlyBudgetField(Object symbol) {
    return 'Monatliches variables Budget ($symbol, optional)';
  }

  @override
  String get variableBudgetHelper =>
      'Zählt nur variable Ausgaben (ohne Fixkosten)';

  @override
  String get monthlyBudgetTitle => 'Monatliches Ausgabenbudget';

  @override
  String get monthlyBudgetCardTitle => 'Monatsbudget';

  @override
  String get monthlyBudgetRemainingLabel => 'Verbleibendes Budget';

  @override
  String monthlyBudgetOverspentLabel(Object amount) {
    return 'Überzogen um $amount';
  }

  @override
  String monthlyBudgetSpentOf(Object spent, Object budget) {
    return 'Ausgegeben $spent / $budget';
  }

  @override
  String monthlyBudgetDailyAllowance(Object amount) {
    return '$amount/Tag';
  }

  @override
  String get monthlyBudgetModeAllTag => 'Inkl. Fixkosten';

  @override
  String get monthlyBudgetModeVariableTag => 'Nur variabel';

  @override
  String get monthlyBudgetNotSetSubtitle =>
      'Nicht festgelegt · Tippen für ein Monatslimit auf Start';

  @override
  String monthlyBudgetActiveSubtitle(Object amount, Object mode) {
    return '$amount/Monat • $mode';
  }

  @override
  String monthlyBudgetAmountField(Object symbol) {
    return 'Max. Monatsbudget ($symbol)';
  }

  @override
  String get monthlyBudgetIncludeFixedTitle => 'Fixkosten einbeziehen';

  @override
  String get monthlyBudgetIncludeFixedOnSubtitle =>
      'Zählt variable + diesen Monat bezahlte Fixkosten';

  @override
  String get monthlyBudgetIncludeFixedOffSubtitle =>
      'Zählt nur variable Ausgaben dieses Monats';

  @override
  String get monthlyBudgetAlertsSwitchTitle =>
      'Schwellenwert-Hinweise (80 % & 100 %)';

  @override
  String get monthlyBudgetAlertsSwitchSubtitle =>
      'Pop-up-Benachrichtigung und In-App-Hinweis einmal pro Schwelle im Monat';

  @override
  String get monthlyBudgetRemoveBtn => 'Deaktivieren';

  @override
  String monthlyBudgetWarningBanner(
    Object pct,
    Object spent,
    Object budget,
    Object remaining,
  ) {
    return 'Monatsbudget bei $pct %: $spent von $budget ausgegeben ($remaining übrig)';
  }

  @override
  String monthlyBudgetExceededBanner(Object pct, Object overspent) {
    return 'Monatsbudget überschritten ($pct %): überzogen um $overspent';
  }

  @override
  String get notifDiagnosticsTitle => 'Benachrichtigungsdiagnose';

  @override
  String get notifDiagnosticsSubtitle =>
      'Zuletzt erkannte Bank-/Wallet-Benachrichtigungen (nur lokal)';

  @override
  String get notifDiagnosticsEmpty =>
      'Noch keine Bank- oder Wallet-Benachrichtigungen erhalten. Stelle bei Samsung One UI Akku auf „Nicht eingeschränkt“ und prüfe den Benachrichtigungszugriff.';

  @override
  String get notifDiagRedactedBadge => 'Von Android 15 verborgen';

  @override
  String get notifDiagUnmonitoredBadge => 'Nicht überwacht';

  @override
  String get notifDiagParsedOkBadge => 'Erkannt';

  @override
  String get notifDiagParserRejectedBadge => 'Vom Parser ignoriert';

  @override
  String get notifDiagRedactedHint =>
      'Android 15 / Samsung One UI 7 verbirgt sensible Inhalte vor Sideload-Apps. Per adb (RECEIVE_SENSITIVE_NOTIFICATIONS) freischaltbar oder Google Wallet / CSV nutzen.';

  @override
  String get notifDiagEnableAppBtn => 'Diese App überwachen';

  @override
  String get promptMissingAmountTitle => 'Hinweis bei fehlendem Betrag';

  @override
  String get promptMissingAmountSubtitle =>
      'Sendet eine Schnellantwort-Benachrichtigung, wenn eine Zahlungsbenachrichtigung keinen Betrag enthält';

  @override
  String get notifDiagAmountlessPromptBadge => 'Ohne Betrag (Hinweis)';
}

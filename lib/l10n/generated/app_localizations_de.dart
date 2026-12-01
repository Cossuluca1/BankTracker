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
  String get tooltipWifiSync => 'Lokaler WLAN-Sync (Android ↔ Linux)';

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
  String pendingBankNotificationsTitle(Object count) {
    return '$count Bankbenachrichtigungen zu bestätigen';
  }

  @override
  String get pendingBankNotificationsSubtitle =>
      'Tippen zum Bestätigen mit 1 Tipp und Regel lernen';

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
  String get inboxTooltip => 'Bankbenachrichtigungen';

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
  String get sectionSyncBackup => 'Lokaler WLAN-Sync & Offline-Backup';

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
  String get wifiSyncTitle =>
      'Über lokales WLAN synchronisieren (iOS / Android ↔ Linux)';

  @override
  String get wifiSyncSubtitle =>
      'Smartphone & PC im selben WLAN mit 6-stelligem PIN verbinden (0 Cloud)';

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
  String get inboxTitle => 'Zu bestätigende Benachrichtigungen';

  @override
  String get inboxSubtitle =>
      'Bestätigen lehrt die App, sie nächstes Mal automatisch zu buchen';

  @override
  String get inboxAllSynced => 'Alles synchronisiert!';

  @override
  String get inboxEmpty => 'Keine ausstehenden Bankbenachrichtigungen.';

  @override
  String get merchantTitleField => 'Händler / Titel';

  @override
  String get rememberMerchantCheckbox =>
      'Händler merken (nächstes Mal automatisch buchen)';

  @override
  String get wifiSyncScreenTitle => 'Lokaler WLAN-Sync';

  @override
  String get hostModeTab => 'Host (Empfangen)';

  @override
  String get clientModeTab => 'Client (Verbinden)';

  @override
  String get startServerBtn => 'Sync-Server starten';

  @override
  String get stopServerBtn => 'Server stoppen';

  @override
  String get syncNowBtn => 'Jetzt synchronisieren';

  @override
  String get editBalanceTitle => 'Saldo anpassen';

  @override
  String get realBalanceToday => 'Aktueller Saldo heute';

  @override
  String get initialBalanceLabel => 'Anfangssaldo';
}

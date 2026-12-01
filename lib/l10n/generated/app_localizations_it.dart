// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'BankTracker';

  @override
  String get navHome => 'Home';

  @override
  String get navFixed => 'Fisse';

  @override
  String get navTransactions => 'Movimenti';

  @override
  String get navSavings => 'Salvadanai';

  @override
  String get navAnalytics => 'Analisi';

  @override
  String get tooltipWifiSync => 'Sync Wi-Fi Locale (Android ↔ Linux)';

  @override
  String get tooltipShowAmounts => 'Mostra importi';

  @override
  String get tooltipHideAmounts => 'Oscura importi';

  @override
  String get tooltipSettings => 'Impostazioni';

  @override
  String get cancel => 'Annulla';

  @override
  String get save => 'Salva';

  @override
  String get saveChanges => 'Salva modifiche';

  @override
  String get delete => 'Elimina';

  @override
  String get close => 'Chiudi';

  @override
  String get confirm => 'Conferma';

  @override
  String get ignore => 'Ignora';

  @override
  String get edit => 'Modifica';

  @override
  String get ok => 'OK';

  @override
  String get today => 'Oggi';

  @override
  String get yesterday => 'Ieri';

  @override
  String get all => 'Tutti';

  @override
  String get allAccounts => 'Tutti i conti';

  @override
  String get system => 'Sistema';

  @override
  String get light => 'Chiaro';

  @override
  String get dark => 'Scuro';

  @override
  String get manage => 'Gestisci';

  @override
  String get seeAll => 'Vedi tutti';

  @override
  String get newLabel => 'Nuovo';

  @override
  String get defaultBadge => 'Predefinito';

  @override
  String get notesOptional => 'Note (opzionale)';

  @override
  String get category => 'Categoria';

  @override
  String get accountCard => 'Conto / Carta';

  @override
  String amountWithSymbol(Object symbol) {
    return 'Importo ($symbol)';
  }

  @override
  String get enterValidAmount => 'Inserisci un importo valido > 0';

  @override
  String get enterName => 'Inserisci un nome';

  @override
  String get previousMonth => 'Mese precedente';

  @override
  String get nextMonth => 'Mese successivo';

  @override
  String get newExpense => 'Nuova Spesa';

  @override
  String get realSpendableBalance => 'Saldo Spendibile Reale';

  @override
  String get availableStatus => 'Disponibile';

  @override
  String get underReserveStatus => 'Sotto riserva';

  @override
  String get monthIncome => 'Entrate mese';

  @override
  String get monthExpenses => 'Spese mese';

  @override
  String get monthSurplus => 'Avanzo mese';

  @override
  String get transfer => 'Giroconto';

  @override
  String get newAccount => 'Nuovo conto';

  @override
  String get totalNetWorth => 'Patrimonio Totale';

  @override
  String get savingsPotsTitle => 'Salvadanai';

  @override
  String get dueSoonTitle => 'In scadenza a breve';

  @override
  String get markPaid => 'Segna pagata';

  @override
  String get plannedSuffix => 'Programmata';

  @override
  String get monthlyBudgetAlertTitle => 'Avviso Budget Mensile';

  @override
  String get budgetExceededShort => 'Superato';

  @override
  String get budgetNearLimitShort => 'Quasi al limite';

  @override
  String pendingBankNotificationsTitle(Object count) {
    return '$count notifiche bancarie da confermare';
  }

  @override
  String get pendingBankNotificationsSubtitle =>
      'Tocca per confermare in 1 tocco e insegnare la regola';

  @override
  String get upcomingFixedTitle => 'Prossime Spese Fisse';

  @override
  String get noFixedConfiguredHint =>
      'Nessuna spesa fissa impostata. Aggiungile nella tab Fisse per proteggere il saldo reale.';

  @override
  String get allFixedPaidThisMonth =>
      'Tutte le spese fisse di questo mese sono già state saldate!';

  @override
  String dueOnDate(Object date) {
    return 'Scadenza $date';
  }

  @override
  String get markPaidNowTooltip => 'Segna come pagata ora';

  @override
  String get recentTransactions => 'Ultimi Movimenti';

  @override
  String get noTransactionsYet => 'Nessun movimento registrato';

  @override
  String get noTransactionsHint =>
      'Aggiungi la prima spesa o attiva la sincronizzazione notifiche bancarie nelle Impostazioni.';

  @override
  String spendableNetOnlyPending(Object amount) {
    return 'Al netto delle spese fisse ancora in attesa questo mese ($amount)';
  }

  @override
  String spendableNetPrefix(Object parts) {
    return 'Al netto di $parts';
  }

  @override
  String spendablePartPending(Object amount) {
    return 'fisse in attesa ($amount)';
  }

  @override
  String spendablePartInstallments(Object amount) {
    return 'rate future bloccate ($amount)';
  }

  @override
  String spendablePartPeriodic(Object amount) {
    return 'periodiche ≤40gg ($amount)';
  }

  @override
  String spendablePartFuture(Object amount) {
    return 'spese future ≤40gg ($amount)';
  }

  @override
  String get fixedAndInstallmentsTitle => 'Spese Fisse & Rate';

  @override
  String get newFixed => 'Nuova Fissa';

  @override
  String get monthlyFixedCommitment => 'Impegno Fisso Mensile';

  @override
  String activeCountBadge(Object count) {
    return '$count attive';
  }

  @override
  String get dueThisMonthPill => 'Da pagare mese';

  @override
  String get periodicReservePill => 'Periodiche ≤40gg';

  @override
  String get installmentsAndPeriodicPill => 'Rate + Period. ≤40gg';

  @override
  String get futureInstallmentsReservePill => 'Riserva rate future';

  @override
  String totalReservedOnSpendable(Object amount) {
    return 'Totale bloccato sul Saldo Spendibile: $amount';
  }

  @override
  String get noFixedEmptyTitle => 'Nessuna spesa fissa configurata';

  @override
  String get noFixedEmptySubtitle =>
      'Aggiungi spese ricorrenti (mensili, bimestrali, trimestrali, semestrali o annuali) oppure piani A Rate per proteggere il saldo reale.';

  @override
  String upcomingPeriodicSection(Object count) {
    return 'Prossime scadenze periodiche ($count)';
  }

  @override
  String completedInstallmentsTitle(Object count) {
    return 'Rate Completate ($count)';
  }

  @override
  String get completedInstallmentsSubtitle =>
      'Piani a rate conclusi — non incidono più sul saldo';

  @override
  String get freqMonthly => 'Mensile';

  @override
  String get freqBimonthly => 'Bimestrale';

  @override
  String get freqQuarterly => 'Trimestrale';

  @override
  String get freqSemiannual => 'Semestrale';

  @override
  String get freqAnnual => 'Annuale';

  @override
  String get unitMonthly => 'ogni mese';

  @override
  String get unitBimonthly => 'ogni 2 mesi';

  @override
  String get unitQuarterly => 'ogni 3 mesi';

  @override
  String get unitSemiannual => 'ogni 6 mesi';

  @override
  String get unitAnnual => 'ogni anno';

  @override
  String get unitPerMonthInstallment => 'al mese';

  @override
  String dayNumber(Object day) {
    return 'Giorno $day';
  }

  @override
  String installmentPlanProgress(Object paid, Object total) {
    return 'Piano a Rate ($paid/$total pagate)';
  }

  @override
  String get recurringMonthlyTitle => 'Ricorrente ogni mese';

  @override
  String get recurringMonthlySubtitle => 'Si ripete ogni mese senza scadenza';

  @override
  String periodicWithin40Subtitle(Object days) {
    return 'Tra $days giorni — già riservata sullo Spendibile (≤40gg)';
  }

  @override
  String periodicFarSubtitle(Object unit) {
    return 'Si ripete $unit • non incide sullo Spendibile finché ≤40gg';
  }

  @override
  String periodicDueThisMonthSubtitle(Object unit) {
    return 'Scade questo mese ($unit)';
  }

  @override
  String get switchToInstallments => 'Passa a rate';

  @override
  String get paidEarlyTag => 'Pagata in anticipo';

  @override
  String get paidThisMonthTag => 'Pagata questo mese';

  @override
  String reservedTag(Object date) {
    return 'Riservata • $date';
  }

  @override
  String expectedOnTag(Object date) {
    return 'Prevista il $date';
  }

  @override
  String get autoTag => 'Auto';

  @override
  String get remindSameDayTag => 'Avviso stesso giorno';

  @override
  String remindDaysBeforeTag(Object days) {
    return 'Avviso -${days}gg';
  }

  @override
  String registerInstallmentBtn(Object next, Object total) {
    return 'Registra rata $next/$total';
  }

  @override
  String get registerEarlyBtn => 'Registra in anticipo';

  @override
  String get registerNowBtn => 'Registra ora';

  @override
  String get deleteFixedTitle => 'Elimina spesa fissa';

  @override
  String deleteFixedContent(Object title) {
    return 'Rimuovere \"$title\"?\nLe transazioni già registrate resteranno nello storico.';
  }

  @override
  String get installmentWordSingular => 'rata';

  @override
  String get installmentWordPlural => 'rate';

  @override
  String get editFixedTitle => 'Modifica Spesa Fissa';

  @override
  String get newFixedTitle => 'Nuova Spesa Fissa';

  @override
  String get recurringModeLabel => 'Ricorrente';

  @override
  String get installmentsModeLabel => 'A Rate (N mesi)';

  @override
  String get frequencyLabel => 'Frequenza';

  @override
  String get periodicNoSinkingInfo =>
      'Nessun accantonamento frazionato: pesa sullo Spendibile nel mese di scadenza o entro 40 giorni prima.';

  @override
  String get nextDueDateLabel => 'Prossima data di scadenza';

  @override
  String get monthlyChargeDay => 'Giorno di addebito mensile';

  @override
  String get chargeAccount => 'Conto di addebito';

  @override
  String get totalInstallmentsLabel => 'Numero totale di rate (mesi)';

  @override
  String get alreadyPaidBeforeToday => 'Rate già pagate prima di oggi';

  @override
  String get reserveAllRemainingTitle =>
      'Blocca tutte le rate residue dal Saldo Spendibile';

  @override
  String get autoInsertTitle => 'Auto-inserimento a scadenza';

  @override
  String get autoInsertSubtitle =>
      'Se la notifica bancaria arriva prima, evita il duplicato';

  @override
  String get reminderNotifTitle => 'Notifica promemoria';

  @override
  String get reminderAdvanceLabel => 'Anticipo promemoria';

  @override
  String get advSameDay => 'Il giorno stesso';

  @override
  String get advOneDay => '1 giorno prima';

  @override
  String advDaysBefore(Object days) {
    return '$days giorni prima';
  }

  @override
  String get bankKeywordDedup =>
      'Parola chiave banca per deduplicazione (opzionale)';

  @override
  String get expenseLabel => 'Uscita';

  @override
  String get incomeLabel => 'Entrata';

  @override
  String get editExpenseTitle => 'Modifica Spesa';

  @override
  String get editIncomeTitle => 'Modifica Entrata';

  @override
  String get newIncomeTitle => 'Nuova Entrata';

  @override
  String get transferBetweenAccountsTitle => 'Giroconto tra Conti';

  @override
  String get fromAccount => 'Da conto';

  @override
  String get toAccount => 'A conto';

  @override
  String get saveExpenseBtn => 'Salva Spesa';

  @override
  String get saveIncomeBtn => 'Salva Entrata';

  @override
  String get confirmTransferBtn => 'Conferma Giroconto';

  @override
  String get fixedExpenseSwitch => 'Spesa Fissa / Ricorrente';

  @override
  String get alreadyPaidThisMonth => 'Già pagata questo mese';

  @override
  String get firstInstallmentAlreadyPaid => '1ª rata già pagata questo mese';

  @override
  String get deleteTransactionTitle => 'Elimina movimento';

  @override
  String deleteTransactionConfirm(Object title) {
    return 'Vuoi eliminare \"$title\"?';
  }

  @override
  String get merchantTitleLabel => 'Titolo / Esercente *';

  @override
  String get dateLabel => 'Data';

  @override
  String get searchMerchantHint => 'Cerca esercente o categoria...';

  @override
  String get filterExpenses => 'Uscite';

  @override
  String get filterVariable => 'Variabili';

  @override
  String get filterFixed => 'Fisse';

  @override
  String get filterIncome => 'Entrate';

  @override
  String get filterSavings => 'Salvadanai';

  @override
  String netLabel(Object amount) {
    return 'Netto: $amount';
  }

  @override
  String txCountLabel(Object count) {
    return '$count movimenti';
  }

  @override
  String get noTxThisMonth => 'Nessun movimento in questo mese';

  @override
  String get importCsvTooltip => 'Importa estratto conto CSV';

  @override
  String get inboxTooltip => 'Inbox notifiche bancarie';

  @override
  String get confirmCsvTitle => 'Conferma Importazione CSV';

  @override
  String get importBtn => 'Importa';

  @override
  String get fixedBadge => 'Fissa';

  @override
  String get reminderBadge => 'Promemoria';

  @override
  String deletedSnack(Object title) {
    return '\"$title\" eliminata';
  }

  @override
  String get savingsTitle => 'Salvadanai & Risparmi';

  @override
  String get newPotBtn => 'Nuovo Salvadanaio';

  @override
  String get totalSavingsLabel => 'Totale Risparmi';

  @override
  String get depositBtn => 'Versa';

  @override
  String get withdrawBtn => 'Preleva';

  @override
  String get noSavingsTitle => 'Nessun salvadanaio ancora';

  @override
  String get analyticsTitle => 'Analisi & Trend';

  @override
  String get incomeVsExpenses => 'Entrate vs Uscite';

  @override
  String get fixedVsVariable => 'Fisse vs Variabili';

  @override
  String get monthlyBudgetsTitle => 'Budget Mensili (Spese Variabili)';

  @override
  String get categoriesBreakdown => 'Spese per Categoria';

  @override
  String get topMerchantsTitle => 'Top Esercenti';

  @override
  String get netWorthTrendTitle => 'Andamento Patrimonio Totale';

  @override
  String get noDataThisMonth => 'Nessun dato per questo mese';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get sectionAccounts => 'Conti & Carte';

  @override
  String get sectionBankSync => 'Notifiche Bancarie Android';

  @override
  String get sectionCategories => 'Categorie & Budget';

  @override
  String get sectionAppearance => 'Aspetto, Lingua, Privacy & Promemoria';

  @override
  String get sectionSyncBackup => 'Sync Wi-Fi Locale & Backup Offline';

  @override
  String get sectionData => 'Dati & Test';

  @override
  String get appThemeLabel => 'Tema app';

  @override
  String get languageLabel => 'Lingua';

  @override
  String get languageSystemSubtitle => 'Segue la lingua del dispositivo';

  @override
  String get currencyLabel => 'Valuta';

  @override
  String get currencySubtitle =>
      'Solo visualizzazione, nessuna conversione di cambio';

  @override
  String get discreetModeTitle => 'Modalità discreta';

  @override
  String discreetModeSubtitle(Object symbol) {
    return 'Oscura gli importi in $symbol in tutta l\'app';
  }

  @override
  String get reminderTimeTitle => 'Orario notifiche promemoria';

  @override
  String reminderTimeSubtitle(Object time) {
    return 'Spese fisse e future alle $time';
  }

  @override
  String get sendTestNotification => 'Invia notifica promemoria di prova';

  @override
  String get testNotificationSent => 'Notifica di prova inviata!';

  @override
  String get addAccountCard => 'Aggiungi conto / carta';

  @override
  String get transferBetweenAccountsItem => 'Giroconto tra conti';

  @override
  String get manageCategoriesTitle => 'Gestisci categorie e budget variabili';

  @override
  String get wifiSyncTitle =>
      'Sincronizza via Wi-Fi Locale (iOS / Android ↔ Linux)';

  @override
  String get wifiSyncSubtitle =>
      'Collega telefono e PC sullo stesso Wi-Fi con PIN a 6 cifre (0 cloud)';

  @override
  String get exportBackupJson => 'Esporta Backup Completo (JSON)';

  @override
  String get restoreBackupJson => 'Ripristina Backup (JSON)';

  @override
  String get exportCsv => 'Esporta Movimenti (CSV Excel)';

  @override
  String get loadDemoData => 'Carica dati dimostrativi';

  @override
  String get resetAllData => 'Azzera tutti i dati';

  @override
  String get listenerDisconnectedWarning => 'Servizio notifiche scollegato';

  @override
  String get reconnectBtn => 'Ricollega';

  @override
  String get autostartBatteryBtn => 'Avvio automatico / Batteria';

  @override
  String get inboxTitle => 'Notifiche Bancarie da Confermare';

  @override
  String get inboxSubtitle =>
      'Confermando insegni all\'app a registrarle in automatico la prossima volta';

  @override
  String get inboxAllSynced => 'Tutto sincronizzato!';

  @override
  String get inboxEmpty => 'Nessuna notifica bancaria in attesa di conferma.';

  @override
  String get merchantTitleField => 'Esercente / Titolo';

  @override
  String get rememberMerchantCheckbox =>
      'Ricorda esercente (registra in automatico la prossima volta)';

  @override
  String get wifiSyncScreenTitle => 'Sync Wi-Fi Locale';

  @override
  String get hostModeTab => 'Ricevi (Host)';

  @override
  String get clientModeTab => 'Connetti (Client)';

  @override
  String get startServerBtn => 'Avvia Server Sync';

  @override
  String get stopServerBtn => 'Ferma Server';

  @override
  String get syncNowBtn => 'Sincronizza Ora';

  @override
  String get editBalanceTitle => 'Riallinea Saldo';

  @override
  String get realBalanceToday => 'Saldo Reale Oggi';

  @override
  String get initialBalanceLabel => 'Saldo Iniziale';
}

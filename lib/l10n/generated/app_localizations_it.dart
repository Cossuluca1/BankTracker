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
  String get sectionSyncBackup => 'Backup Offline & Dati';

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
  String get rememberMerchantCheckbox =>
      'Ricorda categoria e nome per questo esercente';

  @override
  String get rememberMerchantEditSubtitle =>
      'Aggiorna tutte le spese passate e future con lo stesso nome';

  @override
  String get editBalanceTitle => 'Riallinea Saldo';

  @override
  String get realBalanceToday => 'Saldo Reale Oggi';

  @override
  String get initialBalanceLabel => 'Saldo Iniziale';

  @override
  String get catHomeRent => 'Casa & Affitto';

  @override
  String get catUtilitiesBills => 'Utenze & Bollette';

  @override
  String get catGroceriesFood => 'Spesa & Alimentari';

  @override
  String get catDiningBars => 'Ristoranti & Bar';

  @override
  String get catTransportCar => 'Trasporti & Auto';

  @override
  String get catSubscriptionsTech => 'Abbonamenti & Tech';

  @override
  String get catHealthSport => 'Salute & Sport';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catSalaryIncome => 'Stipendio & Entrate';

  @override
  String get catRefundsBonus => 'Rimborsi & Bonus';

  @override
  String get catSavingsTransfer => 'Trasferimento Salvadanaio';

  @override
  String get catOther => 'Altro';

  @override
  String get defaultMainAccountName => 'Conto Principale';

  @override
  String get dailyAvgLabel => 'Media / giorno';

  @override
  String get dailyExpensesSubtitle => 'Spese giornaliere';

  @override
  String fixedAmountPct(Object amount, Object pct) {
    return 'Fisse: $amount ($pct%)';
  }

  @override
  String variableAmountPct(Object amount, Object pct) {
    return 'Variabili: $amount ($pct%)';
  }

  @override
  String get budgetEmptyHint =>
      'Imposta un budget mensile per le categorie variabili (es. Ristoranti, Shopping, Svago) e ricevi un avviso visivo in Home all\'80%.';

  @override
  String budgetOverBy(Object amount) {
    return 'Sforato di $amount';
  }

  @override
  String budgetRemaining(Object amount) {
    return 'Residuo: $amount';
  }

  @override
  String get noExpensesThisMonth => 'Nessuna spesa registrata in questo mese';

  @override
  String categoryStatDetails(Object pct, Object dailyAvg, Object monthlyAvg) {
    return '$pct% • Media $dailyAvg/gg • Media 6M $monthlyAvg/mese';
  }

  @override
  String get topMerchantsOfMonthTitle => 'Top Esercenti del Mese';

  @override
  String get noMerchantsThisMonth => 'Nessun esercente in questo mese';

  @override
  String merchantTxCountSingle(Object category) {
    return '1 movimento • $category';
  }

  @override
  String merchantTxCountPlural(Object count, Object category) {
    return '$count movimenti • $category';
  }

  @override
  String get allAccountsPlusSavings => 'Tutti i conti + Salvadanai';

  @override
  String get mainAccountPlusSavings => 'Conto principale + Salvadanai';

  @override
  String get manageBudgetsSheetTitle => 'Budget Mensili per Categoria';

  @override
  String get manageBudgetsSheetSubtitle =>
      'Conta solo le spese variabili del mese (escluse spese fisse e giroconti).';

  @override
  String budgetLimitPerMonth(Object amount) {
    return 'Limite: $amount / mese';
  }

  @override
  String get noBudgetSet => 'Nessun budget impostato';

  @override
  String budgetDialogTitle(Object category) {
    return 'Budget $category';
  }

  @override
  String budgetDialogDescription(Object category) {
    return 'Imposta il tetto mensile per le spese variabili in \"$category\". Lascia vuoto per rimuovere il budget.';
  }

  @override
  String monthlyBudgetField(Object symbol) {
    return 'Budget mensile ($symbol)';
  }

  @override
  String get budgetHintExample => 'Es. 250.00';

  @override
  String get removeBtn => 'Rimuovi';

  @override
  String get vsPrevMonthEmpty => 'vs mese prec. —';

  @override
  String get noDataShort => 'Nessun dato';

  @override
  String cashFlowBarSemantics(Object month, Object income, Object expenses) {
    return '$month: Entrate $income, Uscite $expenses';
  }

  @override
  String get totalExpensesLabel => 'Totale Uscite';

  @override
  String get insufficientData => 'Dati insufficienti';

  @override
  String netWorthRangeSemantics(Object start, Object end) {
    return 'Patrimonio da $start a $end';
  }

  @override
  String get dueSoonCountSingle => '1 spesa in arrivo nei prossimi giorni';

  @override
  String dueSoonCountPlural(Object count) {
    return '$count spese in arrivo nei prossimi giorni';
  }

  @override
  String remainingInstallmentsLabel(Object count, Object unit, Object amount) {
    return 'Residuo: $count $unit ($amount)';
  }

  @override
  String completedPlanSummary(
    Object paid,
    Object total,
    Object unit,
    Object amount,
  ) {
    return 'Completata ($paid/$total $unit • Totale $amount)';
  }

  @override
  String get reserveAllTooltipOn =>
      'Blocca tutte le rate residue (tocca per scalare solo il mese)';

  @override
  String get reserveAllTooltipOff =>
      'Scala solo il mese (tocca per bloccare tutte le rate residue)';

  @override
  String get installmentExpenseNameLabel => 'Nome spesa a rate *';

  @override
  String get fixedExpenseNameLabel => 'Nome spesa fissa *';

  @override
  String get installmentExpenseNameHint =>
      'Es. PayPal 3 rate, Finanziamento Auto';

  @override
  String get periodicExpenseNameHint =>
      'Es. Bollo Auto, Assicurazione, TARI, Luce';

  @override
  String get monthlyExpenseNameHint => 'Es. Affitto, Palestra, Netflix';

  @override
  String planTotalSummary(Object total, Object count, Object single) {
    return 'Totale piano: $total ($count × $single)';
  }

  @override
  String alreadyLoggedInAppCount(Object count) {
    return 'Già registrate nell\'app: $count';
  }

  @override
  String get reserveAllSubtitleOn =>
      'Sottrae subito l\'intero residuo dal saldo disponibile (ideale per 3–6 rate)';

  @override
  String get reserveAllSubtitleOff =>
      'Scala solo la rata del mese corrente (ideale per finanziamenti lunghi)';

  @override
  String get bankKeywordDedupHint => 'Es. netflix, klarna, paypal, affitto';

  @override
  String get decreaseTooltip => 'Diminuisci';

  @override
  String get increaseTooltip => 'Aumenta';

  @override
  String csvAllDuplicatesSnack(Object count) {
    return 'Tutti i $count movimenti risultano già importati!';
  }

  @override
  String get csvNoValidRowsSnack =>
      'Nessun movimento valido trovato nel file CSV.';

  @override
  String csvConfirmContent(Object newCount, Object duplicates, Object skipped) {
    return 'Trovati $newCount nuovi movimenti da importare.\nDuplicati saltati: $duplicates\nRighe ignorate: $skipped';
  }

  @override
  String csvImportedSuccessSnack(Object count) {
    return '$count movimenti importati con successo!';
  }

  @override
  String accountTransferInfoDialog(Object date) {
    return 'Giroconto tra conti del $date.\nSe lo elimini, i saldi di entrambi i conti verranno aggiornati automaticamente.';
  }

  @override
  String savingsTransferInfoDialog(Object date) {
    return 'Trasferimento salvadanaio del $date.\nSe lo elimini, il saldo del salvadanaio verrà ripristinato automaticamente.';
  }

  @override
  String get savingsHeroHint =>
      'Ogni versamento sposta soldi dal conto principale al salvadanaio senza risultare una spesa nelle statistiche.';

  @override
  String get noSavingsSubtitle =>
      'Crea conti risparmio separati (es. Fondo Emergenze, Libretto, Vacanze) e sposta fondi con un tocco.';

  @override
  String goalAmountLabel(Object amount) {
    return 'Obiettivo: $amount';
  }

  @override
  String percentReachedLabel(Object pct) {
    return '$pct% raggiunto';
  }

  @override
  String depositToPotTitle(Object pot) {
    return 'Versa in $pot';
  }

  @override
  String withdrawFromPotTitle(Object pot) {
    return 'Preleva da $pot';
  }

  @override
  String depositTransferDesc(Object account, Object pot) {
    return 'I soldi verranno spostati da $account a $pot.';
  }

  @override
  String withdrawTransferDesc(Object pot, Object account) {
    return 'I soldi verranno riportati da $pot su $account.';
  }

  @override
  String get editPotTitle => 'Modifica Salvadanaio';

  @override
  String get nameRequiredLabel => 'Nome *';

  @override
  String get potNameHint => 'Es. Fondo Emergenze, Conto Deposito';

  @override
  String currentBalanceWithSymbol(Object symbol) {
    return 'Saldo attuale ($symbol)';
  }

  @override
  String optionalGoalWithSymbol(Object symbol) {
    return 'Obiettivo opzionale ($symbol)';
  }

  @override
  String get leaveEmptyIfNotNeeded => 'Lascia vuoto se non serve';

  @override
  String get iconLabel => 'Icona';

  @override
  String get colorLabel => 'Colore';

  @override
  String get deletePotTitle => 'Elimina salvadanaio';

  @override
  String deletePotConfirm(Object name) {
    return 'Eliminare \"$name\"?';
  }

  @override
  String singleInstallmentAmountWithSymbol(Object symbol) {
    return 'Importo singola rata ($symbol)';
  }

  @override
  String get transferExplanation =>
      'Il giroconto sposta fondi tra i tuoi conti senza alterare spese, entrate o budget.';

  @override
  String get expenseTitleHint => 'Es. Conad, Affitto, PayPal 3 rate';

  @override
  String get incomeTitleHint => 'Es. Stipendio, Rimborso';

  @override
  String get enterTitleError => 'Inserisci un titolo';

  @override
  String get fixedSwitchEditSubtitle => 'Contrassegna come spesa fissa';

  @override
  String get fixedSwitchNewSubtitle =>
      'Ricorrente ogni mese oppure divisa in N rate';

  @override
  String get futureReminderTitle => 'Notifica promemoria spesa futura';

  @override
  String get futureReminderDisabledSubtitle =>
      'Nessun avviso prima della data scelta';

  @override
  String futureReminderScheduledSubtitle(Object date, Object time) {
    return 'Notifica il $date alle $time + avviso in Home';
  }

  @override
  String get futureReminderHomeOnlySubtitle =>
      'Avviso visibile nella schermata Home';

  @override
  String get reminderLeadTimeShort => 'Anticipo notifica';

  @override
  String get totalInstallmentsShort => 'Numero totale di rate';

  @override
  String installmentTotalClosedSummary(
    Object total,
    Object count,
    Object unit,
    Object single,
  ) {
    return 'Totale: $total ($count $unit da $single). Al pagamento dell\'ultima rata si chiude da sola.';
  }

  @override
  String get installmentDurationSummarySingle =>
      'Dura esattamente 1 mese e si chiude da sola al termine.';

  @override
  String installmentDurationSummaryPlural(Object count) {
    return 'Dura esattamente $count mesi e si chiude da sola al termine.';
  }

  @override
  String get reserveAllShortSubtitleOn =>
      'Impegna subito tutte le rate residue sul saldo disponibile';

  @override
  String get reserveAllShortSubtitleOff =>
      'Scala solo la rata del mese corrente';

  @override
  String repeatsPeriodicSummary(Object unit, Object date) {
    return 'Si ripeterà $unit ($date)';
  }

  @override
  String repeatsMonthlyDaySummary(Object day) {
    return 'Si ripeterà ogni mese il giorno $day finché non la disattivi.';
  }

  @override
  String get alreadyPaidSubtitleYes => 'Registra subito il pagamento sul conto';

  @override
  String get alreadyPaidSubtitleNo =>
      'La mette in attesa nella tab Fisse per questo mese';

  @override
  String get realBalanceHelper =>
      'Inserisci la cifra reale che vedi oggi su questa carta/conto:';

  @override
  String get initialBalanceHelper =>
      'Saldo di partenza storico prima delle transazioni registrate:';

  @override
  String get newAccountDialogTitle => 'Nuovo Conto / Carta';

  @override
  String get editAccountDialogTitle => 'Modifica Conto';

  @override
  String get accountNameRequiredLabel => 'Nome conto *';

  @override
  String get accountNameHint => 'Es. BPER, PostePay, Revolut, Contanti';

  @override
  String realBalanceTodayWithSymbol(Object symbol) {
    return 'Saldo reale oggi ($symbol)';
  }

  @override
  String get defaultAccountTitle => 'Conto predefinito';

  @override
  String get defaultAccountSubtitle =>
      'Usato di default per notifiche bancarie e nuove spese';

  @override
  String get deleteAccountTitle => 'Elimina conto';

  @override
  String deleteAccountConfirm(Object name) {
    return 'Eliminare \"$name\"?\nI movimenti e le fisse collegate verranno spostati sul conto predefinito.';
  }

  @override
  String get transferDialogDesc =>
      'Sposta denaro tra due conti senza contarlo come spesa o entrata nelle statistiche.';

  @override
  String get transferBtn => 'Trasferisci';

  @override
  String currentBalanceColon(Object amount) {
    return 'Saldo attuale: $amount';
  }

  @override
  String get setBalanceTooltip => 'Imposta saldo';

  @override
  String get addAccountSubtitle =>
      'Gestisci più conti bancari, carte prepagate o contanti';

  @override
  String get transferAccountsSubtitle =>
      'Sposta fondi da un conto all\'altro senza contarli come spesa';

  @override
  String get sectionApplePay => 'Automazione Apple Pay & Regole';

  @override
  String get applePayAutomationTitle =>
      'Automazione Apple Pay (Comandi Rapidi)';

  @override
  String get applePayAutomationSubtitle =>
      'Registra in automatico ogni pagamento Apple Pay in background, 100% offline (iOS 16+)';

  @override
  String get learnedMerchantRulesTitle => 'Regole esercenti apprese';

  @override
  String learnedRulesApplePaySubtitle(Object count) {
    return '$count regole usate per Apple Pay e import CSV';
  }

  @override
  String learnedRulesAutoSubtitle(Object count) {
    return '$count regole usate per categorizzare notifiche e CSV';
  }

  @override
  String get sectionBankSyncFull =>
      'Sincronizzazione Notifiche Bancarie (Universale)';

  @override
  String get bankPermissionNotGrantedTitle =>
      'Permesso notifiche bancarie non attivo';

  @override
  String get bankPermissionGrantedTitle => 'Accesso notifiche Android attivo';

  @override
  String get bankPermissionNotGrantedSubtitle =>
      'Tocca per abilitare BankTracker nelle impostazioni Android.';

  @override
  String get bankPermissionGrantedSubtitle =>
      'BankTracker ascolta in locale le notifiche delle app selezionate.';

  @override
  String get bankListenerDisconnectedSubtitle =>
      'Permesso attivo ma Android/MIUI ha scollegato il servizio. Tocca Ricollega e abilita Avvio automatico.';

  @override
  String get enableBtn => 'Attiva';

  @override
  String get autostartBatterySubtitle =>
      'Su Xiaomi/MIUI attiva Avvio automatico e imposta Risparmio energetico su \"Nessuna restrizione\"';

  @override
  String get publicEditionTitle => 'Edizione Pubblica';

  @override
  String get publicEditionSubtitle =>
      'Questa edizione non richiede il permesso sensibile di lettura notifiche (così si installa senza blocchi Play Protect). Puoi usare Import CSV, Backup JSON e il Simulatore Parser.';

  @override
  String get autoCaptureBankNotifTitle =>
      'Cattura automatica notifiche bancarie';

  @override
  String get autoCaptureBankNotifSubtitle =>
      'Riconosce sia pagamenti (uscite) sia accrediti/bonifici (entrate) da qualsiasi banca o wallet';

  @override
  String get monitoredAppsTitle => 'App bancarie e wallet monitorate';

  @override
  String monitoredAppsSubtitle(Object count) {
    return '$count app selezionate (BPER, Intesa, Revolut, PostePay, Wallet...)';
  }

  @override
  String get simulateNotifTitle => 'Simula / Testa lettura notifica';

  @override
  String get simulateNotifSubtitle =>
      'Incolla un testo di notifica della tua banca per verificarne il riconoscimento';

  @override
  String categoriesActiveSubtitle(Object count) {
    return '$count categorie attive (crea, modifica o elimina)';
  }

  @override
  String get exportBackupSubtitle =>
      'Salva tutto per trasferire o ripristinare i dati su Android e iPhone';

  @override
  String backupSavedSnack(Object path) {
    return 'Backup salvato: $path';
  }

  @override
  String get restoreBackupSubtitle =>
      'Sostituisce i dati correnti con un file di backup BankTracker';

  @override
  String get backupRestoredSnack => 'Backup ripristinato con successo!';

  @override
  String get noValidBackupSelectedSnack => 'Nessun backup valido selezionato.';

  @override
  String get exportCsvSubtitle => 'Compatibile con Excel e LibreOffice Calc';

  @override
  String csvExportedSnack(Object path) {
    return 'CSV esportato: $path';
  }

  @override
  String get loadDemoSubtitle =>
      'Popola conti, fisse, salvadanai e grafici di prova';

  @override
  String get demoDataLoadedSnack => 'Dati demo caricati!';

  @override
  String get offlinePrivateFooter => 'BankTracker • 100% Offline & Privato';

  @override
  String get applePayGuideTitle => 'Automazione Apple Pay (iOS 16+)';

  @override
  String get applePayGuideIntro =>
      'iOS non permette alle app di leggere le notifiche bancarie, ma puoi registrare in automatico ogni pagamento Apple Pay (iPhone e Apple Watch) in 30 secondi con Comandi Rapidi:';

  @override
  String get applePayGuideStep1 =>
      'Apri l\'app Comandi Rapidi su iPhone → scheda Automazione → tocca + → scegli Transazione.';

  @override
  String get applePayGuideStep2 =>
      'Seleziona le carte Apple Wallet che vuoi monitorare, scegli Esegui immediatamente e premi Avanti.';

  @override
  String get applePayGuideStep3 =>
      'Tocca Nuova automazione vuota → cerca BankTracker → aggiungi l\'azione Registra spesa Apple Pay.';

  @override
  String get applePayGuideStep4 =>
      'Collega i 3 campi all\'input della Transazione: Importo → Importo, Esercente → Commerciante, Carta → Carta o biglietto, poi salva con Fine.';

  @override
  String get applePayGuideHowItWorks =>
      'Come funziona: ogni spesa viene salvata subito in silenzio in background. Se il nome della carta coincide con uno dei tuoi conti (es. Revolut), BankTracker seleziona quel conto in automatico; se modifichi nome o categoria di una spesa puoi salvare la regola per le volte successive.';

  @override
  String get gotItBtn => 'Ho capito';

  @override
  String get notifSimulatorTitle => 'Simulatore Notifica Bancaria';

  @override
  String get notifTitleField => 'Titolo notifica';

  @override
  String get notifBodyField => 'Testo notifica';

  @override
  String get processNowBtn => 'Elabora ora';

  @override
  String get notifAutoLoggedSnack =>
      'Riconosciuta e registrata automaticamente!';

  @override
  String get notifNoValidAmountSnack =>
      'Nessun importo valido riconosciuto nella notifica.';

  @override
  String get resetAllConfirmTitle => 'Azzera tutti i dati?';

  @override
  String get resetAllConfirmContent =>
      'Verranno eliminati definitivamente movimenti, spese fisse, salvadanai e regole. Fai prima un backup JSON se vuoi conservarli.';

  @override
  String get resetAllBtn => 'Azzera tutto';

  @override
  String get monitoredAppsPageTitle => 'App Bancarie Monitorate';

  @override
  String get searchBankAppHint => 'Cerca banca, wallet o app...';

  @override
  String get loadInstalledAppsBtn =>
      'Carica tutte le app installate sul telefono';

  @override
  String get preconfiguredBanksHeader => 'Banche & Wallet preconfigurati';

  @override
  String get otherInstalledAppsHeader => 'Altre app installate sul telefono';

  @override
  String get merchantRulesPageTitle => 'Regole Esercenti';

  @override
  String get merchantRulesEmptyHint =>
      'Quando modifichi nome o categoria di una spesa automatica e selezioni \"Ricorda\", BankTracker memorizza l\'esercente qui per categorizzarlo subito la volta successiva.';

  @override
  String merchantRuleSubtitle(Object pattern, Object category) {
    return 'Match: \"$pattern\" → $category';
  }

  @override
  String get categoriesPageTitle => 'Categorie';

  @override
  String get newCategoryBtn => 'Nuova Categoria';

  @override
  String get editCategoryTitle => 'Modifica Categoria';

  @override
  String categoryBudgetSubtitle(Object expense, Object amount) {
    return '$expense • Budget variabili: $amount/mese';
  }

  @override
  String categoryNoBudgetSubtitle(Object expense) {
    return '$expense • Nessun budget';
  }

  @override
  String get incomeCategorySwitch => 'Categoria di entrata';

  @override
  String variableMonthlyBudgetField(Object symbol) {
    return 'Budget mensile variabili ($symbol, opzionale)';
  }

  @override
  String get variableBudgetHelper =>
      'Conta solo spese variabili (escluse fisse)';

  @override
  String get monthlyBudgetTitle => 'Budget Mensile Massimo';

  @override
  String get monthlyBudgetCardTitle => 'Budget Mensile';

  @override
  String get monthlyBudgetRemainingLabel => 'Rimanente spendibile';

  @override
  String monthlyBudgetOverspentLabel(Object amount) {
    return 'Budget sforato di $amount';
  }

  @override
  String monthlyBudgetSpentOf(Object spent, Object budget) {
    return 'Speso $spent / $budget';
  }

  @override
  String monthlyBudgetDailyAllowance(Object amount) {
    return '$amount/giorno';
  }

  @override
  String get monthlyBudgetModeAllTag => 'Incluse fisse';

  @override
  String get monthlyBudgetModeVariableTag => 'Solo variabili';

  @override
  String get monthlyBudgetNotSetSubtitle =>
      'Non impostato · Tocca per impostare un tetto mensile in Home';

  @override
  String monthlyBudgetActiveSubtitle(Object amount, Object mode) {
    return '$amount/mese • $mode';
  }

  @override
  String monthlyBudgetAmountField(Object symbol) {
    return 'Budget massimo mensile ($symbol)';
  }

  @override
  String get monthlyBudgetIncludeFixedTitle => 'Includi spese fisse';

  @override
  String get monthlyBudgetIncludeFixedOnSubtitle =>
      'Conta spese variabili + spese fisse già pagate questo mese';

  @override
  String get monthlyBudgetIncludeFixedOffSubtitle =>
      'Conta solo le spese variabili di questo mese';

  @override
  String get monthlyBudgetAlertsSwitchTitle => 'Avvisi soglie (80% e 100%)';

  @override
  String get monthlyBudgetAlertsSwitchSubtitle =>
      'Notifica a comparsa e avviso in app una volta per soglia al mese';

  @override
  String get monthlyBudgetRemoveBtn => 'Disattiva';

  @override
  String monthlyBudgetWarningBanner(
    Object pct,
    Object spent,
    Object budget,
    Object remaining,
  ) {
    return 'Budget mensile all\'$pct%: speso $spent su $budget (restano $remaining)';
  }

  @override
  String monthlyBudgetExceededBanner(Object pct, Object overspent) {
    return 'Budget mensile superato ($pct%): sforato di $overspent';
  }

  @override
  String get notifDiagnosticsTitle => 'Diagnostica notifiche';

  @override
  String get notifDiagnosticsSubtitle =>
      'Ultime notifiche bancarie/wallet viste dal telefono (solo in locale)';

  @override
  String get notifDiagnosticsEmpty =>
      'Nessuna notifica bancaria o wallet ricevuta finora. Se usi Samsung One UI, imposta Batteria su \"Senza restrizioni\" e verifica che il permesso notifiche sia attivo.';

  @override
  String get notifDiagRedactedBadge => 'Oscurata da Android 15';

  @override
  String get notifDiagUnmonitoredBadge => 'Non monitorata';

  @override
  String get notifDiagParsedOkBadge => 'Riconosciuta';

  @override
  String get notifDiagParserRejectedBadge => 'Scartata dal parser';

  @override
  String get notifDiagRedactedHint =>
      'Android 15 / Samsung One UI 7 sta nascondendo il testo di questa notifica alle app esterne al Play Store. Puoi sbloccarlo via adb (RECEIVE_SENSITIVE_NOTIFICATIONS) oppure usare Google Wallet / CSV.';

  @override
  String get notifDiagEnableAppBtn => 'Monitora questa app';

  @override
  String get promptMissingAmountTitle => 'Promemoria se manca l\'importo';

  @override
  String get promptMissingAmountSubtitle =>
      'Avvisa con risposta rapida quando una notifica di pagamento (es. PostePay) non contiene la cifra';

  @override
  String get notifDiagAmountlessPromptBadge => 'Senza importo (promemoria)';
}

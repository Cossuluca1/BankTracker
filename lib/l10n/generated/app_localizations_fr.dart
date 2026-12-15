// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'BankTracker';

  @override
  String get navHome => 'Accueil';

  @override
  String get navFixed => 'Fixes';

  @override
  String get navTransactions => 'Opérations';

  @override
  String get navSavings => 'Épargne';

  @override
  String get navAnalytics => 'Analyses';

  @override
  String get tooltipShowAmounts => 'Afficher les montants';

  @override
  String get tooltipHideAmounts => 'Masquer les montants';

  @override
  String get tooltipSettings => 'Paramètres';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get saveChanges => 'Enregistrer';

  @override
  String get delete => 'Supprimer';

  @override
  String get close => 'Fermer';

  @override
  String get confirm => 'Confirmer';

  @override
  String get ignore => 'Ignorer';

  @override
  String get edit => 'Modifier';

  @override
  String get ok => 'OK';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get yesterday => 'Hier';

  @override
  String get all => 'Tous';

  @override
  String get allAccounts => 'Tous les comptes';

  @override
  String get system => 'Système';

  @override
  String get light => 'Clair';

  @override
  String get dark => 'Sombre';

  @override
  String get manage => 'Gérer';

  @override
  String get seeAll => 'Tout voir';

  @override
  String get newLabel => 'Nouveau';

  @override
  String get defaultBadge => 'Par défaut';

  @override
  String get notesOptional => 'Notes (facultatif)';

  @override
  String get category => 'Catégorie';

  @override
  String get accountCard => 'Compte / Carte';

  @override
  String amountWithSymbol(Object symbol) {
    return 'Montant ($symbol)';
  }

  @override
  String get enterValidAmount => 'Saisissez un montant valide > 0';

  @override
  String get enterName => 'Saisissez un nom';

  @override
  String get previousMonth => 'Mois précédent';

  @override
  String get nextMonth => 'Mois suivant';

  @override
  String get newExpense => 'Nouvelle Dépense';

  @override
  String get realSpendableBalance => 'Solde Disponible Réel';

  @override
  String get availableStatus => 'Disponible';

  @override
  String get underReserveStatus => 'Sous réserve';

  @override
  String get monthIncome => 'Revenus mois';

  @override
  String get monthExpenses => 'Dépenses mois';

  @override
  String get monthSurplus => 'Solde mois';

  @override
  String get transfer => 'Virement';

  @override
  String get newAccount => 'Nouveau compte';

  @override
  String get totalNetWorth => 'Patrimoine Total';

  @override
  String get savingsPotsTitle => 'Tirelires';

  @override
  String get dueSoonTitle => 'Échéance proche';

  @override
  String get markPaid => 'Marquer payé';

  @override
  String get plannedSuffix => 'Planifiée';

  @override
  String get monthlyBudgetAlertTitle => 'Alerte Budget Mensuel';

  @override
  String get budgetExceededShort => 'Dépassé';

  @override
  String get budgetNearLimitShort => 'Proche limite';

  @override
  String get upcomingFixedTitle => 'Prochaines Dépenses Fixes';

  @override
  String get noFixedConfiguredHint =>
      'Aucune dépense fixe configurée. Ajoutez-en dans l\'onglet Fixes pour protéger votre solde réel.';

  @override
  String get allFixedPaidThisMonth =>
      'Toutes les dépenses fixes de ce mois sont déjà réglées !';

  @override
  String dueOnDate(Object date) {
    return 'Échéance $date';
  }

  @override
  String get markPaidNowTooltip => 'Marquer comme payé';

  @override
  String get recentTransactions => 'Dernières Opérations';

  @override
  String get noTransactionsYet => 'Aucune opération enregistrée';

  @override
  String get noTransactionsHint =>
      'Ajoutez votre première dépense ou activez la sync des notifications bancaires dans Paramètres.';

  @override
  String spendableNetOnlyPending(Object amount) {
    return 'Net des dépenses fixes encore en attente ce mois ($amount)';
  }

  @override
  String spendableNetPrefix(Object parts) {
    return 'Net de $parts';
  }

  @override
  String spendablePartPending(Object amount) {
    return 'fixes en attente ($amount)';
  }

  @override
  String spendablePartInstallments(Object amount) {
    return 'échéances réservées ($amount)';
  }

  @override
  String spendablePartPeriodic(Object amount) {
    return 'périodiques ≤40j ($amount)';
  }

  @override
  String spendablePartFuture(Object amount) {
    return 'dépenses futures ≤40j ($amount)';
  }

  @override
  String get fixedAndInstallmentsTitle => 'Fixes & Échéances';

  @override
  String get newFixed => 'Nouvelle Fixe';

  @override
  String get monthlyFixedCommitment => 'Engagement Fixe Mensuel';

  @override
  String activeCountBadge(Object count) {
    return '$count actives';
  }

  @override
  String get dueThisMonthPill => 'À payer ce mois';

  @override
  String get periodicReservePill => 'Périodiques ≤40j';

  @override
  String get installmentsAndPeriodicPill => 'Échéances + Périod.';

  @override
  String get futureInstallmentsReservePill => 'Réserve échéances';

  @override
  String totalReservedOnSpendable(Object amount) {
    return 'Total réservé sur le Solde Disponible : $amount';
  }

  @override
  String get noFixedEmptyTitle => 'Aucune dépense fixe';

  @override
  String get noFixedEmptySubtitle =>
      'Ajoutez des dépenses récurrentes (mensuelles, bimestrielles, trimestrielles, semestrielles ou annuelles) ou des paiements en plusieurs fois.';

  @override
  String upcomingPeriodicSection(Object count) {
    return 'Prochaines échéances périodiques ($count)';
  }

  @override
  String completedInstallmentsTitle(Object count) {
    return 'Plans Terminés ($count)';
  }

  @override
  String get completedInstallmentsSubtitle =>
      'Plans terminés — n\'affectent plus le solde';

  @override
  String get freqMonthly => 'Mensuelle';

  @override
  String get freqBimonthly => 'Bimestrielle';

  @override
  String get freqQuarterly => 'Trimestrielle';

  @override
  String get freqSemiannual => 'Semestrielle';

  @override
  String get freqAnnual => 'Annuelle';

  @override
  String get unitMonthly => 'par mois';

  @override
  String get unitBimonthly => 'tous les 2 mois';

  @override
  String get unitQuarterly => 'tous les 3 mois';

  @override
  String get unitSemiannual => 'tous les 6 mois';

  @override
  String get unitAnnual => 'par an';

  @override
  String get unitPerMonthInstallment => 'par mois';

  @override
  String dayNumber(Object day) {
    return 'Jour $day';
  }

  @override
  String installmentPlanProgress(Object paid, Object total) {
    return 'Paiement en plusieurs fois ($paid/$total payées)';
  }

  @override
  String get recurringMonthlyTitle => 'Récurrent chaque mois';

  @override
  String get recurringMonthlySubtitle => 'Se répète chaque mois sans fin';

  @override
  String periodicWithin40Subtitle(Object days) {
    return 'Dans $days jours — déjà réservée sur le Disponible (≤40j)';
  }

  @override
  String periodicFarSubtitle(Object unit) {
    return 'Se répète $unit • n\'affecte pas le Disponible avant ≤40j';
  }

  @override
  String periodicDueThisMonthSubtitle(Object unit) {
    return 'Échéance ce mois ($unit)';
  }

  @override
  String get switchToInstallments => 'En plusieurs fois';

  @override
  String get paidEarlyTag => 'Payée en avance';

  @override
  String get paidThisMonthTag => 'Payée ce mois';

  @override
  String reservedTag(Object date) {
    return 'Réservée • $date';
  }

  @override
  String expectedOnTag(Object date) {
    return 'Prévue le $date';
  }

  @override
  String get autoTag => 'Auto';

  @override
  String get remindSameDayTag => 'Rappel le jour même';

  @override
  String remindDaysBeforeTag(Object days) {
    return 'Rappel -${days}j';
  }

  @override
  String registerInstallmentBtn(Object next, Object total) {
    return 'Valider $next/$total';
  }

  @override
  String get registerEarlyBtn => 'Valider en avance';

  @override
  String get registerNowBtn => 'Valider';

  @override
  String get deleteFixedTitle => 'Supprimer dépense fixe';

  @override
  String deleteFixedContent(Object title) {
    return 'Supprimer « $title » ?\nLes opérations déjà enregistrées resteront dans l\'historique.';
  }

  @override
  String get installmentWordSingular => 'éch.';

  @override
  String get installmentWordPlural => 'éch.';

  @override
  String get editFixedTitle => 'Modifier Dépense Fixe';

  @override
  String get newFixedTitle => 'Nouvelle Dépense Fixe';

  @override
  String get recurringModeLabel => 'Récurrent';

  @override
  String get installmentsModeLabel => 'Plusieurs fois';

  @override
  String get frequencyLabel => 'Fréquence';

  @override
  String get periodicNoSinkingInfo =>
      'Pas de provision mensuelle : déduit du Disponible le mois d\'échéance ou 40 jours avant.';

  @override
  String get nextDueDateLabel => 'Prochaine date d\'échéance';

  @override
  String get monthlyChargeDay => 'Jour de prélèvement mensuel';

  @override
  String get chargeAccount => 'Compte de débit';

  @override
  String get totalInstallmentsLabel => 'Nombre total d\'échéances';

  @override
  String get alreadyPaidBeforeToday => 'Échéances déjà payées';

  @override
  String get reserveAllRemainingTitle =>
      'Bloquer toutes les échéances restantes du Disponible';

  @override
  String get autoInsertTitle => 'Ajout auto à l\'échéance';

  @override
  String get autoInsertSubtitle =>
      'Évite les doublons si la notification bancaire arrive avant';

  @override
  String get reminderNotifTitle => 'Notification de rappel';

  @override
  String get reminderAdvanceLabel => 'Délai du rappel';

  @override
  String get advSameDay => 'Le jour même';

  @override
  String get advOneDay => '1 jour avant';

  @override
  String advDaysBefore(Object days) {
    return '$days jours avant';
  }

  @override
  String get bankKeywordDedup =>
      'Mot-clé bancaire pour déduplication (facultatif)';

  @override
  String get expenseLabel => 'Dépense';

  @override
  String get incomeLabel => 'Revenu';

  @override
  String get editExpenseTitle => 'Modifier Dépense';

  @override
  String get editIncomeTitle => 'Modifier Revenu';

  @override
  String get newIncomeTitle => 'Nouveau Revenu';

  @override
  String get transferBetweenAccountsTitle => 'Virement entre Comptes';

  @override
  String get fromAccount => 'Depuis le compte';

  @override
  String get toAccount => 'Vers le compte';

  @override
  String get saveExpenseBtn => 'Enregistrer Dépense';

  @override
  String get saveIncomeBtn => 'Enregistrer Revenu';

  @override
  String get confirmTransferBtn => 'Confirmer Virement';

  @override
  String get fixedExpenseSwitch => 'Dépense Fixe / Récurrente';

  @override
  String get alreadyPaidThisMonth => 'Déjà payée ce mois';

  @override
  String get firstInstallmentAlreadyPaid => '1re échéance déjà payée';

  @override
  String get deleteTransactionTitle => 'Supprimer l\'opération';

  @override
  String deleteTransactionConfirm(Object title) {
    return 'Supprimer « $title » ?';
  }

  @override
  String get merchantTitleLabel => 'Titre / Commerçant *';

  @override
  String get dateLabel => 'Date';

  @override
  String get searchMerchantHint => 'Rechercher commerçant ou catégorie...';

  @override
  String get filterExpenses => 'Dépenses';

  @override
  String get filterVariable => 'Variables';

  @override
  String get filterFixed => 'Fixes';

  @override
  String get filterIncome => 'Revenus';

  @override
  String get filterSavings => 'Épargne';

  @override
  String netLabel(Object amount) {
    return 'Net : $amount';
  }

  @override
  String txCountLabel(Object count) {
    return '$count opérations';
  }

  @override
  String get noTxThisMonth => 'Aucune opération ce mois';

  @override
  String get importCsvTooltip => 'Importer relevé CSV';

  @override
  String get confirmCsvTitle => 'Confirmer Import CSV';

  @override
  String get importBtn => 'Importer';

  @override
  String get fixedBadge => 'Fixe';

  @override
  String get reminderBadge => 'Rappel';

  @override
  String deletedSnack(Object title) {
    return '« $title » supprimée';
  }

  @override
  String get savingsTitle => 'Tirelires & Épargne';

  @override
  String get newPotBtn => 'Nouvelle Tirelire';

  @override
  String get totalSavingsLabel => 'Total Épargne';

  @override
  String get depositBtn => 'Déposer';

  @override
  String get withdrawBtn => 'Retirer';

  @override
  String get noSavingsTitle => 'Aucune tirelire';

  @override
  String get analyticsTitle => 'Analyses & Statistiques';

  @override
  String get incomeVsExpenses => 'Revenus vs Dépenses';

  @override
  String get fixedVsVariable => 'Fixes vs Variables';

  @override
  String get monthlyBudgetsTitle => 'Budgets Mensuels (Variables)';

  @override
  String get categoriesBreakdown => 'Dépenses par Catégorie';

  @override
  String get topMerchantsTitle => 'Top Commerçants';

  @override
  String get netWorthTrendTitle => 'Évolution Patrimoine Total';

  @override
  String get noDataThisMonth => 'Aucune donnée ce mois';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get sectionAccounts => 'Comptes & Cartes';

  @override
  String get sectionBankSync => 'Notifications Bancaires Android';

  @override
  String get sectionCategories => 'Catégories & Budgets';

  @override
  String get sectionAppearance =>
      'Apparence, Langue, Confidentialité & Rappels';

  @override
  String get sectionSyncBackup => 'Sauvegarde Hors Ligne & Données';

  @override
  String get sectionData => 'Données & Démo';

  @override
  String get appThemeLabel => 'Thème de l\'app';

  @override
  String get languageLabel => 'Langue';

  @override
  String get languageSystemSubtitle => 'Suit la langue de l\'appareil';

  @override
  String get currencyLabel => 'Devise';

  @override
  String get currencySubtitle => 'Affichage seul, sans conversion de taux';

  @override
  String get discreetModeTitle => 'Mode discret';

  @override
  String discreetModeSubtitle(Object symbol) {
    return 'Masque les montants en $symbol dans toute l\'app';
  }

  @override
  String get reminderTimeTitle => 'Heure des rappels';

  @override
  String reminderTimeSubtitle(Object time) {
    return 'Dépenses fixes et futures à $time';
  }

  @override
  String get sendTestNotification => 'Envoyer une notification test';

  @override
  String get testNotificationSent => 'Notification test envoyée !';

  @override
  String get addAccountCard => 'Ajouter un compte / carte';

  @override
  String get transferBetweenAccountsItem => 'Virement entre comptes';

  @override
  String get manageCategoriesTitle => 'Gérer catégories et budgets variables';

  @override
  String get exportBackupJson => 'Exporter Sauvegarde Complète (JSON)';

  @override
  String get restoreBackupJson => 'Restaurer Sauvegarde (JSON)';

  @override
  String get exportCsv => 'Exporter Opérations (CSV)';

  @override
  String get loadDemoData => 'Charger données de démo';

  @override
  String get resetAllData => 'Réinitialiser toutes les données';

  @override
  String get listenerDisconnectedWarning =>
      'Service de notifications déconnecté';

  @override
  String get reconnectBtn => 'Reconnecter';

  @override
  String get autostartBatteryBtn => 'Démarrage auto / Batterie';

  @override
  String get rememberMerchantCheckbox =>
      'Mémoriser la catégorie et le nom pour ce commerçant';

  @override
  String get rememberMerchantEditSubtitle =>
      'Met à jour toutes les dépenses passées et futures portant le même nom';

  @override
  String get editBalanceTitle => 'Ajuster le Solde';

  @override
  String get realBalanceToday => 'Solde Réel Aujourd\'hui';

  @override
  String get initialBalanceLabel => 'Solde Initial';

  @override
  String get catHomeRent => 'Maison & Loyer';

  @override
  String get catUtilitiesBills => 'Factures & Énergie';

  @override
  String get catGroceriesFood => 'Courses & Alimentation';

  @override
  String get catDiningBars => 'Restaurants & Bars';

  @override
  String get catTransportCar => 'Transports & Auto';

  @override
  String get catSubscriptionsTech => 'Abonnements & Tech';

  @override
  String get catHealthSport => 'Santé & Sport';

  @override
  String get catShopping => 'Shopping';

  @override
  String get catSalaryIncome => 'Salaire & Revenus';

  @override
  String get catRefundsBonus => 'Remboursements & Bonus';

  @override
  String get catSavingsTransfer => 'Virement Tirelire';

  @override
  String get catOther => 'Autre';

  @override
  String get defaultMainAccountName => 'Compte Principal';

  @override
  String get dailyAvgLabel => 'Moy. / jour';

  @override
  String get dailyExpensesSubtitle => 'Dépenses quotidiennes';

  @override
  String fixedAmountPct(Object amount, Object pct) {
    return 'Fixes : $amount ($pct%)';
  }

  @override
  String variableAmountPct(Object amount, Object pct) {
    return 'Variables : $amount ($pct%)';
  }

  @override
  String get budgetEmptyHint =>
      'Définissez un budget mensuel pour les catégories variables (ex. Restaurants, Shopping, Loisirs) et recevez une alerte visuelle sur l\'Accueil à 80 %.';

  @override
  String budgetOverBy(Object amount) {
    return 'Dépassé de $amount';
  }

  @override
  String budgetRemaining(Object amount) {
    return 'Restant : $amount';
  }

  @override
  String get noExpensesThisMonth => 'Aucune dépense enregistrée ce mois-ci';

  @override
  String categoryStatDetails(Object pct, Object dailyAvg, Object monthlyAvg) {
    return '$pct% • Moy. $dailyAvg/j • Moy. 6M $monthlyAvg/mois';
  }

  @override
  String get topMerchantsOfMonthTitle => 'Top Commerçants du Mois';

  @override
  String get noMerchantsThisMonth => 'Aucun commerçant ce mois-ci';

  @override
  String merchantTxCountSingle(Object category) {
    return '1 opération • $category';
  }

  @override
  String merchantTxCountPlural(Object count, Object category) {
    return '$count opérations • $category';
  }

  @override
  String get allAccountsPlusSavings => 'Tous les comptes + Tirelires';

  @override
  String get mainAccountPlusSavings => 'Compte principal + Tirelires';

  @override
  String get manageBudgetsSheetTitle => 'Budgets Mensuels par Catégorie';

  @override
  String get manageBudgetsSheetSubtitle =>
      'Compte uniquement les dépenses variables du mois (hors dépenses fixes et virements).';

  @override
  String budgetLimitPerMonth(Object amount) {
    return 'Limite : $amount / mois';
  }

  @override
  String get noBudgetSet => 'Aucun budget défini';

  @override
  String budgetDialogTitle(Object category) {
    return 'Budget $category';
  }

  @override
  String budgetDialogDescription(Object category) {
    return 'Définissez le plafond mensuel pour les dépenses variables dans « $category ». Laissez vide pour supprimer le budget.';
  }

  @override
  String monthlyBudgetField(Object symbol) {
    return 'Budget mensuel ($symbol)';
  }

  @override
  String get budgetHintExample => 'Ex. 250.00';

  @override
  String get removeBtn => 'Supprimer';

  @override
  String get vsPrevMonthEmpty => 'vs mois préc. —';

  @override
  String get noDataShort => 'Aucune donnée';

  @override
  String cashFlowBarSemantics(Object month, Object income, Object expenses) {
    return '$month : Revenus $income, Dépenses $expenses';
  }

  @override
  String get totalExpensesLabel => 'Total Dépenses';

  @override
  String get insufficientData => 'Données insuffisantes';

  @override
  String netWorthRangeSemantics(Object start, Object end) {
    return 'Patrimoine de $start à $end';
  }

  @override
  String get dueSoonCountSingle => '1 dépense à venir dans les prochains jours';

  @override
  String dueSoonCountPlural(Object count) {
    return '$count dépenses à venir dans les prochains jours';
  }

  @override
  String remainingInstallmentsLabel(Object count, Object unit, Object amount) {
    return 'Restant : $count $unit ($amount)';
  }

  @override
  String completedPlanSummary(
    Object paid,
    Object total,
    Object unit,
    Object amount,
  ) {
    return 'Terminé ($paid/$total $unit • Total $amount)';
  }

  @override
  String get reserveAllTooltipOn =>
      'Bloque toutes les échéances restantes (touchez pour ne déduire que le mois)';

  @override
  String get reserveAllTooltipOff =>
      'Déduit uniquement le mois (touchez pour bloquer toutes les échéances restantes)';

  @override
  String get installmentExpenseNameLabel =>
      'Nom du paiement en plusieurs fois *';

  @override
  String get fixedExpenseNameLabel => 'Nom de la dépense fixe *';

  @override
  String get installmentExpenseNameHint => 'Ex. PayPal 4x, Crédit Auto';

  @override
  String get periodicExpenseNameHint => 'Ex. Assurance Auto, Taxe, Électricité';

  @override
  String get monthlyExpenseNameHint => 'Ex. Loyer, Salle de sport, Netflix';

  @override
  String planTotalSummary(Object total, Object count, Object single) {
    return 'Total du plan : $total ($count × $single)';
  }

  @override
  String alreadyLoggedInAppCount(Object count) {
    return 'Déjà enregistrées dans l\'app : $count';
  }

  @override
  String get reserveAllSubtitleOn =>
      'Déduit immédiatement tout le solde restant du Disponible (idéal pour 3–6 échéances)';

  @override
  String get reserveAllSubtitleOff =>
      'Ne déduit que l\'échéance du mois en cours (idéal pour les prêts longs)';

  @override
  String get bankKeywordDedupHint => 'Ex. netflix, klarna, paypal, loyer';

  @override
  String get decreaseTooltip => 'Diminuer';

  @override
  String get increaseTooltip => 'Augmenter';

  @override
  String csvAllDuplicatesSnack(Object count) {
    return 'Les $count opérations sont déjà importées !';
  }

  @override
  String get csvNoValidRowsSnack =>
      'Aucune opération valide trouvée dans le fichier CSV.';

  @override
  String csvConfirmContent(Object newCount, Object duplicates, Object skipped) {
    return '$newCount nouvelles opérations trouvées à importer.\nDoublons ignorés : $duplicates\nLignes ignorées : $skipped';
  }

  @override
  String csvImportedSuccessSnack(Object count) {
    return '$count opérations importées avec succès !';
  }

  @override
  String accountTransferInfoDialog(Object date) {
    return 'Virement entre comptes du $date.\nSi vous le supprimez, les soldes des deux comptes seront mis à jour automatiquement.';
  }

  @override
  String savingsTransferInfoDialog(Object date) {
    return 'Virement tirelire du $date.\nSi vous le supprimez, le solde de la tirelire sera restauré automatiquement.';
  }

  @override
  String get savingsHeroHint =>
      'Chaque dépôt transfère l\'argent de votre compte vers la tirelire sans compter comme une dépense dans les statistiques.';

  @override
  String get noSavingsSubtitle =>
      'Créez des tirelires séparées (ex. Fonds d\'urgence, Vacances) et déplacez des fonds en un geste.';

  @override
  String goalAmountLabel(Object amount) {
    return 'Objectif : $amount';
  }

  @override
  String percentReachedLabel(Object pct) {
    return '$pct% atteint';
  }

  @override
  String depositToPotTitle(Object pot) {
    return 'Déposer dans $pot';
  }

  @override
  String withdrawFromPotTitle(Object pot) {
    return 'Retirer de $pot';
  }

  @override
  String depositTransferDesc(Object account, Object pot) {
    return 'L\'argent sera transféré de $account vers $pot.';
  }

  @override
  String withdrawTransferDesc(Object pot, Object account) {
    return 'L\'argent sera renvoyé de $pot vers $account.';
  }

  @override
  String get editPotTitle => 'Modifier la Tirelire';

  @override
  String get nameRequiredLabel => 'Nom *';

  @override
  String get potNameHint => 'Ex. Fonds d\'urgence, Livret';

  @override
  String currentBalanceWithSymbol(Object symbol) {
    return 'Solde actuel ($symbol)';
  }

  @override
  String optionalGoalWithSymbol(Object symbol) {
    return 'Objectif facultatif ($symbol)';
  }

  @override
  String get leaveEmptyIfNotNeeded => 'Laisser vide si inutile';

  @override
  String get iconLabel => 'Icône';

  @override
  String get colorLabel => 'Couleur';

  @override
  String get deletePotTitle => 'Supprimer la tirelire';

  @override
  String deletePotConfirm(Object name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String singleInstallmentAmountWithSymbol(Object symbol) {
    return 'Montant d\'une échéance ($symbol)';
  }

  @override
  String get transferExplanation =>
      'Le virement déplace des fonds entre vos comptes sans modifier vos dépenses, revenus ou budgets.';

  @override
  String get expenseTitleHint => 'Ex. Supermarché, Loyer, PayPal 4x';

  @override
  String get incomeTitleHint => 'Ex. Salaire, Remboursement';

  @override
  String get enterTitleError => 'Saisissez un titre';

  @override
  String get fixedSwitchEditSubtitle => 'Marquer comme dépense fixe';

  @override
  String get fixedSwitchNewSubtitle =>
      'Récurrente chaque mois ou divisée en N échéances';

  @override
  String get futureReminderTitle => 'Rappel de dépense future';

  @override
  String get futureReminderDisabledSubtitle =>
      'Aucune alerte avant la date choisie';

  @override
  String futureReminderScheduledSubtitle(Object date, Object time) {
    return 'Notification le $date à $time + alerte sur l\'Accueil';
  }

  @override
  String get futureReminderHomeOnlySubtitle =>
      'Alerte visible sur l\'écran d\'Accueil';

  @override
  String get reminderLeadTimeShort => 'Délai du rappel';

  @override
  String get totalInstallmentsShort => 'Nombre total d\'échéances';

  @override
  String installmentTotalClosedSummary(
    Object total,
    Object count,
    Object unit,
    Object single,
  ) {
    return 'Total : $total ($count $unit de $single). Se clôture automatiquement à la dernière échéance.';
  }

  @override
  String get installmentDurationSummarySingle =>
      'Dure exactement 1 mois et se clôture automatiquement.';

  @override
  String installmentDurationSummaryPlural(Object count) {
    return 'Dure exactement $count mois et se clôture automatiquement.';
  }

  @override
  String get reserveAllShortSubtitleOn =>
      'Bloque immédiatement toutes les échéances restantes sur le solde disponible';

  @override
  String get reserveAllShortSubtitleOff =>
      'Ne déduit que l\'échéance du mois en cours';

  @override
  String repeatsPeriodicSummary(Object unit, Object date) {
    return 'Se répétera $unit ($date)';
  }

  @override
  String repeatsMonthlyDaySummary(Object day) {
    return 'Se répétera chaque mois le jour $day jusqu\'à désactivation.';
  }

  @override
  String get alreadyPaidSubtitleYes =>
      'Enregistre le paiement immédiatement sur le compte';

  @override
  String get alreadyPaidSubtitleNo =>
      'La place en attente dans l\'onglet Fixes pour ce mois';

  @override
  String get realBalanceHelper =>
      'Saisissez le solde réel affiché aujourd\'hui sur cette carte/compte :';

  @override
  String get initialBalanceHelper =>
      'Solde de départ historique avant les opérations enregistrées :';

  @override
  String get newAccountDialogTitle => 'Nouveau Compte / Carte';

  @override
  String get editAccountDialogTitle => 'Modifier le Compte';

  @override
  String get accountNameRequiredLabel => 'Nom du compte *';

  @override
  String get accountNameHint => 'Ex. BoursoBank, Revolut, Carte, Espèces';

  @override
  String realBalanceTodayWithSymbol(Object symbol) {
    return 'Solde réel aujourd\'hui ($symbol)';
  }

  @override
  String get defaultAccountTitle => 'Compte par défaut';

  @override
  String get defaultAccountSubtitle =>
      'Utilisé par défaut pour les notifications bancaires et nouvelles dépenses';

  @override
  String get deleteAccountTitle => 'Supprimer le compte';

  @override
  String deleteAccountConfirm(Object name) {
    return 'Supprimer « $name » ?\nLes opérations et dépenses fixes liées seront déplacées vers le compte par défaut.';
  }

  @override
  String get transferDialogDesc =>
      'Transférez de l\'argent entre deux comptes sans le compter comme dépense ou revenu.';

  @override
  String get transferBtn => 'Transférer';

  @override
  String currentBalanceColon(Object amount) {
    return 'Solde actuel : $amount';
  }

  @override
  String get setBalanceTooltip => 'Définir le solde';

  @override
  String get addAccountSubtitle =>
      'Gérez plusieurs comptes bancaires, cartes ou espèces';

  @override
  String get transferAccountsSubtitle =>
      'Déplacez des fonds d\'un compte à l\'autre sans les compter comme dépense';

  @override
  String get sectionApplePay => 'Automatisation Apple Pay & Règles';

  @override
  String get applePayAutomationTitle => 'Automatisation Apple Pay (Raccourcis)';

  @override
  String get applePayAutomationSubtitle =>
      'Enregistre automatiquement chaque paiement Apple Pay en arrière-plan, 100 % hors ligne (iOS 16+)';

  @override
  String get learnedMerchantRulesTitle => 'Règles commerçants apprises';

  @override
  String learnedRulesApplePaySubtitle(Object count) {
    return '$count règles utilisées pour Apple Pay et l\'import CSV';
  }

  @override
  String learnedRulesAutoSubtitle(Object count) {
    return '$count règles utilisées pour catégoriser notifications et CSV';
  }

  @override
  String get sectionBankSyncFull =>
      'Synchronisation Notifications Bancaires (Universelle)';

  @override
  String get bankPermissionNotGrantedTitle =>
      'Autorisation notifications bancaires inactive';

  @override
  String get bankPermissionGrantedTitle =>
      'Accès aux notifications Android actif';

  @override
  String get bankPermissionNotGrantedSubtitle =>
      'Touchez pour activer BankTracker dans les paramètres Android.';

  @override
  String get bankPermissionGrantedSubtitle =>
      'BankTracker écoute localement les notifications des apps sélectionnées.';

  @override
  String get bankListenerDisconnectedSubtitle =>
      'Autorisation active mais Android/MIUI a déconnecté le service. Touchez Reconnecter et activez Démarrage auto.';

  @override
  String get enableBtn => 'Activer';

  @override
  String get autostartBatterySubtitle =>
      'Sur Xiaomi/MIUI activez Démarrage auto et réglez Économie d\'énergie sur « Aucune restriction »';

  @override
  String get publicEditionTitle => 'Édition Publique';

  @override
  String get publicEditionSubtitle =>
      'Cette édition ne demande pas l\'autorisation sensible de lecture des notifications. Vous pouvez utiliser l\'Import CSV, la Sauvegarde JSON et le Simulateur.';

  @override
  String get autoCaptureBankNotifTitle =>
      'Capture auto des notifications bancaires';

  @override
  String get autoCaptureBankNotifSubtitle =>
      'Reconnaît aussi bien les paiements (dépenses) que les virements reçus (revenus) de toute banque';

  @override
  String get monitoredAppsTitle => 'Apps bancaires et wallets surveillés';

  @override
  String monitoredAppsSubtitle(Object count) {
    return '$count apps sélectionnées (Revolut, BoursoBank, PayPal, Wallet...)';
  }

  @override
  String get simulateNotifTitle =>
      'Simuler / Tester la lecture de notification';

  @override
  String get simulateNotifSubtitle =>
      'Collez le texte d\'une notification bancaire pour tester sa reconnaissance';

  @override
  String categoriesActiveSubtitle(Object count) {
    return '$count catégories actives (créer, modifier ou supprimer)';
  }

  @override
  String get exportBackupSubtitle =>
      'Sauvegardez tout pour transférer ou restaurer vos données sur Android et iPhone';

  @override
  String backupSavedSnack(Object path) {
    return 'Sauvegarde enregistrée : $path';
  }

  @override
  String get restoreBackupSubtitle =>
      'Remplace les données actuelles par un fichier de sauvegarde BankTracker';

  @override
  String get backupRestoredSnack => 'Sauvegarde restaurée avec succès !';

  @override
  String get noValidBackupSelectedSnack =>
      'Aucune sauvegarde valide sélectionnée.';

  @override
  String get exportCsvSubtitle => 'Compatible avec Excel et LibreOffice Calc';

  @override
  String csvExportedSnack(Object path) {
    return 'CSV exporté : $path';
  }

  @override
  String get loadDemoSubtitle =>
      'Remplit des comptes, dépenses fixes, tirelires et graphiques de démo';

  @override
  String get demoDataLoadedSnack => 'Données de démo chargées !';

  @override
  String get offlinePrivateFooter => 'BankTracker • 100 % Hors ligne & Privé';

  @override
  String get applePayGuideTitle => 'Automatisation Apple Pay (iOS 16+)';

  @override
  String get applePayGuideIntro =>
      'iOS ne permet pas de lire les notifications bancaires, mais vous pouvez enregistrer automatiquement chaque paiement Apple Pay (iPhone et Apple Watch) en 30 secondes avec Raccourcis :';

  @override
  String get applePayGuideStep1 =>
      'Ouvrez l\'app Raccourcis sur iPhone → onglet Automatisation → touchez + → choisissez Transaction.';

  @override
  String get applePayGuideStep2 =>
      'Sélectionnez les cartes Apple Wallet à suivre, choisissez Exécuter immédiatement et touchez Suivant.';

  @override
  String get applePayGuideStep3 =>
      'Touchez Nouvelle automatisation vide → cherchez BankTracker → ajoutez l\'action Enregistrer dépense Apple Pay.';

  @override
  String get applePayGuideStep4 =>
      'Reliez les 3 champs à l\'entrée Transaction : Montant → Montant, Commerçant → Commerçant, Carte → Carte ou pass, puis touchez OK.';

  @override
  String get applePayGuideHowItWorks =>
      'Fonctionnement : chaque dépense est enregistrée immédiatement et silencieusement en arrière-plan. Si le nom de la carte correspond à l\'un de vos comptes (ex. Revolut), BankTracker le sélectionne automatiquement ; modifier le nom ou la catégorie d\'une dépense permet d\'enregistrer une règle pour la suite.';

  @override
  String get gotItBtn => 'Compris';

  @override
  String get notifSimulatorTitle => 'Simulateur de Notification Bancaire';

  @override
  String get notifTitleField => 'Titre de la notification';

  @override
  String get notifBodyField => 'Texte de la notification';

  @override
  String get processNowBtn => 'Traiter maintenant';

  @override
  String get notifAutoLoggedSnack =>
      'Reconnue et enregistrée automatiquement !';

  @override
  String get notifNoValidAmountSnack =>
      'Aucun montant valide reconnu dans la notification.';

  @override
  String get resetAllConfirmTitle => 'Réinitialiser toutes les données ?';

  @override
  String get resetAllConfirmContent =>
      'Toutes les opérations, dépenses fixes, tirelires et règles seront définitivement supprimées. Faites d\'abord une sauvegarde JSON si vous souhaitez les conserver.';

  @override
  String get resetAllBtn => 'Tout réinitialiser';

  @override
  String get monitoredAppsPageTitle => 'Apps Bancaires Surveillées';

  @override
  String get searchBankAppHint => 'Rechercher banque, wallet ou app...';

  @override
  String get loadInstalledAppsBtn =>
      'Charger toutes les apps installées sur le téléphone';

  @override
  String get preconfiguredBanksHeader => 'Banques & Wallets préconfigurés';

  @override
  String get otherInstalledAppsHeader => 'Autres apps installées';

  @override
  String get merchantRulesPageTitle => 'Règles Commerçants';

  @override
  String get merchantRulesEmptyHint =>
      'Lorsque vous modifiez le nom ou la catégorie d\'une dépense automatique et cochez « Mémoriser », BankTracker enregistre le commerçant ici pour le catégoriser automatiquement la fois suivante.';

  @override
  String merchantRuleSubtitle(Object pattern, Object category) {
    return 'Correspondance : « $pattern » → $category';
  }

  @override
  String get categoriesPageTitle => 'Catégories';

  @override
  String get newCategoryBtn => 'Nouvelle Catégorie';

  @override
  String get editCategoryTitle => 'Modifier Catégorie';

  @override
  String categoryBudgetSubtitle(Object expense, Object amount) {
    return '$expense • Budget variables : $amount/mois';
  }

  @override
  String categoryNoBudgetSubtitle(Object expense) {
    return '$expense • Aucun budget';
  }

  @override
  String get incomeCategorySwitch => 'Catégorie de revenu';

  @override
  String variableMonthlyBudgetField(Object symbol) {
    return 'Budget mensuel variables ($symbol, facultatif)';
  }

  @override
  String get variableBudgetHelper =>
      'Compte uniquement les dépenses variables (hors fixes)';

  @override
  String get monthlyBudgetTitle => 'Budget Mensuel Maximum';

  @override
  String get monthlyBudgetCardTitle => 'Budget Mensuel';

  @override
  String get monthlyBudgetRemainingLabel => 'Reste à dépenser';

  @override
  String monthlyBudgetOverspentLabel(Object amount) {
    return 'Dépassé de $amount';
  }

  @override
  String monthlyBudgetSpentOf(Object spent, Object budget) {
    return 'Dépensé $spent / $budget';
  }

  @override
  String monthlyBudgetDailyAllowance(Object amount) {
    return '$amount/jour';
  }

  @override
  String get monthlyBudgetModeAllTag => 'Fixes incluses';

  @override
  String get monthlyBudgetModeVariableTag => 'Variables seules';

  @override
  String get monthlyBudgetNotSetSubtitle =>
      'Non défini · Touchez pour fixer un plafond mensuel';

  @override
  String monthlyBudgetActiveSubtitle(Object amount, Object mode) {
    return '$amount/mois • $mode';
  }

  @override
  String monthlyBudgetAmountField(Object symbol) {
    return 'Budget mensuel maximum ($symbol)';
  }

  @override
  String get monthlyBudgetIncludeFixedTitle => 'Inclure les dépenses fixes';

  @override
  String get monthlyBudgetIncludeFixedOnSubtitle =>
      'Inclut dépenses variables + fixes payées ce mois';

  @override
  String get monthlyBudgetIncludeFixedOffSubtitle =>
      'Inclut uniquement les dépenses variables de ce mois';

  @override
  String get monthlyBudgetAlertsSwitchTitle =>
      'Alertes de seuil (80 % et 100 %)';

  @override
  String get monthlyBudgetAlertsSwitchSubtitle =>
      'Notification pop-up et alerte dans l\'app une fois par seuil et par mois';

  @override
  String get monthlyBudgetRemoveBtn => 'Désactiver';

  @override
  String monthlyBudgetWarningBanner(
    Object pct,
    Object spent,
    Object budget,
    Object remaining,
  ) {
    return 'Budget mensuel à $pct % : dépensé $spent sur $budget ($remaining restants)';
  }

  @override
  String monthlyBudgetExceededBanner(Object pct, Object overspent) {
    return 'Budget mensuel dépassé ($pct %) : dépassé de $overspent';
  }

  @override
  String get notifDiagnosticsTitle => 'Diagnostic des notifications';

  @override
  String get notifDiagnosticsSubtitle =>
      'Dernières notifications bancaires/wallet vues par le téléphone (local)';

  @override
  String get notifDiagnosticsEmpty =>
      'Aucune notification bancaire ou wallet reçue. Sur Samsung One UI, réglez la batterie sur « Non restreinte » et vérifiez l\'accès aux notifications.';

  @override
  String get notifDiagRedactedBadge => 'Masquée par Android 15';

  @override
  String get notifDiagUnmonitoredBadge => 'Non surveillée';

  @override
  String get notifDiagParsedOkBadge => 'Reconnue';

  @override
  String get notifDiagParserRejectedBadge => 'Ignorée';

  @override
  String get notifDiagRedactedHint =>
      'Android 15 / Samsung One UI 7 masque le contenu sensible aux apps hors Play Store. Débloquez via adb (RECEIVE_SENSITIVE_NOTIFICATIONS) ou utilisez Google Wallet / CSV.';

  @override
  String get notifDiagEnableAppBtn => 'Surveiller cette app';

  @override
  String get promptMissingAmountTitle => 'Rappel si le montant manque';

  @override
  String get promptMissingAmountSubtitle =>
      'Envoie une notification avec réponse rapide quand une alerte de paiement n\'indique pas le montant';

  @override
  String get notifDiagAmountlessPromptBadge => 'Sans montant (rappel)';
}

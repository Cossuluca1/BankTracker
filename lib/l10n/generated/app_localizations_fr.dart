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
  String get tooltipWifiSync => 'Sync Wi-Fi Locale (Android ↔ Linux)';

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
  String pendingBankNotificationsTitle(Object count) {
    return '$count notifications bancaires à confirmer';
  }

  @override
  String get pendingBankNotificationsSubtitle =>
      'Touchez pour confirmer en 1 geste et mémoriser la règle';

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
  String get inboxTooltip => 'Boîte notifications bancaires';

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
  String get sectionSyncBackup => 'Sync Wi-Fi Locale & Sauvegarde Hors Ligne';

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
  String get wifiSyncTitle =>
      'Synchroniser en Wi-Fi Local (iOS / Android ↔ Linux)';

  @override
  String get wifiSyncSubtitle =>
      'Reliez téléphone et PC sur le même Wi-Fi avec un code PIN à 6 chiffres (0 cloud)';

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
  String get inboxTitle => 'Notifications à Confirmer';

  @override
  String get inboxSubtitle =>
      'Confirmer apprend à l\'app à les enregistrer automatiquement la prochaine fois';

  @override
  String get inboxAllSynced => 'Tout est synchronisé !';

  @override
  String get inboxEmpty => 'Aucune notification bancaire en attente.';

  @override
  String get merchantTitleField => 'Commerçant / Titre';

  @override
  String get rememberMerchantCheckbox =>
      'Mémoriser le commerçant (ajout auto la prochaine fois)';

  @override
  String get wifiSyncScreenTitle => 'Sync Wi-Fi Locale';

  @override
  String get hostModeTab => 'Hôte (Recevoir)';

  @override
  String get clientModeTab => 'Client (Connecter)';

  @override
  String get startServerBtn => 'Démarrer Serveur Sync';

  @override
  String get stopServerBtn => 'Arrêter Serveur';

  @override
  String get syncNowBtn => 'Synchroniser';

  @override
  String get editBalanceTitle => 'Ajuster le Solde';

  @override
  String get realBalanceToday => 'Solde Réel Aujourd\'hui';

  @override
  String get initialBalanceLabel => 'Solde Initial';
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In it, this message translates to:
  /// **'BankTracker'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In it, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navFixed.
  ///
  /// In it, this message translates to:
  /// **'Fisse'**
  String get navFixed;

  /// No description provided for @navTransactions.
  ///
  /// In it, this message translates to:
  /// **'Movimenti'**
  String get navTransactions;

  /// No description provided for @navSavings.
  ///
  /// In it, this message translates to:
  /// **'Salvadanai'**
  String get navSavings;

  /// No description provided for @navAnalytics.
  ///
  /// In it, this message translates to:
  /// **'Analisi'**
  String get navAnalytics;

  /// No description provided for @tooltipWifiSync.
  ///
  /// In it, this message translates to:
  /// **'Sync Wi-Fi Locale (Android ↔ Linux)'**
  String get tooltipWifiSync;

  /// No description provided for @tooltipShowAmounts.
  ///
  /// In it, this message translates to:
  /// **'Mostra importi'**
  String get tooltipShowAmounts;

  /// No description provided for @tooltipHideAmounts.
  ///
  /// In it, this message translates to:
  /// **'Oscura importi'**
  String get tooltipHideAmounts;

  /// No description provided for @tooltipSettings.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni'**
  String get tooltipSettings;

  /// No description provided for @cancel.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get save;

  /// No description provided for @saveChanges.
  ///
  /// In it, this message translates to:
  /// **'Salva modifiche'**
  String get saveChanges;

  /// No description provided for @delete.
  ///
  /// In it, this message translates to:
  /// **'Elimina'**
  String get delete;

  /// No description provided for @close.
  ///
  /// In it, this message translates to:
  /// **'Chiudi'**
  String get close;

  /// No description provided for @confirm.
  ///
  /// In it, this message translates to:
  /// **'Conferma'**
  String get confirm;

  /// No description provided for @ignore.
  ///
  /// In it, this message translates to:
  /// **'Ignora'**
  String get ignore;

  /// No description provided for @edit.
  ///
  /// In it, this message translates to:
  /// **'Modifica'**
  String get edit;

  /// No description provided for @ok.
  ///
  /// In it, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @today.
  ///
  /// In it, this message translates to:
  /// **'Oggi'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In it, this message translates to:
  /// **'Ieri'**
  String get yesterday;

  /// No description provided for @all.
  ///
  /// In it, this message translates to:
  /// **'Tutti'**
  String get all;

  /// No description provided for @allAccounts.
  ///
  /// In it, this message translates to:
  /// **'Tutti i conti'**
  String get allAccounts;

  /// No description provided for @system.
  ///
  /// In it, this message translates to:
  /// **'Sistema'**
  String get system;

  /// No description provided for @light.
  ///
  /// In it, this message translates to:
  /// **'Chiaro'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In it, this message translates to:
  /// **'Scuro'**
  String get dark;

  /// No description provided for @manage.
  ///
  /// In it, this message translates to:
  /// **'Gestisci'**
  String get manage;

  /// No description provided for @seeAll.
  ///
  /// In it, this message translates to:
  /// **'Vedi tutti'**
  String get seeAll;

  /// No description provided for @newLabel.
  ///
  /// In it, this message translates to:
  /// **'Nuovo'**
  String get newLabel;

  /// No description provided for @defaultBadge.
  ///
  /// In it, this message translates to:
  /// **'Predefinito'**
  String get defaultBadge;

  /// No description provided for @notesOptional.
  ///
  /// In it, this message translates to:
  /// **'Note (opzionale)'**
  String get notesOptional;

  /// No description provided for @category.
  ///
  /// In it, this message translates to:
  /// **'Categoria'**
  String get category;

  /// No description provided for @accountCard.
  ///
  /// In it, this message translates to:
  /// **'Conto / Carta'**
  String get accountCard;

  /// No description provided for @amountWithSymbol.
  ///
  /// In it, this message translates to:
  /// **'Importo ({symbol})'**
  String amountWithSymbol(Object symbol);

  /// No description provided for @enterValidAmount.
  ///
  /// In it, this message translates to:
  /// **'Inserisci un importo valido > 0'**
  String get enterValidAmount;

  /// No description provided for @enterName.
  ///
  /// In it, this message translates to:
  /// **'Inserisci un nome'**
  String get enterName;

  /// No description provided for @previousMonth.
  ///
  /// In it, this message translates to:
  /// **'Mese precedente'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In it, this message translates to:
  /// **'Mese successivo'**
  String get nextMonth;

  /// No description provided for @newExpense.
  ///
  /// In it, this message translates to:
  /// **'Nuova Spesa'**
  String get newExpense;

  /// No description provided for @realSpendableBalance.
  ///
  /// In it, this message translates to:
  /// **'Saldo Spendibile Reale'**
  String get realSpendableBalance;

  /// No description provided for @availableStatus.
  ///
  /// In it, this message translates to:
  /// **'Disponibile'**
  String get availableStatus;

  /// No description provided for @underReserveStatus.
  ///
  /// In it, this message translates to:
  /// **'Sotto riserva'**
  String get underReserveStatus;

  /// No description provided for @monthIncome.
  ///
  /// In it, this message translates to:
  /// **'Entrate mese'**
  String get monthIncome;

  /// No description provided for @monthExpenses.
  ///
  /// In it, this message translates to:
  /// **'Spese mese'**
  String get monthExpenses;

  /// No description provided for @monthSurplus.
  ///
  /// In it, this message translates to:
  /// **'Avanzo mese'**
  String get monthSurplus;

  /// No description provided for @transfer.
  ///
  /// In it, this message translates to:
  /// **'Giroconto'**
  String get transfer;

  /// No description provided for @newAccount.
  ///
  /// In it, this message translates to:
  /// **'Nuovo conto'**
  String get newAccount;

  /// No description provided for @totalNetWorth.
  ///
  /// In it, this message translates to:
  /// **'Patrimonio Totale'**
  String get totalNetWorth;

  /// No description provided for @savingsPotsTitle.
  ///
  /// In it, this message translates to:
  /// **'Salvadanai'**
  String get savingsPotsTitle;

  /// No description provided for @dueSoonTitle.
  ///
  /// In it, this message translates to:
  /// **'In scadenza a breve'**
  String get dueSoonTitle;

  /// No description provided for @markPaid.
  ///
  /// In it, this message translates to:
  /// **'Segna pagata'**
  String get markPaid;

  /// No description provided for @plannedSuffix.
  ///
  /// In it, this message translates to:
  /// **'Programmata'**
  String get plannedSuffix;

  /// No description provided for @monthlyBudgetAlertTitle.
  ///
  /// In it, this message translates to:
  /// **'Avviso Budget Mensile'**
  String get monthlyBudgetAlertTitle;

  /// No description provided for @budgetExceededShort.
  ///
  /// In it, this message translates to:
  /// **'Superato'**
  String get budgetExceededShort;

  /// No description provided for @budgetNearLimitShort.
  ///
  /// In it, this message translates to:
  /// **'Quasi al limite'**
  String get budgetNearLimitShort;

  /// No description provided for @pendingBankNotificationsTitle.
  ///
  /// In it, this message translates to:
  /// **'{count} notifiche bancarie da confermare'**
  String pendingBankNotificationsTitle(Object count);

  /// No description provided for @pendingBankNotificationsSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Tocca per confermare in 1 tocco e insegnare la regola'**
  String get pendingBankNotificationsSubtitle;

  /// No description provided for @upcomingFixedTitle.
  ///
  /// In it, this message translates to:
  /// **'Prossime Spese Fisse'**
  String get upcomingFixedTitle;

  /// No description provided for @noFixedConfiguredHint.
  ///
  /// In it, this message translates to:
  /// **'Nessuna spesa fissa impostata. Aggiungile nella tab Fisse per proteggere il saldo reale.'**
  String get noFixedConfiguredHint;

  /// No description provided for @allFixedPaidThisMonth.
  ///
  /// In it, this message translates to:
  /// **'Tutte le spese fisse di questo mese sono già state saldate!'**
  String get allFixedPaidThisMonth;

  /// No description provided for @dueOnDate.
  ///
  /// In it, this message translates to:
  /// **'Scadenza {date}'**
  String dueOnDate(Object date);

  /// No description provided for @markPaidNowTooltip.
  ///
  /// In it, this message translates to:
  /// **'Segna come pagata ora'**
  String get markPaidNowTooltip;

  /// No description provided for @recentTransactions.
  ///
  /// In it, this message translates to:
  /// **'Ultimi Movimenti'**
  String get recentTransactions;

  /// No description provided for @noTransactionsYet.
  ///
  /// In it, this message translates to:
  /// **'Nessun movimento registrato'**
  String get noTransactionsYet;

  /// No description provided for @noTransactionsHint.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi la prima spesa o attiva la sincronizzazione notifiche bancarie nelle Impostazioni.'**
  String get noTransactionsHint;

  /// No description provided for @spendableNetOnlyPending.
  ///
  /// In it, this message translates to:
  /// **'Al netto delle spese fisse ancora in attesa questo mese ({amount})'**
  String spendableNetOnlyPending(Object amount);

  /// No description provided for @spendableNetPrefix.
  ///
  /// In it, this message translates to:
  /// **'Al netto di {parts}'**
  String spendableNetPrefix(Object parts);

  /// No description provided for @spendablePartPending.
  ///
  /// In it, this message translates to:
  /// **'fisse in attesa ({amount})'**
  String spendablePartPending(Object amount);

  /// No description provided for @spendablePartInstallments.
  ///
  /// In it, this message translates to:
  /// **'rate future bloccate ({amount})'**
  String spendablePartInstallments(Object amount);

  /// No description provided for @spendablePartPeriodic.
  ///
  /// In it, this message translates to:
  /// **'periodiche ≤40gg ({amount})'**
  String spendablePartPeriodic(Object amount);

  /// No description provided for @spendablePartFuture.
  ///
  /// In it, this message translates to:
  /// **'spese future ≤40gg ({amount})'**
  String spendablePartFuture(Object amount);

  /// No description provided for @fixedAndInstallmentsTitle.
  ///
  /// In it, this message translates to:
  /// **'Spese Fisse & Rate'**
  String get fixedAndInstallmentsTitle;

  /// No description provided for @newFixed.
  ///
  /// In it, this message translates to:
  /// **'Nuova Fissa'**
  String get newFixed;

  /// No description provided for @monthlyFixedCommitment.
  ///
  /// In it, this message translates to:
  /// **'Impegno Fisso Mensile'**
  String get monthlyFixedCommitment;

  /// No description provided for @activeCountBadge.
  ///
  /// In it, this message translates to:
  /// **'{count} attive'**
  String activeCountBadge(Object count);

  /// No description provided for @dueThisMonthPill.
  ///
  /// In it, this message translates to:
  /// **'Da pagare mese'**
  String get dueThisMonthPill;

  /// No description provided for @periodicReservePill.
  ///
  /// In it, this message translates to:
  /// **'Periodiche ≤40gg'**
  String get periodicReservePill;

  /// No description provided for @installmentsAndPeriodicPill.
  ///
  /// In it, this message translates to:
  /// **'Rate + Period. ≤40gg'**
  String get installmentsAndPeriodicPill;

  /// No description provided for @futureInstallmentsReservePill.
  ///
  /// In it, this message translates to:
  /// **'Riserva rate future'**
  String get futureInstallmentsReservePill;

  /// No description provided for @totalReservedOnSpendable.
  ///
  /// In it, this message translates to:
  /// **'Totale bloccato sul Saldo Spendibile: {amount}'**
  String totalReservedOnSpendable(Object amount);

  /// No description provided for @noFixedEmptyTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessuna spesa fissa configurata'**
  String get noFixedEmptyTitle;

  /// No description provided for @noFixedEmptySubtitle.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi spese ricorrenti (mensili, bimestrali, trimestrali, semestrali o annuali) oppure piani A Rate per proteggere il saldo reale.'**
  String get noFixedEmptySubtitle;

  /// No description provided for @upcomingPeriodicSection.
  ///
  /// In it, this message translates to:
  /// **'Prossime scadenze periodiche ({count})'**
  String upcomingPeriodicSection(Object count);

  /// No description provided for @completedInstallmentsTitle.
  ///
  /// In it, this message translates to:
  /// **'Rate Completate ({count})'**
  String completedInstallmentsTitle(Object count);

  /// No description provided for @completedInstallmentsSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Piani a rate conclusi — non incidono più sul saldo'**
  String get completedInstallmentsSubtitle;

  /// No description provided for @freqMonthly.
  ///
  /// In it, this message translates to:
  /// **'Mensile'**
  String get freqMonthly;

  /// No description provided for @freqBimonthly.
  ///
  /// In it, this message translates to:
  /// **'Bimestrale'**
  String get freqBimonthly;

  /// No description provided for @freqQuarterly.
  ///
  /// In it, this message translates to:
  /// **'Trimestrale'**
  String get freqQuarterly;

  /// No description provided for @freqSemiannual.
  ///
  /// In it, this message translates to:
  /// **'Semestrale'**
  String get freqSemiannual;

  /// No description provided for @freqAnnual.
  ///
  /// In it, this message translates to:
  /// **'Annuale'**
  String get freqAnnual;

  /// No description provided for @unitMonthly.
  ///
  /// In it, this message translates to:
  /// **'ogni mese'**
  String get unitMonthly;

  /// No description provided for @unitBimonthly.
  ///
  /// In it, this message translates to:
  /// **'ogni 2 mesi'**
  String get unitBimonthly;

  /// No description provided for @unitQuarterly.
  ///
  /// In it, this message translates to:
  /// **'ogni 3 mesi'**
  String get unitQuarterly;

  /// No description provided for @unitSemiannual.
  ///
  /// In it, this message translates to:
  /// **'ogni 6 mesi'**
  String get unitSemiannual;

  /// No description provided for @unitAnnual.
  ///
  /// In it, this message translates to:
  /// **'ogni anno'**
  String get unitAnnual;

  /// No description provided for @unitPerMonthInstallment.
  ///
  /// In it, this message translates to:
  /// **'al mese'**
  String get unitPerMonthInstallment;

  /// No description provided for @dayNumber.
  ///
  /// In it, this message translates to:
  /// **'Giorno {day}'**
  String dayNumber(Object day);

  /// No description provided for @installmentPlanProgress.
  ///
  /// In it, this message translates to:
  /// **'Piano a Rate ({paid}/{total} pagate)'**
  String installmentPlanProgress(Object paid, Object total);

  /// No description provided for @recurringMonthlyTitle.
  ///
  /// In it, this message translates to:
  /// **'Ricorrente ogni mese'**
  String get recurringMonthlyTitle;

  /// No description provided for @recurringMonthlySubtitle.
  ///
  /// In it, this message translates to:
  /// **'Si ripete ogni mese senza scadenza'**
  String get recurringMonthlySubtitle;

  /// No description provided for @periodicWithin40Subtitle.
  ///
  /// In it, this message translates to:
  /// **'Tra {days} giorni — già riservata sullo Spendibile (≤40gg)'**
  String periodicWithin40Subtitle(Object days);

  /// No description provided for @periodicFarSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Si ripete {unit} • non incide sullo Spendibile finché ≤40gg'**
  String periodicFarSubtitle(Object unit);

  /// No description provided for @periodicDueThisMonthSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Scade questo mese ({unit})'**
  String periodicDueThisMonthSubtitle(Object unit);

  /// No description provided for @switchToInstallments.
  ///
  /// In it, this message translates to:
  /// **'Passa a rate'**
  String get switchToInstallments;

  /// No description provided for @paidEarlyTag.
  ///
  /// In it, this message translates to:
  /// **'Pagata in anticipo'**
  String get paidEarlyTag;

  /// No description provided for @paidThisMonthTag.
  ///
  /// In it, this message translates to:
  /// **'Pagata questo mese'**
  String get paidThisMonthTag;

  /// No description provided for @reservedTag.
  ///
  /// In it, this message translates to:
  /// **'Riservata • {date}'**
  String reservedTag(Object date);

  /// No description provided for @expectedOnTag.
  ///
  /// In it, this message translates to:
  /// **'Prevista il {date}'**
  String expectedOnTag(Object date);

  /// No description provided for @autoTag.
  ///
  /// In it, this message translates to:
  /// **'Auto'**
  String get autoTag;

  /// No description provided for @remindSameDayTag.
  ///
  /// In it, this message translates to:
  /// **'Avviso stesso giorno'**
  String get remindSameDayTag;

  /// No description provided for @remindDaysBeforeTag.
  ///
  /// In it, this message translates to:
  /// **'Avviso -{days}gg'**
  String remindDaysBeforeTag(Object days);

  /// No description provided for @registerInstallmentBtn.
  ///
  /// In it, this message translates to:
  /// **'Registra rata {next}/{total}'**
  String registerInstallmentBtn(Object next, Object total);

  /// No description provided for @registerEarlyBtn.
  ///
  /// In it, this message translates to:
  /// **'Registra in anticipo'**
  String get registerEarlyBtn;

  /// No description provided for @registerNowBtn.
  ///
  /// In it, this message translates to:
  /// **'Registra ora'**
  String get registerNowBtn;

  /// No description provided for @deleteFixedTitle.
  ///
  /// In it, this message translates to:
  /// **'Elimina spesa fissa'**
  String get deleteFixedTitle;

  /// No description provided for @deleteFixedContent.
  ///
  /// In it, this message translates to:
  /// **'Rimuovere \"{title}\"?\nLe transazioni già registrate resteranno nello storico.'**
  String deleteFixedContent(Object title);

  /// No description provided for @installmentWordSingular.
  ///
  /// In it, this message translates to:
  /// **'rata'**
  String get installmentWordSingular;

  /// No description provided for @installmentWordPlural.
  ///
  /// In it, this message translates to:
  /// **'rate'**
  String get installmentWordPlural;

  /// No description provided for @editFixedTitle.
  ///
  /// In it, this message translates to:
  /// **'Modifica Spesa Fissa'**
  String get editFixedTitle;

  /// No description provided for @newFixedTitle.
  ///
  /// In it, this message translates to:
  /// **'Nuova Spesa Fissa'**
  String get newFixedTitle;

  /// No description provided for @recurringModeLabel.
  ///
  /// In it, this message translates to:
  /// **'Ricorrente'**
  String get recurringModeLabel;

  /// No description provided for @installmentsModeLabel.
  ///
  /// In it, this message translates to:
  /// **'A Rate (N mesi)'**
  String get installmentsModeLabel;

  /// No description provided for @frequencyLabel.
  ///
  /// In it, this message translates to:
  /// **'Frequenza'**
  String get frequencyLabel;

  /// No description provided for @periodicNoSinkingInfo.
  ///
  /// In it, this message translates to:
  /// **'Nessun accantonamento frazionato: pesa sullo Spendibile nel mese di scadenza o entro 40 giorni prima.'**
  String get periodicNoSinkingInfo;

  /// No description provided for @nextDueDateLabel.
  ///
  /// In it, this message translates to:
  /// **'Prossima data di scadenza'**
  String get nextDueDateLabel;

  /// No description provided for @monthlyChargeDay.
  ///
  /// In it, this message translates to:
  /// **'Giorno di addebito mensile'**
  String get monthlyChargeDay;

  /// No description provided for @chargeAccount.
  ///
  /// In it, this message translates to:
  /// **'Conto di addebito'**
  String get chargeAccount;

  /// No description provided for @totalInstallmentsLabel.
  ///
  /// In it, this message translates to:
  /// **'Numero totale di rate (mesi)'**
  String get totalInstallmentsLabel;

  /// No description provided for @alreadyPaidBeforeToday.
  ///
  /// In it, this message translates to:
  /// **'Rate già pagate prima di oggi'**
  String get alreadyPaidBeforeToday;

  /// No description provided for @reserveAllRemainingTitle.
  ///
  /// In it, this message translates to:
  /// **'Blocca tutte le rate residue dal Saldo Spendibile'**
  String get reserveAllRemainingTitle;

  /// No description provided for @autoInsertTitle.
  ///
  /// In it, this message translates to:
  /// **'Auto-inserimento a scadenza'**
  String get autoInsertTitle;

  /// No description provided for @autoInsertSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Se la notifica bancaria arriva prima, evita il duplicato'**
  String get autoInsertSubtitle;

  /// No description provided for @reminderNotifTitle.
  ///
  /// In it, this message translates to:
  /// **'Notifica promemoria'**
  String get reminderNotifTitle;

  /// No description provided for @reminderAdvanceLabel.
  ///
  /// In it, this message translates to:
  /// **'Anticipo promemoria'**
  String get reminderAdvanceLabel;

  /// No description provided for @advSameDay.
  ///
  /// In it, this message translates to:
  /// **'Il giorno stesso'**
  String get advSameDay;

  /// No description provided for @advOneDay.
  ///
  /// In it, this message translates to:
  /// **'1 giorno prima'**
  String get advOneDay;

  /// No description provided for @advDaysBefore.
  ///
  /// In it, this message translates to:
  /// **'{days} giorni prima'**
  String advDaysBefore(Object days);

  /// No description provided for @bankKeywordDedup.
  ///
  /// In it, this message translates to:
  /// **'Parola chiave banca per deduplicazione (opzionale)'**
  String get bankKeywordDedup;

  /// No description provided for @expenseLabel.
  ///
  /// In it, this message translates to:
  /// **'Uscita'**
  String get expenseLabel;

  /// No description provided for @incomeLabel.
  ///
  /// In it, this message translates to:
  /// **'Entrata'**
  String get incomeLabel;

  /// No description provided for @editExpenseTitle.
  ///
  /// In it, this message translates to:
  /// **'Modifica Spesa'**
  String get editExpenseTitle;

  /// No description provided for @editIncomeTitle.
  ///
  /// In it, this message translates to:
  /// **'Modifica Entrata'**
  String get editIncomeTitle;

  /// No description provided for @newIncomeTitle.
  ///
  /// In it, this message translates to:
  /// **'Nuova Entrata'**
  String get newIncomeTitle;

  /// No description provided for @transferBetweenAccountsTitle.
  ///
  /// In it, this message translates to:
  /// **'Giroconto tra Conti'**
  String get transferBetweenAccountsTitle;

  /// No description provided for @fromAccount.
  ///
  /// In it, this message translates to:
  /// **'Da conto'**
  String get fromAccount;

  /// No description provided for @toAccount.
  ///
  /// In it, this message translates to:
  /// **'A conto'**
  String get toAccount;

  /// No description provided for @saveExpenseBtn.
  ///
  /// In it, this message translates to:
  /// **'Salva Spesa'**
  String get saveExpenseBtn;

  /// No description provided for @saveIncomeBtn.
  ///
  /// In it, this message translates to:
  /// **'Salva Entrata'**
  String get saveIncomeBtn;

  /// No description provided for @confirmTransferBtn.
  ///
  /// In it, this message translates to:
  /// **'Conferma Giroconto'**
  String get confirmTransferBtn;

  /// No description provided for @fixedExpenseSwitch.
  ///
  /// In it, this message translates to:
  /// **'Spesa Fissa / Ricorrente'**
  String get fixedExpenseSwitch;

  /// No description provided for @alreadyPaidThisMonth.
  ///
  /// In it, this message translates to:
  /// **'Già pagata questo mese'**
  String get alreadyPaidThisMonth;

  /// No description provided for @firstInstallmentAlreadyPaid.
  ///
  /// In it, this message translates to:
  /// **'1ª rata già pagata questo mese'**
  String get firstInstallmentAlreadyPaid;

  /// No description provided for @deleteTransactionTitle.
  ///
  /// In it, this message translates to:
  /// **'Elimina movimento'**
  String get deleteTransactionTitle;

  /// No description provided for @deleteTransactionConfirm.
  ///
  /// In it, this message translates to:
  /// **'Vuoi eliminare \"{title}\"?'**
  String deleteTransactionConfirm(Object title);

  /// No description provided for @merchantTitleLabel.
  ///
  /// In it, this message translates to:
  /// **'Titolo / Esercente *'**
  String get merchantTitleLabel;

  /// No description provided for @dateLabel.
  ///
  /// In it, this message translates to:
  /// **'Data'**
  String get dateLabel;

  /// No description provided for @searchMerchantHint.
  ///
  /// In it, this message translates to:
  /// **'Cerca esercente o categoria...'**
  String get searchMerchantHint;

  /// No description provided for @filterExpenses.
  ///
  /// In it, this message translates to:
  /// **'Uscite'**
  String get filterExpenses;

  /// No description provided for @filterVariable.
  ///
  /// In it, this message translates to:
  /// **'Variabili'**
  String get filterVariable;

  /// No description provided for @filterFixed.
  ///
  /// In it, this message translates to:
  /// **'Fisse'**
  String get filterFixed;

  /// No description provided for @filterIncome.
  ///
  /// In it, this message translates to:
  /// **'Entrate'**
  String get filterIncome;

  /// No description provided for @filterSavings.
  ///
  /// In it, this message translates to:
  /// **'Salvadanai'**
  String get filterSavings;

  /// No description provided for @netLabel.
  ///
  /// In it, this message translates to:
  /// **'Netto: {amount}'**
  String netLabel(Object amount);

  /// No description provided for @txCountLabel.
  ///
  /// In it, this message translates to:
  /// **'{count} movimenti'**
  String txCountLabel(Object count);

  /// No description provided for @noTxThisMonth.
  ///
  /// In it, this message translates to:
  /// **'Nessun movimento in questo mese'**
  String get noTxThisMonth;

  /// No description provided for @importCsvTooltip.
  ///
  /// In it, this message translates to:
  /// **'Importa estratto conto CSV'**
  String get importCsvTooltip;

  /// No description provided for @inboxTooltip.
  ///
  /// In it, this message translates to:
  /// **'Inbox notifiche bancarie'**
  String get inboxTooltip;

  /// No description provided for @confirmCsvTitle.
  ///
  /// In it, this message translates to:
  /// **'Conferma Importazione CSV'**
  String get confirmCsvTitle;

  /// No description provided for @importBtn.
  ///
  /// In it, this message translates to:
  /// **'Importa'**
  String get importBtn;

  /// No description provided for @fixedBadge.
  ///
  /// In it, this message translates to:
  /// **'Fissa'**
  String get fixedBadge;

  /// No description provided for @reminderBadge.
  ///
  /// In it, this message translates to:
  /// **'Promemoria'**
  String get reminderBadge;

  /// No description provided for @deletedSnack.
  ///
  /// In it, this message translates to:
  /// **'\"{title}\" eliminata'**
  String deletedSnack(Object title);

  /// No description provided for @savingsTitle.
  ///
  /// In it, this message translates to:
  /// **'Salvadanai & Risparmi'**
  String get savingsTitle;

  /// No description provided for @newPotBtn.
  ///
  /// In it, this message translates to:
  /// **'Nuovo Salvadanaio'**
  String get newPotBtn;

  /// No description provided for @totalSavingsLabel.
  ///
  /// In it, this message translates to:
  /// **'Totale Risparmi'**
  String get totalSavingsLabel;

  /// No description provided for @depositBtn.
  ///
  /// In it, this message translates to:
  /// **'Versa'**
  String get depositBtn;

  /// No description provided for @withdrawBtn.
  ///
  /// In it, this message translates to:
  /// **'Preleva'**
  String get withdrawBtn;

  /// No description provided for @noSavingsTitle.
  ///
  /// In it, this message translates to:
  /// **'Nessun salvadanaio ancora'**
  String get noSavingsTitle;

  /// No description provided for @analyticsTitle.
  ///
  /// In it, this message translates to:
  /// **'Analisi & Trend'**
  String get analyticsTitle;

  /// No description provided for @incomeVsExpenses.
  ///
  /// In it, this message translates to:
  /// **'Entrate vs Uscite'**
  String get incomeVsExpenses;

  /// No description provided for @fixedVsVariable.
  ///
  /// In it, this message translates to:
  /// **'Fisse vs Variabili'**
  String get fixedVsVariable;

  /// No description provided for @monthlyBudgetsTitle.
  ///
  /// In it, this message translates to:
  /// **'Budget Mensili (Spese Variabili)'**
  String get monthlyBudgetsTitle;

  /// No description provided for @categoriesBreakdown.
  ///
  /// In it, this message translates to:
  /// **'Spese per Categoria'**
  String get categoriesBreakdown;

  /// No description provided for @topMerchantsTitle.
  ///
  /// In it, this message translates to:
  /// **'Top Esercenti'**
  String get topMerchantsTitle;

  /// No description provided for @netWorthTrendTitle.
  ///
  /// In it, this message translates to:
  /// **'Andamento Patrimonio Totale'**
  String get netWorthTrendTitle;

  /// No description provided for @noDataThisMonth.
  ///
  /// In it, this message translates to:
  /// **'Nessun dato per questo mese'**
  String get noDataThisMonth;

  /// No description provided for @settingsTitle.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni'**
  String get settingsTitle;

  /// No description provided for @sectionAccounts.
  ///
  /// In it, this message translates to:
  /// **'Conti & Carte'**
  String get sectionAccounts;

  /// No description provided for @sectionBankSync.
  ///
  /// In it, this message translates to:
  /// **'Notifiche Bancarie Android'**
  String get sectionBankSync;

  /// No description provided for @sectionCategories.
  ///
  /// In it, this message translates to:
  /// **'Categorie & Budget'**
  String get sectionCategories;

  /// No description provided for @sectionAppearance.
  ///
  /// In it, this message translates to:
  /// **'Aspetto, Lingua, Privacy & Promemoria'**
  String get sectionAppearance;

  /// No description provided for @sectionSyncBackup.
  ///
  /// In it, this message translates to:
  /// **'Sync Wi-Fi Locale & Backup Offline'**
  String get sectionSyncBackup;

  /// No description provided for @sectionData.
  ///
  /// In it, this message translates to:
  /// **'Dati & Test'**
  String get sectionData;

  /// No description provided for @appThemeLabel.
  ///
  /// In it, this message translates to:
  /// **'Tema app'**
  String get appThemeLabel;

  /// No description provided for @languageLabel.
  ///
  /// In it, this message translates to:
  /// **'Lingua'**
  String get languageLabel;

  /// No description provided for @languageSystemSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Segue la lingua del dispositivo'**
  String get languageSystemSubtitle;

  /// No description provided for @currencyLabel.
  ///
  /// In it, this message translates to:
  /// **'Valuta'**
  String get currencyLabel;

  /// No description provided for @currencySubtitle.
  ///
  /// In it, this message translates to:
  /// **'Solo visualizzazione, nessuna conversione di cambio'**
  String get currencySubtitle;

  /// No description provided for @discreetModeTitle.
  ///
  /// In it, this message translates to:
  /// **'Modalità discreta'**
  String get discreetModeTitle;

  /// No description provided for @discreetModeSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Oscura gli importi in {symbol} in tutta l\'app'**
  String discreetModeSubtitle(Object symbol);

  /// No description provided for @reminderTimeTitle.
  ///
  /// In it, this message translates to:
  /// **'Orario notifiche promemoria'**
  String get reminderTimeTitle;

  /// No description provided for @reminderTimeSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Spese fisse e future alle {time}'**
  String reminderTimeSubtitle(Object time);

  /// No description provided for @sendTestNotification.
  ///
  /// In it, this message translates to:
  /// **'Invia notifica promemoria di prova'**
  String get sendTestNotification;

  /// No description provided for @testNotificationSent.
  ///
  /// In it, this message translates to:
  /// **'Notifica di prova inviata!'**
  String get testNotificationSent;

  /// No description provided for @addAccountCard.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi conto / carta'**
  String get addAccountCard;

  /// No description provided for @transferBetweenAccountsItem.
  ///
  /// In it, this message translates to:
  /// **'Giroconto tra conti'**
  String get transferBetweenAccountsItem;

  /// No description provided for @manageCategoriesTitle.
  ///
  /// In it, this message translates to:
  /// **'Gestisci categorie e budget variabili'**
  String get manageCategoriesTitle;

  /// No description provided for @wifiSyncTitle.
  ///
  /// In it, this message translates to:
  /// **'Sincronizza via Wi-Fi Locale (iOS / Android ↔ Linux)'**
  String get wifiSyncTitle;

  /// No description provided for @wifiSyncSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Collega telefono e PC sullo stesso Wi-Fi con PIN a 6 cifre (0 cloud)'**
  String get wifiSyncSubtitle;

  /// No description provided for @exportBackupJson.
  ///
  /// In it, this message translates to:
  /// **'Esporta Backup Completo (JSON)'**
  String get exportBackupJson;

  /// No description provided for @restoreBackupJson.
  ///
  /// In it, this message translates to:
  /// **'Ripristina Backup (JSON)'**
  String get restoreBackupJson;

  /// No description provided for @exportCsv.
  ///
  /// In it, this message translates to:
  /// **'Esporta Movimenti (CSV Excel)'**
  String get exportCsv;

  /// No description provided for @loadDemoData.
  ///
  /// In it, this message translates to:
  /// **'Carica dati dimostrativi'**
  String get loadDemoData;

  /// No description provided for @resetAllData.
  ///
  /// In it, this message translates to:
  /// **'Azzera tutti i dati'**
  String get resetAllData;

  /// No description provided for @listenerDisconnectedWarning.
  ///
  /// In it, this message translates to:
  /// **'Servizio notifiche scollegato'**
  String get listenerDisconnectedWarning;

  /// No description provided for @reconnectBtn.
  ///
  /// In it, this message translates to:
  /// **'Ricollega'**
  String get reconnectBtn;

  /// No description provided for @autostartBatteryBtn.
  ///
  /// In it, this message translates to:
  /// **'Avvio automatico / Batteria'**
  String get autostartBatteryBtn;

  /// No description provided for @inboxTitle.
  ///
  /// In it, this message translates to:
  /// **'Notifiche Bancarie da Confermare'**
  String get inboxTitle;

  /// No description provided for @inboxSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Confermando insegni all\'app a registrarle in automatico la prossima volta'**
  String get inboxSubtitle;

  /// No description provided for @inboxAllSynced.
  ///
  /// In it, this message translates to:
  /// **'Tutto sincronizzato!'**
  String get inboxAllSynced;

  /// No description provided for @inboxEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessuna notifica bancaria in attesa di conferma.'**
  String get inboxEmpty;

  /// No description provided for @merchantTitleField.
  ///
  /// In it, this message translates to:
  /// **'Esercente / Titolo'**
  String get merchantTitleField;

  /// No description provided for @rememberMerchantCheckbox.
  ///
  /// In it, this message translates to:
  /// **'Ricorda esercente (registra in automatico la prossima volta)'**
  String get rememberMerchantCheckbox;

  /// No description provided for @wifiSyncScreenTitle.
  ///
  /// In it, this message translates to:
  /// **'Sync Wi-Fi Locale'**
  String get wifiSyncScreenTitle;

  /// No description provided for @hostModeTab.
  ///
  /// In it, this message translates to:
  /// **'Ricevi (Host)'**
  String get hostModeTab;

  /// No description provided for @clientModeTab.
  ///
  /// In it, this message translates to:
  /// **'Connetti (Client)'**
  String get clientModeTab;

  /// No description provided for @startServerBtn.
  ///
  /// In it, this message translates to:
  /// **'Avvia Server Sync'**
  String get startServerBtn;

  /// No description provided for @stopServerBtn.
  ///
  /// In it, this message translates to:
  /// **'Ferma Server'**
  String get stopServerBtn;

  /// No description provided for @syncNowBtn.
  ///
  /// In it, this message translates to:
  /// **'Sincronizza Ora'**
  String get syncNowBtn;

  /// No description provided for @editBalanceTitle.
  ///
  /// In it, this message translates to:
  /// **'Riallinea Saldo'**
  String get editBalanceTitle;

  /// No description provided for @realBalanceToday.
  ///
  /// In it, this message translates to:
  /// **'Saldo Reale Oggi'**
  String get realBalanceToday;

  /// No description provided for @initialBalanceLabel.
  ///
  /// In it, this message translates to:
  /// **'Saldo Iniziale'**
  String get initialBalanceLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'es', 'fr', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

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
  /// **'Backup Offline & Dati'**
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

  /// No description provided for @rememberMerchantCheckbox.
  ///
  /// In it, this message translates to:
  /// **'Ricorda categoria e nome per questo esercente'**
  String get rememberMerchantCheckbox;

  /// No description provided for @rememberMerchantEditSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Aggiorna tutte le spese passate e future con lo stesso nome'**
  String get rememberMerchantEditSubtitle;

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

  /// No description provided for @catHomeRent.
  ///
  /// In it, this message translates to:
  /// **'Casa & Affitto'**
  String get catHomeRent;

  /// No description provided for @catUtilitiesBills.
  ///
  /// In it, this message translates to:
  /// **'Utenze & Bollette'**
  String get catUtilitiesBills;

  /// No description provided for @catGroceriesFood.
  ///
  /// In it, this message translates to:
  /// **'Spesa & Alimentari'**
  String get catGroceriesFood;

  /// No description provided for @catDiningBars.
  ///
  /// In it, this message translates to:
  /// **'Ristoranti & Bar'**
  String get catDiningBars;

  /// No description provided for @catTransportCar.
  ///
  /// In it, this message translates to:
  /// **'Trasporti & Auto'**
  String get catTransportCar;

  /// No description provided for @catSubscriptionsTech.
  ///
  /// In it, this message translates to:
  /// **'Abbonamenti & Tech'**
  String get catSubscriptionsTech;

  /// No description provided for @catHealthSport.
  ///
  /// In it, this message translates to:
  /// **'Salute & Sport'**
  String get catHealthSport;

  /// No description provided for @catShopping.
  ///
  /// In it, this message translates to:
  /// **'Shopping'**
  String get catShopping;

  /// No description provided for @catSalaryIncome.
  ///
  /// In it, this message translates to:
  /// **'Stipendio & Entrate'**
  String get catSalaryIncome;

  /// No description provided for @catRefundsBonus.
  ///
  /// In it, this message translates to:
  /// **'Rimborsi & Bonus'**
  String get catRefundsBonus;

  /// No description provided for @catSavingsTransfer.
  ///
  /// In it, this message translates to:
  /// **'Trasferimento Salvadanaio'**
  String get catSavingsTransfer;

  /// No description provided for @catOther.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get catOther;

  /// No description provided for @defaultMainAccountName.
  ///
  /// In it, this message translates to:
  /// **'Conto Principale'**
  String get defaultMainAccountName;

  /// No description provided for @dailyAvgLabel.
  ///
  /// In it, this message translates to:
  /// **'Media / giorno'**
  String get dailyAvgLabel;

  /// No description provided for @dailyExpensesSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Spese giornaliere'**
  String get dailyExpensesSubtitle;

  /// No description provided for @fixedAmountPct.
  ///
  /// In it, this message translates to:
  /// **'Fisse: {amount} ({pct}%)'**
  String fixedAmountPct(Object amount, Object pct);

  /// No description provided for @variableAmountPct.
  ///
  /// In it, this message translates to:
  /// **'Variabili: {amount} ({pct}%)'**
  String variableAmountPct(Object amount, Object pct);

  /// No description provided for @budgetEmptyHint.
  ///
  /// In it, this message translates to:
  /// **'Imposta un budget mensile per le categorie variabili (es. Ristoranti, Shopping, Svago) e ricevi un avviso visivo in Home all\'80%.'**
  String get budgetEmptyHint;

  /// No description provided for @budgetOverBy.
  ///
  /// In it, this message translates to:
  /// **'Sforato di {amount}'**
  String budgetOverBy(Object amount);

  /// No description provided for @budgetRemaining.
  ///
  /// In it, this message translates to:
  /// **'Residuo: {amount}'**
  String budgetRemaining(Object amount);

  /// No description provided for @noExpensesThisMonth.
  ///
  /// In it, this message translates to:
  /// **'Nessuna spesa registrata in questo mese'**
  String get noExpensesThisMonth;

  /// No description provided for @categoryStatDetails.
  ///
  /// In it, this message translates to:
  /// **'{pct}% • Media {dailyAvg}/gg • Media 6M {monthlyAvg}/mese'**
  String categoryStatDetails(Object pct, Object dailyAvg, Object monthlyAvg);

  /// No description provided for @topMerchantsOfMonthTitle.
  ///
  /// In it, this message translates to:
  /// **'Top Esercenti del Mese'**
  String get topMerchantsOfMonthTitle;

  /// No description provided for @noMerchantsThisMonth.
  ///
  /// In it, this message translates to:
  /// **'Nessun esercente in questo mese'**
  String get noMerchantsThisMonth;

  /// No description provided for @merchantTxCountSingle.
  ///
  /// In it, this message translates to:
  /// **'1 movimento • {category}'**
  String merchantTxCountSingle(Object category);

  /// No description provided for @merchantTxCountPlural.
  ///
  /// In it, this message translates to:
  /// **'{count} movimenti • {category}'**
  String merchantTxCountPlural(Object count, Object category);

  /// No description provided for @allAccountsPlusSavings.
  ///
  /// In it, this message translates to:
  /// **'Tutti i conti + Salvadanai'**
  String get allAccountsPlusSavings;

  /// No description provided for @mainAccountPlusSavings.
  ///
  /// In it, this message translates to:
  /// **'Conto principale + Salvadanai'**
  String get mainAccountPlusSavings;

  /// No description provided for @manageBudgetsSheetTitle.
  ///
  /// In it, this message translates to:
  /// **'Budget Mensili per Categoria'**
  String get manageBudgetsSheetTitle;

  /// No description provided for @manageBudgetsSheetSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Conta solo le spese variabili del mese (escluse spese fisse e giroconti).'**
  String get manageBudgetsSheetSubtitle;

  /// No description provided for @budgetLimitPerMonth.
  ///
  /// In it, this message translates to:
  /// **'Limite: {amount} / mese'**
  String budgetLimitPerMonth(Object amount);

  /// No description provided for @noBudgetSet.
  ///
  /// In it, this message translates to:
  /// **'Nessun budget impostato'**
  String get noBudgetSet;

  /// No description provided for @budgetDialogTitle.
  ///
  /// In it, this message translates to:
  /// **'Budget {category}'**
  String budgetDialogTitle(Object category);

  /// No description provided for @budgetDialogDescription.
  ///
  /// In it, this message translates to:
  /// **'Imposta il tetto mensile per le spese variabili in \"{category}\". Lascia vuoto per rimuovere il budget.'**
  String budgetDialogDescription(Object category);

  /// No description provided for @monthlyBudgetField.
  ///
  /// In it, this message translates to:
  /// **'Budget mensile ({symbol})'**
  String monthlyBudgetField(Object symbol);

  /// No description provided for @budgetHintExample.
  ///
  /// In it, this message translates to:
  /// **'Es. 250.00'**
  String get budgetHintExample;

  /// No description provided for @removeBtn.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi'**
  String get removeBtn;

  /// No description provided for @vsPrevMonthEmpty.
  ///
  /// In it, this message translates to:
  /// **'vs mese prec. —'**
  String get vsPrevMonthEmpty;

  /// No description provided for @noDataShort.
  ///
  /// In it, this message translates to:
  /// **'Nessun dato'**
  String get noDataShort;

  /// No description provided for @cashFlowBarSemantics.
  ///
  /// In it, this message translates to:
  /// **'{month}: Entrate {income}, Uscite {expenses}'**
  String cashFlowBarSemantics(Object month, Object income, Object expenses);

  /// No description provided for @totalExpensesLabel.
  ///
  /// In it, this message translates to:
  /// **'Totale Uscite'**
  String get totalExpensesLabel;

  /// No description provided for @insufficientData.
  ///
  /// In it, this message translates to:
  /// **'Dati insufficienti'**
  String get insufficientData;

  /// No description provided for @netWorthRangeSemantics.
  ///
  /// In it, this message translates to:
  /// **'Patrimonio da {start} a {end}'**
  String netWorthRangeSemantics(Object start, Object end);

  /// No description provided for @dueSoonCountSingle.
  ///
  /// In it, this message translates to:
  /// **'1 spesa in arrivo nei prossimi giorni'**
  String get dueSoonCountSingle;

  /// No description provided for @dueSoonCountPlural.
  ///
  /// In it, this message translates to:
  /// **'{count} spese in arrivo nei prossimi giorni'**
  String dueSoonCountPlural(Object count);

  /// No description provided for @remainingInstallmentsLabel.
  ///
  /// In it, this message translates to:
  /// **'Residuo: {count} {unit} ({amount})'**
  String remainingInstallmentsLabel(Object count, Object unit, Object amount);

  /// No description provided for @completedPlanSummary.
  ///
  /// In it, this message translates to:
  /// **'Completata ({paid}/{total} {unit} • Totale {amount})'**
  String completedPlanSummary(
    Object paid,
    Object total,
    Object unit,
    Object amount,
  );

  /// No description provided for @reserveAllTooltipOn.
  ///
  /// In it, this message translates to:
  /// **'Blocca tutte le rate residue (tocca per scalare solo il mese)'**
  String get reserveAllTooltipOn;

  /// No description provided for @reserveAllTooltipOff.
  ///
  /// In it, this message translates to:
  /// **'Scala solo il mese (tocca per bloccare tutte le rate residue)'**
  String get reserveAllTooltipOff;

  /// No description provided for @installmentExpenseNameLabel.
  ///
  /// In it, this message translates to:
  /// **'Nome spesa a rate *'**
  String get installmentExpenseNameLabel;

  /// No description provided for @fixedExpenseNameLabel.
  ///
  /// In it, this message translates to:
  /// **'Nome spesa fissa *'**
  String get fixedExpenseNameLabel;

  /// No description provided for @installmentExpenseNameHint.
  ///
  /// In it, this message translates to:
  /// **'Es. PayPal 3 rate, Finanziamento Auto'**
  String get installmentExpenseNameHint;

  /// No description provided for @periodicExpenseNameHint.
  ///
  /// In it, this message translates to:
  /// **'Es. Bollo Auto, Assicurazione, TARI, Luce'**
  String get periodicExpenseNameHint;

  /// No description provided for @monthlyExpenseNameHint.
  ///
  /// In it, this message translates to:
  /// **'Es. Affitto, Palestra, Netflix'**
  String get monthlyExpenseNameHint;

  /// No description provided for @planTotalSummary.
  ///
  /// In it, this message translates to:
  /// **'Totale piano: {total} ({count} × {single})'**
  String planTotalSummary(Object total, Object count, Object single);

  /// No description provided for @alreadyLoggedInAppCount.
  ///
  /// In it, this message translates to:
  /// **'Già registrate nell\'app: {count}'**
  String alreadyLoggedInAppCount(Object count);

  /// No description provided for @reserveAllSubtitleOn.
  ///
  /// In it, this message translates to:
  /// **'Sottrae subito l\'intero residuo dal saldo disponibile (ideale per 3–6 rate)'**
  String get reserveAllSubtitleOn;

  /// No description provided for @reserveAllSubtitleOff.
  ///
  /// In it, this message translates to:
  /// **'Scala solo la rata del mese corrente (ideale per finanziamenti lunghi)'**
  String get reserveAllSubtitleOff;

  /// No description provided for @bankKeywordDedupHint.
  ///
  /// In it, this message translates to:
  /// **'Es. netflix, klarna, paypal, affitto'**
  String get bankKeywordDedupHint;

  /// No description provided for @decreaseTooltip.
  ///
  /// In it, this message translates to:
  /// **'Diminuisci'**
  String get decreaseTooltip;

  /// No description provided for @increaseTooltip.
  ///
  /// In it, this message translates to:
  /// **'Aumenta'**
  String get increaseTooltip;

  /// No description provided for @csvAllDuplicatesSnack.
  ///
  /// In it, this message translates to:
  /// **'Tutti i {count} movimenti risultano già importati!'**
  String csvAllDuplicatesSnack(Object count);

  /// No description provided for @csvNoValidRowsSnack.
  ///
  /// In it, this message translates to:
  /// **'Nessun movimento valido trovato nel file CSV.'**
  String get csvNoValidRowsSnack;

  /// No description provided for @csvConfirmContent.
  ///
  /// In it, this message translates to:
  /// **'Trovati {newCount} nuovi movimenti da importare.\nDuplicati saltati: {duplicates}\nRighe ignorate: {skipped}'**
  String csvConfirmContent(Object newCount, Object duplicates, Object skipped);

  /// No description provided for @csvImportedSuccessSnack.
  ///
  /// In it, this message translates to:
  /// **'{count} movimenti importati con successo!'**
  String csvImportedSuccessSnack(Object count);

  /// No description provided for @accountTransferInfoDialog.
  ///
  /// In it, this message translates to:
  /// **'Giroconto tra conti del {date}.\nSe lo elimini, i saldi di entrambi i conti verranno aggiornati automaticamente.'**
  String accountTransferInfoDialog(Object date);

  /// No description provided for @savingsTransferInfoDialog.
  ///
  /// In it, this message translates to:
  /// **'Trasferimento salvadanaio del {date}.\nSe lo elimini, il saldo del salvadanaio verrà ripristinato automaticamente.'**
  String savingsTransferInfoDialog(Object date);

  /// No description provided for @savingsHeroHint.
  ///
  /// In it, this message translates to:
  /// **'Ogni versamento sposta soldi dal conto principale al salvadanaio senza risultare una spesa nelle statistiche.'**
  String get savingsHeroHint;

  /// No description provided for @noSavingsSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Crea conti risparmio separati (es. Fondo Emergenze, Libretto, Vacanze) e sposta fondi con un tocco.'**
  String get noSavingsSubtitle;

  /// No description provided for @goalAmountLabel.
  ///
  /// In it, this message translates to:
  /// **'Obiettivo: {amount}'**
  String goalAmountLabel(Object amount);

  /// No description provided for @percentReachedLabel.
  ///
  /// In it, this message translates to:
  /// **'{pct}% raggiunto'**
  String percentReachedLabel(Object pct);

  /// No description provided for @depositToPotTitle.
  ///
  /// In it, this message translates to:
  /// **'Versa in {pot}'**
  String depositToPotTitle(Object pot);

  /// No description provided for @withdrawFromPotTitle.
  ///
  /// In it, this message translates to:
  /// **'Preleva da {pot}'**
  String withdrawFromPotTitle(Object pot);

  /// No description provided for @depositTransferDesc.
  ///
  /// In it, this message translates to:
  /// **'I soldi verranno spostati da {account} a {pot}.'**
  String depositTransferDesc(Object account, Object pot);

  /// No description provided for @withdrawTransferDesc.
  ///
  /// In it, this message translates to:
  /// **'I soldi verranno riportati da {pot} su {account}.'**
  String withdrawTransferDesc(Object pot, Object account);

  /// No description provided for @editPotTitle.
  ///
  /// In it, this message translates to:
  /// **'Modifica Salvadanaio'**
  String get editPotTitle;

  /// No description provided for @nameRequiredLabel.
  ///
  /// In it, this message translates to:
  /// **'Nome *'**
  String get nameRequiredLabel;

  /// No description provided for @potNameHint.
  ///
  /// In it, this message translates to:
  /// **'Es. Fondo Emergenze, Conto Deposito'**
  String get potNameHint;

  /// No description provided for @currentBalanceWithSymbol.
  ///
  /// In it, this message translates to:
  /// **'Saldo attuale ({symbol})'**
  String currentBalanceWithSymbol(Object symbol);

  /// No description provided for @optionalGoalWithSymbol.
  ///
  /// In it, this message translates to:
  /// **'Obiettivo opzionale ({symbol})'**
  String optionalGoalWithSymbol(Object symbol);

  /// No description provided for @leaveEmptyIfNotNeeded.
  ///
  /// In it, this message translates to:
  /// **'Lascia vuoto se non serve'**
  String get leaveEmptyIfNotNeeded;

  /// No description provided for @iconLabel.
  ///
  /// In it, this message translates to:
  /// **'Icona'**
  String get iconLabel;

  /// No description provided for @colorLabel.
  ///
  /// In it, this message translates to:
  /// **'Colore'**
  String get colorLabel;

  /// No description provided for @deletePotTitle.
  ///
  /// In it, this message translates to:
  /// **'Elimina salvadanaio'**
  String get deletePotTitle;

  /// No description provided for @deletePotConfirm.
  ///
  /// In it, this message translates to:
  /// **'Eliminare \"{name}\"?'**
  String deletePotConfirm(Object name);

  /// No description provided for @singleInstallmentAmountWithSymbol.
  ///
  /// In it, this message translates to:
  /// **'Importo singola rata ({symbol})'**
  String singleInstallmentAmountWithSymbol(Object symbol);

  /// No description provided for @transferExplanation.
  ///
  /// In it, this message translates to:
  /// **'Il giroconto sposta fondi tra i tuoi conti senza alterare spese, entrate o budget.'**
  String get transferExplanation;

  /// No description provided for @expenseTitleHint.
  ///
  /// In it, this message translates to:
  /// **'Es. Conad, Affitto, PayPal 3 rate'**
  String get expenseTitleHint;

  /// No description provided for @incomeTitleHint.
  ///
  /// In it, this message translates to:
  /// **'Es. Stipendio, Rimborso'**
  String get incomeTitleHint;

  /// No description provided for @enterTitleError.
  ///
  /// In it, this message translates to:
  /// **'Inserisci un titolo'**
  String get enterTitleError;

  /// No description provided for @fixedSwitchEditSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Contrassegna come spesa fissa'**
  String get fixedSwitchEditSubtitle;

  /// No description provided for @fixedSwitchNewSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Ricorrente ogni mese oppure divisa in N rate'**
  String get fixedSwitchNewSubtitle;

  /// No description provided for @futureReminderTitle.
  ///
  /// In it, this message translates to:
  /// **'Notifica promemoria spesa futura'**
  String get futureReminderTitle;

  /// No description provided for @futureReminderDisabledSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Nessun avviso prima della data scelta'**
  String get futureReminderDisabledSubtitle;

  /// No description provided for @futureReminderScheduledSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Notifica il {date} alle {time} + avviso in Home'**
  String futureReminderScheduledSubtitle(Object date, Object time);

  /// No description provided for @futureReminderHomeOnlySubtitle.
  ///
  /// In it, this message translates to:
  /// **'Avviso visibile nella schermata Home'**
  String get futureReminderHomeOnlySubtitle;

  /// No description provided for @reminderLeadTimeShort.
  ///
  /// In it, this message translates to:
  /// **'Anticipo notifica'**
  String get reminderLeadTimeShort;

  /// No description provided for @totalInstallmentsShort.
  ///
  /// In it, this message translates to:
  /// **'Numero totale di rate'**
  String get totalInstallmentsShort;

  /// No description provided for @installmentTotalClosedSummary.
  ///
  /// In it, this message translates to:
  /// **'Totale: {total} ({count} {unit} da {single}). Al pagamento dell\'ultima rata si chiude da sola.'**
  String installmentTotalClosedSummary(
    Object total,
    Object count,
    Object unit,
    Object single,
  );

  /// No description provided for @installmentDurationSummarySingle.
  ///
  /// In it, this message translates to:
  /// **'Dura esattamente 1 mese e si chiude da sola al termine.'**
  String get installmentDurationSummarySingle;

  /// No description provided for @installmentDurationSummaryPlural.
  ///
  /// In it, this message translates to:
  /// **'Dura esattamente {count} mesi e si chiude da sola al termine.'**
  String installmentDurationSummaryPlural(Object count);

  /// No description provided for @reserveAllShortSubtitleOn.
  ///
  /// In it, this message translates to:
  /// **'Impegna subito tutte le rate residue sul saldo disponibile'**
  String get reserveAllShortSubtitleOn;

  /// No description provided for @reserveAllShortSubtitleOff.
  ///
  /// In it, this message translates to:
  /// **'Scala solo la rata del mese corrente'**
  String get reserveAllShortSubtitleOff;

  /// No description provided for @repeatsPeriodicSummary.
  ///
  /// In it, this message translates to:
  /// **'Si ripeterà {unit} ({date})'**
  String repeatsPeriodicSummary(Object unit, Object date);

  /// No description provided for @repeatsMonthlyDaySummary.
  ///
  /// In it, this message translates to:
  /// **'Si ripeterà ogni mese il giorno {day} finché non la disattivi.'**
  String repeatsMonthlyDaySummary(Object day);

  /// No description provided for @alreadyPaidSubtitleYes.
  ///
  /// In it, this message translates to:
  /// **'Registra subito il pagamento sul conto'**
  String get alreadyPaidSubtitleYes;

  /// No description provided for @alreadyPaidSubtitleNo.
  ///
  /// In it, this message translates to:
  /// **'La mette in attesa nella tab Fisse per questo mese'**
  String get alreadyPaidSubtitleNo;

  /// No description provided for @realBalanceHelper.
  ///
  /// In it, this message translates to:
  /// **'Inserisci la cifra reale che vedi oggi su questa carta/conto:'**
  String get realBalanceHelper;

  /// No description provided for @initialBalanceHelper.
  ///
  /// In it, this message translates to:
  /// **'Saldo di partenza storico prima delle transazioni registrate:'**
  String get initialBalanceHelper;

  /// No description provided for @newAccountDialogTitle.
  ///
  /// In it, this message translates to:
  /// **'Nuovo Conto / Carta'**
  String get newAccountDialogTitle;

  /// No description provided for @editAccountDialogTitle.
  ///
  /// In it, this message translates to:
  /// **'Modifica Conto'**
  String get editAccountDialogTitle;

  /// No description provided for @accountNameRequiredLabel.
  ///
  /// In it, this message translates to:
  /// **'Nome conto *'**
  String get accountNameRequiredLabel;

  /// No description provided for @accountNameHint.
  ///
  /// In it, this message translates to:
  /// **'Es. BPER, PostePay, Revolut, Contanti'**
  String get accountNameHint;

  /// No description provided for @realBalanceTodayWithSymbol.
  ///
  /// In it, this message translates to:
  /// **'Saldo reale oggi ({symbol})'**
  String realBalanceTodayWithSymbol(Object symbol);

  /// No description provided for @defaultAccountTitle.
  ///
  /// In it, this message translates to:
  /// **'Conto predefinito'**
  String get defaultAccountTitle;

  /// No description provided for @defaultAccountSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Usato di default per notifiche bancarie e nuove spese'**
  String get defaultAccountSubtitle;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In it, this message translates to:
  /// **'Elimina conto'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In it, this message translates to:
  /// **'Eliminare \"{name}\"?\nI movimenti e le fisse collegate verranno spostati sul conto predefinito.'**
  String deleteAccountConfirm(Object name);

  /// No description provided for @transferDialogDesc.
  ///
  /// In it, this message translates to:
  /// **'Sposta denaro tra due conti senza contarlo come spesa o entrata nelle statistiche.'**
  String get transferDialogDesc;

  /// No description provided for @transferBtn.
  ///
  /// In it, this message translates to:
  /// **'Trasferisci'**
  String get transferBtn;

  /// No description provided for @currentBalanceColon.
  ///
  /// In it, this message translates to:
  /// **'Saldo attuale: {amount}'**
  String currentBalanceColon(Object amount);

  /// No description provided for @setBalanceTooltip.
  ///
  /// In it, this message translates to:
  /// **'Imposta saldo'**
  String get setBalanceTooltip;

  /// No description provided for @addAccountSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Gestisci più conti bancari, carte prepagate o contanti'**
  String get addAccountSubtitle;

  /// No description provided for @transferAccountsSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Sposta fondi da un conto all\'altro senza contarli come spesa'**
  String get transferAccountsSubtitle;

  /// No description provided for @sectionApplePay.
  ///
  /// In it, this message translates to:
  /// **'Automazione Apple Pay & Regole'**
  String get sectionApplePay;

  /// No description provided for @applePayAutomationTitle.
  ///
  /// In it, this message translates to:
  /// **'Automazione Apple Pay (Comandi Rapidi)'**
  String get applePayAutomationTitle;

  /// No description provided for @applePayAutomationSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Registra in automatico ogni pagamento Apple Pay in background, 100% offline (iOS 16+)'**
  String get applePayAutomationSubtitle;

  /// No description provided for @learnedMerchantRulesTitle.
  ///
  /// In it, this message translates to:
  /// **'Regole esercenti apprese'**
  String get learnedMerchantRulesTitle;

  /// No description provided for @learnedRulesApplePaySubtitle.
  ///
  /// In it, this message translates to:
  /// **'{count} regole usate per Apple Pay e import CSV'**
  String learnedRulesApplePaySubtitle(Object count);

  /// No description provided for @learnedRulesAutoSubtitle.
  ///
  /// In it, this message translates to:
  /// **'{count} regole usate per categorizzare notifiche e CSV'**
  String learnedRulesAutoSubtitle(Object count);

  /// No description provided for @sectionBankSyncFull.
  ///
  /// In it, this message translates to:
  /// **'Sincronizzazione Notifiche Bancarie (Universale)'**
  String get sectionBankSyncFull;

  /// No description provided for @bankPermissionNotGrantedTitle.
  ///
  /// In it, this message translates to:
  /// **'Permesso notifiche bancarie non attivo'**
  String get bankPermissionNotGrantedTitle;

  /// No description provided for @bankPermissionGrantedTitle.
  ///
  /// In it, this message translates to:
  /// **'Accesso notifiche Android attivo'**
  String get bankPermissionGrantedTitle;

  /// No description provided for @bankPermissionNotGrantedSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Tocca per abilitare BankTracker nelle impostazioni Android.'**
  String get bankPermissionNotGrantedSubtitle;

  /// No description provided for @bankPermissionGrantedSubtitle.
  ///
  /// In it, this message translates to:
  /// **'BankTracker ascolta in locale le notifiche delle app selezionate.'**
  String get bankPermissionGrantedSubtitle;

  /// No description provided for @bankListenerDisconnectedSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Permesso attivo ma Android/MIUI ha scollegato il servizio. Tocca Ricollega e abilita Avvio automatico.'**
  String get bankListenerDisconnectedSubtitle;

  /// No description provided for @enableBtn.
  ///
  /// In it, this message translates to:
  /// **'Attiva'**
  String get enableBtn;

  /// No description provided for @autostartBatterySubtitle.
  ///
  /// In it, this message translates to:
  /// **'Su Xiaomi/MIUI attiva Avvio automatico e imposta Risparmio energetico su \"Nessuna restrizione\"'**
  String get autostartBatterySubtitle;

  /// No description provided for @publicEditionTitle.
  ///
  /// In it, this message translates to:
  /// **'Edizione Pubblica'**
  String get publicEditionTitle;

  /// No description provided for @publicEditionSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Questa edizione non richiede il permesso sensibile di lettura notifiche (così si installa senza blocchi Play Protect). Puoi usare Import CSV, Backup JSON e il Simulatore Parser.'**
  String get publicEditionSubtitle;

  /// No description provided for @autoCaptureBankNotifTitle.
  ///
  /// In it, this message translates to:
  /// **'Cattura automatica notifiche bancarie'**
  String get autoCaptureBankNotifTitle;

  /// No description provided for @autoCaptureBankNotifSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Riconosce sia pagamenti (uscite) sia accrediti/bonifici (entrate) da qualsiasi banca o wallet'**
  String get autoCaptureBankNotifSubtitle;

  /// No description provided for @monitoredAppsTitle.
  ///
  /// In it, this message translates to:
  /// **'App bancarie e wallet monitorate'**
  String get monitoredAppsTitle;

  /// No description provided for @monitoredAppsSubtitle.
  ///
  /// In it, this message translates to:
  /// **'{count} app selezionate (BPER, Intesa, Revolut, PostePay, Wallet...)'**
  String monitoredAppsSubtitle(Object count);

  /// No description provided for @simulateNotifTitle.
  ///
  /// In it, this message translates to:
  /// **'Simula / Testa lettura notifica'**
  String get simulateNotifTitle;

  /// No description provided for @simulateNotifSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Incolla un testo di notifica della tua banca per verificarne il riconoscimento'**
  String get simulateNotifSubtitle;

  /// No description provided for @categoriesActiveSubtitle.
  ///
  /// In it, this message translates to:
  /// **'{count} categorie attive (crea, modifica o elimina)'**
  String categoriesActiveSubtitle(Object count);

  /// No description provided for @exportBackupSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Salva tutto per trasferire o ripristinare i dati su Android e iPhone'**
  String get exportBackupSubtitle;

  /// No description provided for @backupSavedSnack.
  ///
  /// In it, this message translates to:
  /// **'Backup salvato: {path}'**
  String backupSavedSnack(Object path);

  /// No description provided for @restoreBackupSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Sostituisce i dati correnti con un file di backup BankTracker'**
  String get restoreBackupSubtitle;

  /// No description provided for @backupRestoredSnack.
  ///
  /// In it, this message translates to:
  /// **'Backup ripristinato con successo!'**
  String get backupRestoredSnack;

  /// No description provided for @noValidBackupSelectedSnack.
  ///
  /// In it, this message translates to:
  /// **'Nessun backup valido selezionato.'**
  String get noValidBackupSelectedSnack;

  /// No description provided for @exportCsvSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Compatibile con Excel e LibreOffice Calc'**
  String get exportCsvSubtitle;

  /// No description provided for @csvExportedSnack.
  ///
  /// In it, this message translates to:
  /// **'CSV esportato: {path}'**
  String csvExportedSnack(Object path);

  /// No description provided for @loadDemoSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Popola conti, fisse, salvadanai e grafici di prova'**
  String get loadDemoSubtitle;

  /// No description provided for @demoDataLoadedSnack.
  ///
  /// In it, this message translates to:
  /// **'Dati demo caricati!'**
  String get demoDataLoadedSnack;

  /// No description provided for @offlinePrivateFooter.
  ///
  /// In it, this message translates to:
  /// **'BankTracker • 100% Offline & Privato'**
  String get offlinePrivateFooter;

  /// No description provided for @applePayGuideTitle.
  ///
  /// In it, this message translates to:
  /// **'Automazione Apple Pay (iOS 16+)'**
  String get applePayGuideTitle;

  /// No description provided for @applePayGuideIntro.
  ///
  /// In it, this message translates to:
  /// **'iOS non permette alle app di leggere le notifiche bancarie, ma puoi registrare in automatico ogni pagamento Apple Pay (iPhone e Apple Watch) in 30 secondi con Comandi Rapidi:'**
  String get applePayGuideIntro;

  /// No description provided for @applePayGuideStep1.
  ///
  /// In it, this message translates to:
  /// **'Apri l\'app Comandi Rapidi su iPhone → scheda Automazione → tocca + → scegli Transazione.'**
  String get applePayGuideStep1;

  /// No description provided for @applePayGuideStep2.
  ///
  /// In it, this message translates to:
  /// **'Seleziona le carte Apple Wallet che vuoi monitorare, scegli Esegui immediatamente e premi Avanti.'**
  String get applePayGuideStep2;

  /// No description provided for @applePayGuideStep3.
  ///
  /// In it, this message translates to:
  /// **'Tocca Nuova automazione vuota → cerca BankTracker → aggiungi l\'azione Registra spesa Apple Pay.'**
  String get applePayGuideStep3;

  /// No description provided for @applePayGuideStep4.
  ///
  /// In it, this message translates to:
  /// **'Collega i 3 campi all\'input della Transazione: Importo → Importo, Esercente → Commerciante, Carta → Carta o biglietto, poi salva con Fine.'**
  String get applePayGuideStep4;

  /// No description provided for @applePayGuideHowItWorks.
  ///
  /// In it, this message translates to:
  /// **'Come funziona: ogni spesa viene salvata subito in silenzio in background. Se il nome della carta coincide con uno dei tuoi conti (es. Revolut), BankTracker seleziona quel conto in automatico; se modifichi nome o categoria di una spesa puoi salvare la regola per le volte successive.'**
  String get applePayGuideHowItWorks;

  /// No description provided for @gotItBtn.
  ///
  /// In it, this message translates to:
  /// **'Ho capito'**
  String get gotItBtn;

  /// No description provided for @notifSimulatorTitle.
  ///
  /// In it, this message translates to:
  /// **'Simulatore Notifica Bancaria'**
  String get notifSimulatorTitle;

  /// No description provided for @notifTitleField.
  ///
  /// In it, this message translates to:
  /// **'Titolo notifica'**
  String get notifTitleField;

  /// No description provided for @notifBodyField.
  ///
  /// In it, this message translates to:
  /// **'Testo notifica'**
  String get notifBodyField;

  /// No description provided for @processNowBtn.
  ///
  /// In it, this message translates to:
  /// **'Elabora ora'**
  String get processNowBtn;

  /// No description provided for @notifAutoLoggedSnack.
  ///
  /// In it, this message translates to:
  /// **'Riconosciuta e registrata automaticamente!'**
  String get notifAutoLoggedSnack;

  /// No description provided for @notifNoValidAmountSnack.
  ///
  /// In it, this message translates to:
  /// **'Nessun importo valido riconosciuto nella notifica.'**
  String get notifNoValidAmountSnack;

  /// No description provided for @resetAllConfirmTitle.
  ///
  /// In it, this message translates to:
  /// **'Azzera tutti i dati?'**
  String get resetAllConfirmTitle;

  /// No description provided for @resetAllConfirmContent.
  ///
  /// In it, this message translates to:
  /// **'Verranno eliminati definitivamente movimenti, spese fisse, salvadanai e regole. Fai prima un backup JSON se vuoi conservarli.'**
  String get resetAllConfirmContent;

  /// No description provided for @resetAllBtn.
  ///
  /// In it, this message translates to:
  /// **'Azzera tutto'**
  String get resetAllBtn;

  /// No description provided for @monitoredAppsPageTitle.
  ///
  /// In it, this message translates to:
  /// **'App Bancarie Monitorate'**
  String get monitoredAppsPageTitle;

  /// No description provided for @searchBankAppHint.
  ///
  /// In it, this message translates to:
  /// **'Cerca banca, wallet o app...'**
  String get searchBankAppHint;

  /// No description provided for @loadInstalledAppsBtn.
  ///
  /// In it, this message translates to:
  /// **'Carica tutte le app installate sul telefono'**
  String get loadInstalledAppsBtn;

  /// No description provided for @preconfiguredBanksHeader.
  ///
  /// In it, this message translates to:
  /// **'Banche & Wallet preconfigurati'**
  String get preconfiguredBanksHeader;

  /// No description provided for @otherInstalledAppsHeader.
  ///
  /// In it, this message translates to:
  /// **'Altre app installate sul telefono'**
  String get otherInstalledAppsHeader;

  /// No description provided for @merchantRulesPageTitle.
  ///
  /// In it, this message translates to:
  /// **'Regole Esercenti'**
  String get merchantRulesPageTitle;

  /// No description provided for @merchantRulesEmptyHint.
  ///
  /// In it, this message translates to:
  /// **'Quando modifichi nome o categoria di una spesa automatica e selezioni \"Ricorda\", BankTracker memorizza l\'esercente qui per categorizzarlo subito la volta successiva.'**
  String get merchantRulesEmptyHint;

  /// No description provided for @merchantRuleSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Match: \"{pattern}\" → {category}'**
  String merchantRuleSubtitle(Object pattern, Object category);

  /// No description provided for @categoriesPageTitle.
  ///
  /// In it, this message translates to:
  /// **'Categorie'**
  String get categoriesPageTitle;

  /// No description provided for @newCategoryBtn.
  ///
  /// In it, this message translates to:
  /// **'Nuova Categoria'**
  String get newCategoryBtn;

  /// No description provided for @editCategoryTitle.
  ///
  /// In it, this message translates to:
  /// **'Modifica Categoria'**
  String get editCategoryTitle;

  /// No description provided for @categoryBudgetSubtitle.
  ///
  /// In it, this message translates to:
  /// **'{expense} • Budget variabili: {amount}/mese'**
  String categoryBudgetSubtitle(Object expense, Object amount);

  /// No description provided for @categoryNoBudgetSubtitle.
  ///
  /// In it, this message translates to:
  /// **'{expense} • Nessun budget'**
  String categoryNoBudgetSubtitle(Object expense);

  /// No description provided for @incomeCategorySwitch.
  ///
  /// In it, this message translates to:
  /// **'Categoria di entrata'**
  String get incomeCategorySwitch;

  /// No description provided for @variableMonthlyBudgetField.
  ///
  /// In it, this message translates to:
  /// **'Budget mensile variabili ({symbol}, opzionale)'**
  String variableMonthlyBudgetField(Object symbol);

  /// No description provided for @variableBudgetHelper.
  ///
  /// In it, this message translates to:
  /// **'Conta solo spese variabili (escluse fisse)'**
  String get variableBudgetHelper;

  /// No description provided for @monthlyBudgetTitle.
  ///
  /// In it, this message translates to:
  /// **'Budget Mensile Massimo'**
  String get monthlyBudgetTitle;

  /// No description provided for @monthlyBudgetCardTitle.
  ///
  /// In it, this message translates to:
  /// **'Budget Mensile'**
  String get monthlyBudgetCardTitle;

  /// No description provided for @monthlyBudgetRemainingLabel.
  ///
  /// In it, this message translates to:
  /// **'Rimanente spendibile'**
  String get monthlyBudgetRemainingLabel;

  /// No description provided for @monthlyBudgetOverspentLabel.
  ///
  /// In it, this message translates to:
  /// **'Budget sforato di {amount}'**
  String monthlyBudgetOverspentLabel(Object amount);

  /// No description provided for @monthlyBudgetSpentOf.
  ///
  /// In it, this message translates to:
  /// **'Speso {spent} / {budget}'**
  String monthlyBudgetSpentOf(Object spent, Object budget);

  /// No description provided for @monthlyBudgetDailyAllowance.
  ///
  /// In it, this message translates to:
  /// **'{amount}/giorno'**
  String monthlyBudgetDailyAllowance(Object amount);

  /// No description provided for @monthlyBudgetModeAllTag.
  ///
  /// In it, this message translates to:
  /// **'Incluse fisse'**
  String get monthlyBudgetModeAllTag;

  /// No description provided for @monthlyBudgetModeVariableTag.
  ///
  /// In it, this message translates to:
  /// **'Solo variabili'**
  String get monthlyBudgetModeVariableTag;

  /// No description provided for @monthlyBudgetNotSetSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Non impostato · Tocca per impostare un tetto mensile in Home'**
  String get monthlyBudgetNotSetSubtitle;

  /// No description provided for @monthlyBudgetActiveSubtitle.
  ///
  /// In it, this message translates to:
  /// **'{amount}/mese • {mode}'**
  String monthlyBudgetActiveSubtitle(Object amount, Object mode);

  /// No description provided for @monthlyBudgetAmountField.
  ///
  /// In it, this message translates to:
  /// **'Budget massimo mensile ({symbol})'**
  String monthlyBudgetAmountField(Object symbol);

  /// No description provided for @monthlyBudgetIncludeFixedTitle.
  ///
  /// In it, this message translates to:
  /// **'Includi spese fisse'**
  String get monthlyBudgetIncludeFixedTitle;

  /// No description provided for @monthlyBudgetIncludeFixedOnSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Conta spese variabili + spese fisse già pagate questo mese'**
  String get monthlyBudgetIncludeFixedOnSubtitle;

  /// No description provided for @monthlyBudgetIncludeFixedOffSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Conta solo le spese variabili di questo mese'**
  String get monthlyBudgetIncludeFixedOffSubtitle;

  /// No description provided for @monthlyBudgetAlertsSwitchTitle.
  ///
  /// In it, this message translates to:
  /// **'Avvisi soglie (80% e 100%)'**
  String get monthlyBudgetAlertsSwitchTitle;

  /// No description provided for @monthlyBudgetAlertsSwitchSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Notifica a comparsa e avviso in app una volta per soglia al mese'**
  String get monthlyBudgetAlertsSwitchSubtitle;

  /// No description provided for @monthlyBudgetRemoveBtn.
  ///
  /// In it, this message translates to:
  /// **'Disattiva'**
  String get monthlyBudgetRemoveBtn;

  /// No description provided for @monthlyBudgetWarningBanner.
  ///
  /// In it, this message translates to:
  /// **'Budget mensile all\'{pct}%: speso {spent} su {budget} (restano {remaining})'**
  String monthlyBudgetWarningBanner(
    Object pct,
    Object spent,
    Object budget,
    Object remaining,
  );

  /// No description provided for @monthlyBudgetExceededBanner.
  ///
  /// In it, this message translates to:
  /// **'Budget mensile superato ({pct}%): sforato di {overspent}'**
  String monthlyBudgetExceededBanner(Object pct, Object overspent);

  /// No description provided for @notifDiagnosticsTitle.
  ///
  /// In it, this message translates to:
  /// **'Diagnostica notifiche'**
  String get notifDiagnosticsTitle;

  /// No description provided for @notifDiagnosticsSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Ultime notifiche bancarie/wallet viste dal telefono (solo in locale)'**
  String get notifDiagnosticsSubtitle;

  /// No description provided for @notifDiagnosticsEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessuna notifica bancaria o wallet ricevuta finora. Se usi Samsung One UI, imposta Batteria su \"Senza restrizioni\" e verifica che il permesso notifiche sia attivo.'**
  String get notifDiagnosticsEmpty;

  /// No description provided for @notifDiagRedactedBadge.
  ///
  /// In it, this message translates to:
  /// **'Oscurata da Android 15'**
  String get notifDiagRedactedBadge;

  /// No description provided for @notifDiagUnmonitoredBadge.
  ///
  /// In it, this message translates to:
  /// **'Non monitorata'**
  String get notifDiagUnmonitoredBadge;

  /// No description provided for @notifDiagParsedOkBadge.
  ///
  /// In it, this message translates to:
  /// **'Riconosciuta'**
  String get notifDiagParsedOkBadge;

  /// No description provided for @notifDiagParserRejectedBadge.
  ///
  /// In it, this message translates to:
  /// **'Scartata dal parser'**
  String get notifDiagParserRejectedBadge;

  /// No description provided for @notifDiagRedactedHint.
  ///
  /// In it, this message translates to:
  /// **'Android 15 / Samsung One UI 7 sta nascondendo il testo di questa notifica alle app esterne al Play Store. Puoi sbloccarlo via adb (RECEIVE_SENSITIVE_NOTIFICATIONS) oppure usare Google Wallet / CSV.'**
  String get notifDiagRedactedHint;

  /// No description provided for @notifDiagEnableAppBtn.
  ///
  /// In it, this message translates to:
  /// **'Monitora questa app'**
  String get notifDiagEnableAppBtn;

  /// No description provided for @promptMissingAmountTitle.
  ///
  /// In it, this message translates to:
  /// **'Promemoria se manca l\'importo'**
  String get promptMissingAmountTitle;

  /// No description provided for @promptMissingAmountSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Avvisa con risposta rapida quando una notifica di pagamento (es. PostePay) non contiene la cifra'**
  String get promptMissingAmountSubtitle;

  /// No description provided for @notifDiagAmountlessPromptBadge.
  ///
  /// In it, this message translates to:
  /// **'Senza importo (promemoria)'**
  String get notifDiagAmountlessPromptBadge;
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

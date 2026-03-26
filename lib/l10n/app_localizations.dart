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
/// import 'l10n/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'MGMT Portal'**
  String get appTitle;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @administrator.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get administrator;

  /// No description provided for @sidebarOperativa.
  ///
  /// In en, this message translates to:
  /// **'Operations'**
  String get sidebarOperativa;

  /// No description provided for @sidebarOrdini.
  ///
  /// In en, this message translates to:
  /// **'Orders & Fulfillment'**
  String get sidebarOrdini;

  /// No description provided for @sidebarFornitori.
  ///
  /// In en, this message translates to:
  /// **'DOP Suppliers'**
  String get sidebarFornitori;

  /// No description provided for @sidebarMagazzino.
  ///
  /// In en, this message translates to:
  /// **'Production & Warehouse'**
  String get sidebarMagazzino;

  /// No description provided for @sidebarLogistica.
  ///
  /// In en, this message translates to:
  /// **'Logistics'**
  String get sidebarLogistica;

  /// No description provided for @sidebarCrm.
  ///
  /// In en, this message translates to:
  /// **'CRM / Customers'**
  String get sidebarCrm;

  /// No description provided for @sidebarD2c.
  ///
  /// In en, this message translates to:
  /// **'D2C Customers'**
  String get sidebarD2c;

  /// No description provided for @sidebarB2b.
  ///
  /// In en, this message translates to:
  /// **'B2B Corporate Customers'**
  String get sidebarB2b;

  /// No description provided for @sidebarPipeline.
  ///
  /// In en, this message translates to:
  /// **'Prospects & Pipeline'**
  String get sidebarPipeline;

  /// No description provided for @sidebarCrmInvestor.
  ///
  /// In en, this message translates to:
  /// **'Investor CRM'**
  String get sidebarCrmInvestor;

  /// No description provided for @sidebarPagamenti.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get sidebarPagamenti;

  /// No description provided for @sidebarEntrate.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get sidebarEntrate;

  /// No description provided for @sidebarUscite.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get sidebarUscite;

  /// No description provided for @sidebarFatturazione.
  ///
  /// In en, this message translates to:
  /// **'Invoicing'**
  String get sidebarFatturazione;

  /// No description provided for @sidebarRiconciliazione.
  ///
  /// In en, this message translates to:
  /// **'Bank Reconciliation'**
  String get sidebarRiconciliazione;

  /// No description provided for @sidebarMarketing.
  ///
  /// In en, this message translates to:
  /// **'Marketing'**
  String get sidebarMarketing;

  /// No description provided for @sidebarCampagne.
  ///
  /// In en, this message translates to:
  /// **'Ad Campaigns'**
  String get sidebarCampagne;

  /// No description provided for @sidebarPartnership.
  ///
  /// In en, this message translates to:
  /// **'Partnerships'**
  String get sidebarPartnership;

  /// No description provided for @sidebarContenuti.
  ///
  /// In en, this message translates to:
  /// **'Content & Social'**
  String get sidebarContenuti;

  /// No description provided for @sidebarWaitlist.
  ///
  /// In en, this message translates to:
  /// **'EU Waitlist'**
  String get sidebarWaitlist;

  /// No description provided for @sidebarComunicazioni.
  ///
  /// In en, this message translates to:
  /// **'Communications'**
  String get sidebarComunicazioni;

  /// No description provided for @sidebarEmailMarketing.
  ///
  /// In en, this message translates to:
  /// **'Email Marketing'**
  String get sidebarEmailMarketing;

  /// No description provided for @sidebarNotifiche.
  ///
  /// In en, this message translates to:
  /// **'App Notifications'**
  String get sidebarNotifiche;

  /// No description provided for @sidebarComInvestor.
  ///
  /// In en, this message translates to:
  /// **'Investor Communications'**
  String get sidebarComInvestor;

  /// No description provided for @sidebarBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget & Control'**
  String get sidebarBudget;

  /// No description provided for @sidebarBusinessModel.
  ///
  /// In en, this message translates to:
  /// **'Business Model'**
  String get sidebarBusinessModel;

  /// No description provided for @sidebarCe.
  ///
  /// In en, this message translates to:
  /// **'Income Statement'**
  String get sidebarCe;

  /// No description provided for @sidebarCashFlow.
  ///
  /// In en, this message translates to:
  /// **'Cash Flow'**
  String get sidebarCashFlow;

  /// No description provided for @sidebarSp.
  ///
  /// In en, this message translates to:
  /// **'Balance Sheet'**
  String get sidebarSp;

  /// No description provided for @sidebarAssunzioni.
  ///
  /// In en, this message translates to:
  /// **'Assumptions & Benchmark'**
  String get sidebarAssunzioni;

  /// No description provided for @sidebarMilestone.
  ///
  /// In en, this message translates to:
  /// **'Milestone Tracker'**
  String get sidebarMilestone;

  /// No description provided for @sidebarStrumenti.
  ///
  /// In en, this message translates to:
  /// **'Analysis Tools'**
  String get sidebarStrumenti;

  /// No description provided for @sidebarBreakEven.
  ///
  /// In en, this message translates to:
  /// **'Break-Even Analysis'**
  String get sidebarBreakEven;

  /// No description provided for @sidebarUnitEconomics.
  ///
  /// In en, this message translates to:
  /// **'Unit Economics'**
  String get sidebarUnitEconomics;

  /// No description provided for @sidebarCohort.
  ///
  /// In en, this message translates to:
  /// **'Cohort Analysis'**
  String get sidebarCohort;

  /// No description provided for @sidebarWaterfall.
  ///
  /// In en, this message translates to:
  /// **'Revenue Waterfall'**
  String get sidebarWaterfall;

  /// No description provided for @sidebarSeedReadiness.
  ///
  /// In en, this message translates to:
  /// **'Seed Readiness'**
  String get sidebarSeedReadiness;

  /// No description provided for @sidebarInvestor.
  ///
  /// In en, this message translates to:
  /// **'Investor Relations'**
  String get sidebarInvestor;

  /// No description provided for @sidebarPitchDeck.
  ///
  /// In en, this message translates to:
  /// **'Pitch Deck'**
  String get sidebarPitchDeck;

  /// No description provided for @sidebarAnalisiDeal.
  ///
  /// In en, this message translates to:
  /// **'Deal Analysis'**
  String get sidebarAnalisiDeal;

  /// No description provided for @sidebarDataRoom.
  ///
  /// In en, this message translates to:
  /// **'Data Room'**
  String get sidebarDataRoom;

  /// No description provided for @sidebarLegale.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get sidebarLegale;

  /// No description provided for @sidebarFinanziario.
  ///
  /// In en, this message translates to:
  /// **'Financial'**
  String get sidebarFinanziario;

  /// No description provided for @sidebarTeam.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get sidebarTeam;

  /// No description provided for @sidebarProdotto.
  ///
  /// In en, this message translates to:
  /// **'Product & Tech'**
  String get sidebarProdotto;

  /// No description provided for @sidebarMercato.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get sidebarMercato;

  /// No description provided for @sidebarTraction.
  ///
  /// In en, this message translates to:
  /// **'Traction'**
  String get sidebarTraction;

  /// No description provided for @sidebarBoardReporting.
  ///
  /// In en, this message translates to:
  /// **'Board Reporting'**
  String get sidebarBoardReporting;

  /// No description provided for @sidebarMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly Report'**
  String get sidebarMonthly;

  /// No description provided for @sidebarBoardPack.
  ///
  /// In en, this message translates to:
  /// **'Quarterly Board Pack'**
  String get sidebarBoardPack;

  /// No description provided for @sidebarAlert.
  ///
  /// In en, this message translates to:
  /// **'Alerts & Notifications'**
  String get sidebarAlert;

  /// No description provided for @sidebarArchivio.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get sidebarArchivio;

  /// No description provided for @sidebarComparables.
  ///
  /// In en, this message translates to:
  /// **'Comparables'**
  String get sidebarComparables;

  /// No description provided for @sidebarTimeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline 2011-2026'**
  String get sidebarTimeline;

  /// No description provided for @sidebarSuccesso.
  ///
  /// In en, this message translates to:
  /// **'Success Stories'**
  String get sidebarSuccesso;

  /// No description provided for @sidebarFallimento.
  ///
  /// In en, this message translates to:
  /// **'Failure Stories'**
  String get sidebarFallimento;

  /// No description provided for @sidebarMultipli.
  ///
  /// In en, this message translates to:
  /// **'Industry Multiples'**
  String get sidebarMultipli;

  /// No description provided for @sidebarAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics & Reports'**
  String get sidebarAnalytics;

  /// No description provided for @sidebarAnalyticsPiattaforma.
  ///
  /// In en, this message translates to:
  /// **'Platform Analytics'**
  String get sidebarAnalyticsPiattaforma;

  /// No description provided for @sidebarAnalyticsInvestor.
  ///
  /// In en, this message translates to:
  /// **'Investor Portal Analytics'**
  String get sidebarAnalyticsInvestor;

  /// No description provided for @sidebarReportGenerator.
  ///
  /// In en, this message translates to:
  /// **'Report Generator'**
  String get sidebarReportGenerator;

  /// No description provided for @sidebarExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get sidebarExport;

  /// No description provided for @sidebarImpostazioni.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get sidebarImpostazioni;

  /// No description provided for @sidebarUtenti.
  ///
  /// In en, this message translates to:
  /// **'Users & Access'**
  String get sidebarUtenti;

  /// No description provided for @sidebarBusinessLine.
  ///
  /// In en, this message translates to:
  /// **'Business Line'**
  String get sidebarBusinessLine;

  /// No description provided for @sidebarChiavi.
  ///
  /// In en, this message translates to:
  /// **'Allocation Keys'**
  String get sidebarChiavi;

  /// No description provided for @sidebarLingua.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get sidebarLingua;

  /// No description provided for @sidebarNotificheAlert.
  ///
  /// In en, this message translates to:
  /// **'Notifications & Alerts'**
  String get sidebarNotificheAlert;

  /// No description provided for @sidebarIntegrazioni.
  ///
  /// In en, this message translates to:
  /// **'Integrations'**
  String get sidebarIntegrazioni;

  /// No description provided for @sidebarSistema.
  ///
  /// In en, this message translates to:
  /// **'System Mode'**
  String get sidebarSistema;

  /// No description provided for @sidebarBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup & Security'**
  String get sidebarBackup;

  /// No description provided for @exportExcel.
  ///
  /// In en, this message translates to:
  /// **'Export Excel'**
  String get exportExcel;

  /// No description provided for @exportCeExcel.
  ///
  /// In en, this message translates to:
  /// **'Export P&L Excel'**
  String get exportCeExcel;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String errorGeneric(String message);

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noData;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'optional'**
  String get optional;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptional;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @deselectAll.
  ///
  /// In en, this message translates to:
  /// **'Deselect all'**
  String get deselectAll;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @draft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draft;

  /// No description provided for @finalLabel.
  ///
  /// In en, this message translates to:
  /// **'Final'**
  String get finalLabel;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @activate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get activate;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @confidenceHigh.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get confidenceHigh;

  /// No description provided for @confidenceMedium.
  ///
  /// In en, this message translates to:
  /// **'Estimated'**
  String get confidenceMedium;

  /// No description provided for @confidenceLow.
  ///
  /// In en, this message translates to:
  /// **'To validate'**
  String get confidenceLow;

  /// No description provided for @connectionError.
  ///
  /// In en, this message translates to:
  /// **'Connection error. Please retry.'**
  String get connectionError;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get enterEmail;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email'**
  String get invalidEmail;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @accessRevoked.
  ///
  /// In en, this message translates to:
  /// **'Access no longer active'**
  String get accessRevoked;

  /// No description provided for @accessRevokedMessage.
  ///
  /// In en, this message translates to:
  /// **'The investment process has been closed.\nFor any questions, contact the Investor Relations team.'**
  String get accessRevokedMessage;

  /// No description provided for @accountCreated.
  ///
  /// In en, this message translates to:
  /// **'Account created! You can now log in.'**
  String get accountCreated;

  /// No description provided for @emailAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered. Try logging in.'**
  String get emailAlreadyRegistered;

  /// No description provided for @passwordTooWeak.
  ///
  /// In en, this message translates to:
  /// **'Password too weak. Use at least 6 characters.'**
  String get passwordTooWeak;

  /// No description provided for @registrationComplete.
  ///
  /// In en, this message translates to:
  /// **'Registration complete!'**
  String get registrationComplete;

  /// No description provided for @registrationCompleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Your account has been created. You can now access the platform.'**
  String get registrationCompleteMessage;

  /// No description provided for @goToLogin.
  ///
  /// In en, this message translates to:
  /// **'Go to Login'**
  String get goToLogin;

  /// No description provided for @youveBeenInvited.
  ///
  /// In en, this message translates to:
  /// **'You\'ve been invited!'**
  String get youveBeenInvited;

  /// No description provided for @enterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get enterValidEmail;

  /// No description provided for @inviteSentTo.
  ///
  /// In en, this message translates to:
  /// **'Invite sent to {email} as {role}'**
  String inviteSentTo(String email, String role);

  /// No description provided for @mrr.
  ///
  /// In en, this message translates to:
  /// **'MRR'**
  String get mrr;

  /// No description provided for @arrProjected.
  ///
  /// In en, this message translates to:
  /// **'Projected ARR'**
  String get arrProjected;

  /// No description provided for @revenueMonth.
  ///
  /// In en, this message translates to:
  /// **'Monthly Revenue'**
  String get revenueMonth;

  /// No description provided for @costsMonth.
  ///
  /// In en, this message translates to:
  /// **'Monthly Costs'**
  String get costsMonth;

  /// No description provided for @ebitdaMonth.
  ///
  /// In en, this message translates to:
  /// **'Monthly EBITDA'**
  String get ebitdaMonth;

  /// No description provided for @cashBurnNet.
  ///
  /// In en, this message translates to:
  /// **'Net Cash Burn'**
  String get cashBurnNet;

  /// No description provided for @incomeStatement18m.
  ///
  /// In en, this message translates to:
  /// **'Income Statement (18 Months)'**
  String get incomeStatement18m;

  /// No description provided for @budgetVsActual.
  ///
  /// In en, this message translates to:
  /// **'Budget vs Actual — Current Month'**
  String get budgetVsActual;

  /// No description provided for @noBudgetData.
  ///
  /// In en, this message translates to:
  /// **'No budget data'**
  String get noBudgetData;

  /// No description provided for @revision.
  ///
  /// In en, this message translates to:
  /// **'Revision'**
  String get revision;

  /// No description provided for @noFase0Expenses.
  ///
  /// In en, this message translates to:
  /// **'No Phase 0 expenses recorded'**
  String get noFase0Expenses;

  /// No description provided for @parameter.
  ///
  /// In en, this message translates to:
  /// **'Parameter'**
  String get parameter;

  /// No description provided for @planValue.
  ///
  /// In en, this message translates to:
  /// **'Plan Value'**
  String get planValue;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @benchmark.
  ///
  /// In en, this message translates to:
  /// **'Benchmark'**
  String get benchmark;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get source;

  /// No description provided for @deltaVsBench.
  ///
  /// In en, this message translates to:
  /// **'Δ vs Bench.'**
  String get deltaVsBench;

  /// No description provided for @confidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence'**
  String get confidence;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @item.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get item;

  /// No description provided for @currentRatio.
  ///
  /// In en, this message translates to:
  /// **'Current Ratio'**
  String get currentRatio;

  /// No description provided for @currentRatioDesc.
  ///
  /// In en, this message translates to:
  /// **'Current Assets / Short-term Liabilities'**
  String get currentRatioDesc;

  /// No description provided for @quickRatio.
  ///
  /// In en, this message translates to:
  /// **'Quick Ratio'**
  String get quickRatio;

  /// No description provided for @quickRatioDesc.
  ///
  /// In en, this message translates to:
  /// **'Cash / Short-term Liabilities'**
  String get quickRatioDesc;

  /// No description provided for @debtEquity.
  ///
  /// In en, this message translates to:
  /// **'Debt / Equity'**
  String get debtEquity;

  /// No description provided for @debtEquityDesc.
  ///
  /// In en, this message translates to:
  /// **'Total Debt / Shareholders\' Equity'**
  String get debtEquityDesc;

  /// No description provided for @workingCapital.
  ///
  /// In en, this message translates to:
  /// **'Net Working Capital'**
  String get workingCapital;

  /// No description provided for @workingCapitalDesc.
  ///
  /// In en, this message translates to:
  /// **'Current Assets - Liabilities'**
  String get workingCapitalDesc;

  /// No description provided for @theModels.
  ///
  /// In en, this message translates to:
  /// **'The Models'**
  String get theModels;

  /// No description provided for @revenueStreams.
  ///
  /// In en, this message translates to:
  /// **'Revenue Streams'**
  String get revenueStreams;

  /// No description provided for @costStructure.
  ///
  /// In en, this message translates to:
  /// **'Cost Structure'**
  String get costStructure;

  /// No description provided for @d2cExclusive.
  ///
  /// In en, this message translates to:
  /// **'D2C Exclusive'**
  String get d2cExclusive;

  /// No description provided for @d2cExclusiveDesc.
  ///
  /// In en, this message translates to:
  /// **'Cost +50% vs shared — Shipping at customer expense'**
  String get d2cExclusiveDesc;

  /// No description provided for @d2cShared.
  ///
  /// In en, this message translates to:
  /// **'D2C Shared'**
  String get d2cShared;

  /// No description provided for @b2bWelfare.
  ///
  /// In en, this message translates to:
  /// **'B2B Welfare'**
  String get b2bWelfare;

  /// No description provided for @plSteadyState.
  ///
  /// In en, this message translates to:
  /// **'P&L Steady State — 1 Hectare (1,000 lots) — VAT excluded'**
  String get plSteadyState;

  /// No description provided for @unitEconomicsPerSegment.
  ///
  /// In en, this message translates to:
  /// **'Unit Economics per Segment (VAT excluded)'**
  String get unitEconomicsPerSegment;

  /// No description provided for @marketingMix.
  ///
  /// In en, this message translates to:
  /// **'Marketing Mix — Acquisition Channels'**
  String get marketingMix;

  /// No description provided for @newNote.
  ///
  /// In en, this message translates to:
  /// **'New Note'**
  String get newNote;

  /// No description provided for @editNote.
  ///
  /// In en, this message translates to:
  /// **'Edit Note'**
  String get editNote;

  /// No description provided for @createNote.
  ///
  /// In en, this message translates to:
  /// **'Create Note'**
  String get createNote;

  /// No description provided for @noSelectedDeal.
  ///
  /// In en, this message translates to:
  /// **'No deal selected'**
  String get noSelectedDeal;

  /// No description provided for @noneGeneral.
  ///
  /// In en, this message translates to:
  /// **'None (General)'**
  String get noneGeneral;

  /// No description provided for @hintNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'e.g. Check ESOP cap with legal'**
  String get hintNoteTitle;

  /// No description provided for @writeMessage.
  ///
  /// In en, this message translates to:
  /// **'Write a message...'**
  String get writeMessage;

  /// No description provided for @errorLoadingMessages.
  ///
  /// In en, this message translates to:
  /// **'Error loading messages'**
  String get errorLoadingMessages;

  /// No description provided for @scenarioSaved.
  ///
  /// In en, this message translates to:
  /// **'Scenario saved'**
  String get scenarioSaved;

  /// No description provided for @compare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get compare;

  /// No description provided for @buildAndCompare.
  ///
  /// In en, this message translates to:
  /// **'Build and compare growth scenarios'**
  String get buildAndCompare;

  /// No description provided for @conservative.
  ///
  /// In en, this message translates to:
  /// **'Conservative'**
  String get conservative;

  /// No description provided for @base.
  ///
  /// In en, this message translates to:
  /// **'Base'**
  String get base;

  /// No description provided for @optimistic.
  ///
  /// In en, this message translates to:
  /// **'Optimistic'**
  String get optimistic;

  /// No description provided for @users.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get users;

  /// No description provided for @annualUserGrowth.
  ///
  /// In en, this message translates to:
  /// **'Annual User Growth'**
  String get annualUserGrowth;

  /// No description provided for @monthlyChurn.
  ///
  /// In en, this message translates to:
  /// **'Monthly Churn'**
  String get monthlyChurn;

  /// No description provided for @usersYear1.
  ///
  /// In en, this message translates to:
  /// **'Year 1 Users'**
  String get usersYear1;

  /// No description provided for @revenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get revenue;

  /// No description provided for @monthlyArpuD2c.
  ///
  /// In en, this message translates to:
  /// **'Monthly ARPU D2C'**
  String get monthlyArpuD2c;

  /// No description provided for @costs.
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get costs;

  /// No description provided for @cacD2c.
  ///
  /// In en, this message translates to:
  /// **'CAC D2C'**
  String get cacD2c;

  /// No description provided for @monthlyFixedCosts.
  ///
  /// In en, this message translates to:
  /// **'Monthly Fixed Costs'**
  String get monthlyFixedCosts;

  /// No description provided for @grossMarginD2c.
  ///
  /// In en, this message translates to:
  /// **'Gross Margin D2C'**
  String get grossMarginD2c;

  /// No description provided for @plProjection5y.
  ///
  /// In en, this message translates to:
  /// **'P&L Projection (5 Years)'**
  String get plProjection5y;

  /// No description provided for @simulateExit.
  ///
  /// In en, this message translates to:
  /// **'Simulate exit scenarios and proceeds distribution'**
  String get simulateExit;

  /// No description provided for @exitYear.
  ///
  /// In en, this message translates to:
  /// **'Exit Year'**
  String get exitYear;

  /// No description provided for @yearN.
  ///
  /// In en, this message translates to:
  /// **'Year {n}'**
  String yearN(int n);

  /// No description provided for @valuationMethods.
  ///
  /// In en, this message translates to:
  /// **'Valuation Methods'**
  String get valuationMethods;

  /// No description provided for @multiple.
  ///
  /// In en, this message translates to:
  /// **'Multiple'**
  String get multiple;

  /// No description provided for @newConfig.
  ///
  /// In en, this message translates to:
  /// **'New Configuration'**
  String get newConfig;

  /// No description provided for @editStatute.
  ///
  /// In en, this message translates to:
  /// **'Edit statute'**
  String get editStatute;

  /// No description provided for @newDeal.
  ///
  /// In en, this message translates to:
  /// **'New Deal'**
  String get newDeal;

  /// No description provided for @backToDeals.
  ///
  /// In en, this message translates to:
  /// **'Back to Deals'**
  String get backToDeals;

  /// No description provided for @sectionUnderConstruction.
  ///
  /// In en, this message translates to:
  /// **'Section under construction'**
  String get sectionUnderConstruction;

  /// No description provided for @preCommercialDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Real data will be available after commercial launch. This section currently shows plan targets.'**
  String get preCommercialDisclaimer;

  /// No description provided for @supabaseNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Supabase not configured, demo mode active'**
  String get supabaseNotConfigured;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @configurePreferences.
  ///
  /// In en, this message translates to:
  /// **'Configure your preferences'**
  String get configurePreferences;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @italian.
  ///
  /// In en, this message translates to:
  /// **'Italiano'**
  String get italian;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @french.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get french;

  /// No description provided for @german.
  ///
  /// In en, this message translates to:
  /// **'Deutsch'**
  String get german;

  /// No description provided for @spanish.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get spanish;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @gardenUpdates.
  ///
  /// In en, this message translates to:
  /// **'Garden Updates'**
  String get gardenUpdates;

  /// No description provided for @gardenUpdatesDesc.
  ///
  /// In en, this message translates to:
  /// **'Field photos, harvest status, weather'**
  String get gardenUpdatesDesc;

  /// No description provided for @newDocuments.
  ///
  /// In en, this message translates to:
  /// **'New Documents'**
  String get newDocuments;

  /// No description provided for @newDocumentsDesc.
  ///
  /// In en, this message translates to:
  /// **'When new documents are uploaded to the data room'**
  String get newDocumentsDesc;

  /// No description provided for @lastModified.
  ///
  /// In en, this message translates to:
  /// **'Last modified: {date}'**
  String lastModified(String date);

  /// No description provided for @twoFactorAuth.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication'**
  String get twoFactorAuth;

  /// No description provided for @dataRoom.
  ///
  /// In en, this message translates to:
  /// **'Data Room'**
  String get dataRoom;

  /// No description provided for @dataRoomDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete documentation for due diligence'**
  String get dataRoomDesc;

  /// No description provided for @totalDocuments.
  ///
  /// In en, this message translates to:
  /// **'{count} total documents'**
  String totalDocuments(int count);

  /// No description provided for @budgetAssumptionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No assumptions configured'**
  String get budgetAssumptionsEmpty;

  /// No description provided for @budgetAssumptionsHint.
  ///
  /// In en, this message translates to:
  /// **'Assumptions will be generated with the budget.'**
  String get budgetAssumptionsHint;

  /// No description provided for @parameterCount.
  ///
  /// In en, this message translates to:
  /// **'{count} parameters'**
  String parameterCount(int count);

  /// No description provided for @bmExclusiveGarden.
  ///
  /// In en, this message translates to:
  /// **'Exclusive Garden'**
  String get bmExclusiveGarden;

  /// No description provided for @bmSharedGarden.
  ///
  /// In en, this message translates to:
  /// **'Shared Garden'**
  String get bmSharedGarden;

  /// No description provided for @bmLandAdoption.
  ///
  /// In en, this message translates to:
  /// **'Land adoption'**
  String get bmLandAdoption;

  /// No description provided for @bmSeedlings.
  ///
  /// In en, this message translates to:
  /// **'Seedlings & seeds'**
  String get bmSeedlings;

  /// No description provided for @bmCustomCultivation.
  ///
  /// In en, this message translates to:
  /// **'Custom cultivation'**
  String get bmCustomCultivation;

  /// No description provided for @bmPreservesPrep.
  ///
  /// In en, this message translates to:
  /// **'Preserves preparation'**
  String get bmPreservesPrep;

  /// No description provided for @bmSharedCultivation.
  ///
  /// In en, this message translates to:
  /// **'Shared cultivation'**
  String get bmSharedCultivation;

  /// No description provided for @bmFromPerMonth.
  ///
  /// In en, this message translates to:
  /// **'from €{amount}/month'**
  String bmFromPerMonth(String amount);

  /// No description provided for @bmCostBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Cost breakdown'**
  String get bmCostBreakdown;

  /// No description provided for @bmMinOperational.
  ///
  /// In en, this message translates to:
  /// **'Minimum operational: fixed cultivation and processing below 4 plots'**
  String get bmMinOperational;

  /// No description provided for @bmCostItem.
  ///
  /// In en, this message translates to:
  /// **'Cost item'**
  String get bmCostItem;

  /// No description provided for @bmPlotSingular.
  ///
  /// In en, this message translates to:
  /// **'{n} plot'**
  String bmPlotSingular(int n);

  /// No description provided for @bmPlotsPlural.
  ///
  /// In en, this message translates to:
  /// **'{n} plots'**
  String bmPlotsPlural(int n);

  /// No description provided for @bmTotalMonth.
  ///
  /// In en, this message translates to:
  /// **'Total/month'**
  String get bmTotalMonth;

  /// No description provided for @bmTotalYear.
  ///
  /// In en, this message translates to:
  /// **'Total/year'**
  String get bmTotalYear;

  /// No description provided for @bmFixedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Fixed at {n} plots below default, +{pct}%/extra plot'**
  String bmFixedTooltip(int n, int pct);

  /// No description provided for @bmExpectedProduction.
  ///
  /// In en, this message translates to:
  /// **'Expected production per plot (10 m²)'**
  String get bmExpectedProduction;

  /// No description provided for @bmProductLabel.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get bmProductLabel;

  /// No description provided for @bmOnePlot.
  ///
  /// In en, this message translates to:
  /// **'1 plot'**
  String get bmOnePlot;

  /// No description provided for @bmFourPlots.
  ///
  /// In en, this message translates to:
  /// **'4 plots'**
  String get bmFourPlots;

  /// No description provided for @bmTenPlots.
  ///
  /// In en, this message translates to:
  /// **'10 plots'**
  String get bmTenPlots;

  /// No description provided for @bmAllFresh.
  ///
  /// In en, this message translates to:
  /// **'All fresh'**
  String get bmAllFresh;

  /// No description provided for @bmAllProcessed.
  ///
  /// In en, this message translates to:
  /// **'All processed'**
  String get bmAllProcessed;

  /// No description provided for @bmNeedsCoverage.
  ///
  /// In en, this message translates to:
  /// **'Needs coverage'**
  String get bmNeedsCoverage;

  /// No description provided for @bmOnePerson.
  ///
  /// In en, this message translates to:
  /// **'~1 person'**
  String get bmOnePerson;

  /// No description provided for @bmThreeFourPersons.
  ///
  /// In en, this message translates to:
  /// **'~3-4 persons'**
  String get bmThreeFourPersons;

  /// No description provided for @bmEightTenPersons.
  ///
  /// In en, this message translates to:
  /// **'~8-10 persons'**
  String get bmEightTenPersons;

  /// No description provided for @bmFeatDedicatedPlot.
  ///
  /// In en, this message translates to:
  /// **'Dedicated plot with user name'**
  String get bmFeatDedicatedPlot;

  /// No description provided for @bmFeatFullCatalog.
  ///
  /// In en, this message translates to:
  /// **'Full catalog + exclusive varieties'**
  String get bmFeatFullCatalog;

  /// No description provided for @bmFeatFreshOrPreserves.
  ///
  /// In en, this message translates to:
  /// **'Choose fresh or preserves at harvest'**
  String get bmFeatFreshOrPreserves;

  /// No description provided for @bmFeatShippingCustomer.
  ///
  /// In en, this message translates to:
  /// **'Shipping at customer expense'**
  String get bmFeatShippingCustomer;

  /// No description provided for @bmFeatDirectContact.
  ///
  /// In en, this message translates to:
  /// **'Direct contact with assigned farmer'**
  String get bmFeatDirectContact;

  /// No description provided for @bmFeatFullControl.
  ///
  /// In en, this message translates to:
  /// **'Full control via app'**
  String get bmFeatFullControl;

  /// No description provided for @bmFeatVirtualSlots.
  ///
  /// In en, this message translates to:
  /// **'10 virtual slots (10 m² shared)'**
  String get bmFeatVirtualSlots;

  /// No description provided for @bmFeatSeasonalCatalog.
  ///
  /// In en, this message translates to:
  /// **'Seasonal catalog 18+ products'**
  String get bmFeatSeasonalCatalog;

  /// No description provided for @bmFeatGamification.
  ///
  /// In en, this message translates to:
  /// **'Gamification (XP, levels, badges)'**
  String get bmFeatGamification;

  /// No description provided for @bmFeatPartialControl.
  ///
  /// In en, this message translates to:
  /// **'Partial control (farmer decides)'**
  String get bmFeatPartialControl;

  /// No description provided for @bmNotePricesVat.
  ///
  /// In en, this message translates to:
  /// **'Customer prices VAT included (22%). Business model VAT excluded'**
  String get bmNotePricesVat;

  /// No description provided for @bmNoteAnnualBasis.
  ///
  /// In en, this message translates to:
  /// **'Quantities are calculated on annual average production basis'**
  String get bmNoteAnnualBasis;

  /// No description provided for @bmNoteShippingExcl.
  ///
  /// In en, this message translates to:
  /// **'Shipping is not included in the subscription and is at customer expense'**
  String get bmNoteShippingExcl;

  /// No description provided for @bmNoteYieldVariation.
  ///
  /// In en, this message translates to:
  /// **'Yield may vary based on seasonality, climate, and crop type'**
  String get bmNoteYieldVariation;

  /// No description provided for @bmNotePlotSize.
  ///
  /// In en, this message translates to:
  /// **'1 plot = 10 m² of cultivable land'**
  String get bmNotePlotSize;

  /// No description provided for @bmNoteAvgConsumption.
  ///
  /// In en, this message translates to:
  /// **'Italian avg consumption: ~40-50 kg fresh vegetables/person/year'**
  String get bmNoteAvgConsumption;

  /// No description provided for @bmD2cExclusiveFee.
  ///
  /// In en, this message translates to:
  /// **'D2C Exclusive Subscription'**
  String get bmD2cExclusiveFee;

  /// No description provided for @bmD2cExclusiveAmount.
  ///
  /// In en, this message translates to:
  /// **'from €120 to €239/month (net)'**
  String get bmD2cExclusiveAmount;

  /// No description provided for @bmD2cExclusiveDetail.
  ///
  /// In en, this message translates to:
  /// **'Customer prices: €147-291 VAT incl. Net VAT excluded. Fixed minimum operational at 4 plots. Scaling: cultivation +20%/extra plot, preparations +30%/extra plot.'**
  String get bmD2cExclusiveDetail;

  /// No description provided for @bmD2cSharedFee.
  ///
  /// In en, this message translates to:
  /// **'D2C Shared Subscription'**
  String get bmD2cSharedFee;

  /// No description provided for @bmD2cSharedAmount.
  ///
  /// In en, this message translates to:
  /// **'€23.77/plot/month (net)'**
  String get bmD2cSharedAmount;

  /// No description provided for @bmD2cSharedDetail.
  ///
  /// In en, this message translates to:
  /// **'Customer price: €29 VAT incl. Fresh (~69%): €16.39 net. Processed (~31%): €7.38 net. Entry-level.'**
  String get bmD2cSharedDetail;

  /// No description provided for @bmB2bWelfareFee.
  ///
  /// In en, this message translates to:
  /// **'B2B Welfare Subscription'**
  String get bmB2bWelfareFee;

  /// No description provided for @bmB2bWelfareAmount.
  ///
  /// In en, this message translates to:
  /// **'€20/month per employee (net)'**
  String get bmB2bWelfareAmount;

  /// No description provided for @bmB2bWelfareDetail.
  ///
  /// In en, this message translates to:
  /// **'B2B price already VAT excluded (€20 + VAT). D2C list price: €29 VAT incl. = €23.77 net. The company pays the subscription as a benefit. Scales easily.'**
  String get bmB2bWelfareDetail;

  /// No description provided for @bmShippingLabel.
  ///
  /// In en, this message translates to:
  /// **'Shipping'**
  String get bmShippingLabel;

  /// No description provided for @bmShippingAmount.
  ///
  /// In en, this message translates to:
  /// **'At customer expense'**
  String get bmShippingAmount;

  /// No description provided for @bmShippingDetail.
  ///
  /// In en, this message translates to:
  /// **'The customer pays shipping at delivery. Margin on logistics, variable based on weight and destination.'**
  String get bmShippingDetail;

  /// No description provided for @bmTagRecurring.
  ///
  /// In en, this message translates to:
  /// **'RECURRING'**
  String get bmTagRecurring;

  /// No description provided for @bmTagVariable.
  ///
  /// In en, this message translates to:
  /// **'VARIABLE'**
  String get bmTagVariable;

  /// No description provided for @bmBaseCosts.
  ///
  /// In en, this message translates to:
  /// **'Operational cost base'**
  String get bmBaseCosts;

  /// No description provided for @bmHectareCalc.
  ///
  /// In en, this message translates to:
  /// **'1 ha = 10,000 m² = 1,000 plots (10 m²)'**
  String get bmHectareCalc;

  /// No description provided for @bmPerHaYear.
  ///
  /// In en, this message translates to:
  /// **'€/ha/year'**
  String get bmPerHaYear;

  /// No description provided for @bmPerPlotMonth.
  ///
  /// In en, this message translates to:
  /// **'€/plot/month'**
  String get bmPerPlotMonth;

  /// No description provided for @bmCultivations.
  ///
  /// In en, this message translates to:
  /// **'Cultivation'**
  String get bmCultivations;

  /// No description provided for @bmPreparations.
  ///
  /// In en, this message translates to:
  /// **'Preparations'**
  String get bmPreparations;

  /// No description provided for @bmTotShared.
  ///
  /// In en, this message translates to:
  /// **'Tot. Shared'**
  String get bmTotShared;

  /// No description provided for @bmTotExclusive.
  ///
  /// In en, this message translates to:
  /// **'Tot. Exclusive (+50%)'**
  String get bmTotExclusive;

  /// No description provided for @bmType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get bmType;

  /// No description provided for @bmCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get bmCostLabel;

  /// No description provided for @bmJarsStandard.
  ///
  /// In en, this message translates to:
  /// **'Jars (standard)'**
  String get bmJarsStandard;

  /// No description provided for @bmFreshRefrigerated.
  ///
  /// In en, this message translates to:
  /// **'Fresh (refrigerated)'**
  String get bmFreshRefrigerated;

  /// No description provided for @bmMarginsShared.
  ///
  /// In en, this message translates to:
  /// **'Shared Margins (VAT excluded)'**
  String get bmMarginsShared;

  /// No description provided for @bmSharedNetPerPlot.
  ///
  /// In en, this message translates to:
  /// **'€23.77/plot/month net'**
  String get bmSharedNetPerPlot;

  /// No description provided for @bmRevenueLabel.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get bmRevenueLabel;

  /// No description provided for @bmMarginLabel.
  ///
  /// In en, this message translates to:
  /// **'Margin'**
  String get bmMarginLabel;

  /// No description provided for @bmFreshPct.
  ///
  /// In en, this message translates to:
  /// **'Fresh (69%)'**
  String get bmFreshPct;

  /// No description provided for @bmProcessedPct.
  ///
  /// In en, this message translates to:
  /// **'Processed (31%)'**
  String get bmProcessedPct;

  /// No description provided for @bmTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get bmTotalLabel;

  /// No description provided for @bmMarginsExclusive.
  ///
  /// In en, this message translates to:
  /// **'Exclusive Margins (VAT excluded)'**
  String get bmMarginsExclusive;

  /// No description provided for @bmExclusiveCostPlus.
  ///
  /// In en, this message translates to:
  /// **'Cost +50% = €13.74/plot/month'**
  String get bmExclusiveCostPlus;

  /// No description provided for @bmMarginsB2b.
  ///
  /// In en, this message translates to:
  /// **'B2B Welfare Margins'**
  String get bmMarginsB2b;

  /// No description provided for @bmB2bDiscounted.
  ///
  /// In en, this message translates to:
  /// **'€20/month discounted from €29'**
  String get bmB2bDiscounted;

  /// No description provided for @bmPerEmployee.
  ///
  /// In en, this message translates to:
  /// **'Per employee'**
  String get bmPerEmployee;

  /// No description provided for @bmScenario.
  ///
  /// In en, this message translates to:
  /// **'Scenario'**
  String get bmScenario;

  /// No description provided for @bmNetFee.
  ///
  /// In en, this message translates to:
  /// **'Net fee'**
  String get bmNetFee;

  /// No description provided for @bmShippingAtCustomer.
  ///
  /// In en, this message translates to:
  /// **'at customer expense'**
  String get bmShippingAtCustomer;

  /// No description provided for @bmShippingAtCompany.
  ///
  /// In en, this message translates to:
  /// **'at company expense'**
  String get bmShippingAtCompany;

  /// No description provided for @bmArpu.
  ///
  /// In en, this message translates to:
  /// **'ARPU'**
  String get bmArpu;

  /// No description provided for @bmOurCost.
  ///
  /// In en, this message translates to:
  /// **'Our cost'**
  String get bmOurCost;

  /// No description provided for @bmFullFee.
  ///
  /// In en, this message translates to:
  /// **'Full fee'**
  String get bmFullFee;

  /// No description provided for @bmWelfareDiscount.
  ///
  /// In en, this message translates to:
  /// **'Welfare discount'**
  String get bmWelfareDiscount;

  /// No description provided for @bmDiscountedFee.
  ///
  /// In en, this message translates to:
  /// **'Discounted fee'**
  String get bmDiscountedFee;

  /// No description provided for @bmMarginSummary.
  ///
  /// In en, this message translates to:
  /// **'Margin Summary'**
  String get bmMarginSummary;

  /// No description provided for @bmSegment.
  ///
  /// In en, this message translates to:
  /// **'Segment'**
  String get bmSegment;

  /// No description provided for @bmRevenuePerMonth.
  ///
  /// In en, this message translates to:
  /// **'Revenue/month'**
  String get bmRevenuePerMonth;

  /// No description provided for @bmCostPerMonth.
  ///
  /// In en, this message translates to:
  /// **'Cost/month'**
  String get bmCostPerMonth;

  /// No description provided for @bmMix.
  ///
  /// In en, this message translates to:
  /// **'Mix'**
  String get bmMix;

  /// No description provided for @bmSharedPct.
  ///
  /// In en, this message translates to:
  /// **'60% Shared'**
  String get bmSharedPct;

  /// No description provided for @bmExclusivePct.
  ///
  /// In en, this message translates to:
  /// **'25% Exclusive'**
  String get bmExclusivePct;

  /// No description provided for @bmB2bPct.
  ///
  /// In en, this message translates to:
  /// **'15% B2B'**
  String get bmB2bPct;

  /// No description provided for @bmExclusiveAvgPlots.
  ///
  /// In en, this message translates to:
  /// **'Exclusive: average 4 plots/client'**
  String get bmExclusiveAvgPlots;

  /// No description provided for @bmLots.
  ///
  /// In en, this message translates to:
  /// **'Plots'**
  String get bmLots;

  /// No description provided for @bmPerYear.
  ///
  /// In en, this message translates to:
  /// **'€/year'**
  String get bmPerYear;

  /// No description provided for @bmShared.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get bmShared;

  /// No description provided for @bmExclusive.
  ///
  /// In en, this message translates to:
  /// **'Exclusive'**
  String get bmExclusive;

  /// No description provided for @bmTotalRevenue.
  ///
  /// In en, this message translates to:
  /// **'TOTAL REVENUE'**
  String get bmTotalRevenue;

  /// No description provided for @bmTotalCogs.
  ///
  /// In en, this message translates to:
  /// **'TOTAL COGS'**
  String get bmTotalCogs;

  /// No description provided for @bmGrossMargin.
  ///
  /// In en, this message translates to:
  /// **'GROSS MARGIN'**
  String get bmGrossMargin;

  /// No description provided for @bmMarginBySegment.
  ///
  /// In en, this message translates to:
  /// **'Margin by segment'**
  String get bmMarginBySegment;

  /// No description provided for @bmPnlNoteAllVat.
  ///
  /// In en, this message translates to:
  /// **'All values VAT excluded'**
  String get bmPnlNoteAllVat;

  /// No description provided for @bmPnlNoteShipping.
  ///
  /// In en, this message translates to:
  /// **'Shipping excluded (at customer expense)'**
  String get bmPnlNoteShipping;

  /// No description provided for @bmPnlNoteOpex.
  ///
  /// In en, this message translates to:
  /// **'Structural OPEX to be defined for EBITDA'**
  String get bmPnlNoteOpex;

  /// No description provided for @bmPnlNoteExclusive.
  ///
  /// In en, this message translates to:
  /// **'Exclusive: average 4 plots/client (€137.70/month net)'**
  String get bmPnlNoteExclusive;

  /// No description provided for @bmTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get bmTarget;

  /// No description provided for @bmChannelsLabel.
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get bmChannelsLabel;

  /// No description provided for @bmConversionLabel.
  ///
  /// In en, this message translates to:
  /// **'Conversion'**
  String get bmConversionLabel;

  /// No description provided for @bmD2cExclusiveTarget.
  ///
  /// In en, this message translates to:
  /// **'Wealthy families, foodies, eco-conscious, experiential gifts'**
  String get bmD2cExclusiveTarget;

  /// No description provided for @bmD2cSharedTarget.
  ///
  /// In en, this message translates to:
  /// **'Families, curious consumers, first km0 approach'**
  String get bmD2cSharedTarget;

  /// No description provided for @bmB2bWelfareTarget.
  ///
  /// In en, this message translates to:
  /// **'HR managers, welfare heads, SMEs 20-200 employees'**
  String get bmB2bWelfareTarget;

  /// No description provided for @bmMktExclusiveCh1.
  ///
  /// In en, this message translates to:
  /// **'Instagram/TikTok (garden videos, unboxing)'**
  String get bmMktExclusiveCh1;

  /// No description provided for @bmMktExclusiveCh2.
  ///
  /// In en, this message translates to:
  /// **'Micro food/lifestyle influencers (5-50k)'**
  String get bmMktExclusiveCh2;

  /// No description provided for @bmMktExclusiveCh3.
  ///
  /// In en, this message translates to:
  /// **'Google Ads (\"adopted garden\", \"km0\")'**
  String get bmMktExclusiveCh3;

  /// No description provided for @bmMktExclusiveCh4.
  ///
  /// In en, this message translates to:
  /// **'Food/bio/wellness fairs'**
  String get bmMktExclusiveCh4;

  /// No description provided for @bmMktExclusiveCh5.
  ///
  /// In en, this message translates to:
  /// **'Referral program (€5/month discount)'**
  String get bmMktExclusiveCh5;

  /// No description provided for @bmMktExclusiveConv.
  ///
  /// In en, this message translates to:
  /// **'Landing page → 1-month trial → subscription'**
  String get bmMktExclusiveConv;

  /// No description provided for @bmMktSharedCh1.
  ///
  /// In en, this message translates to:
  /// **'Co-branding restaurants/agriturismos/hotels (QR code, dedicated landing)'**
  String get bmMktSharedCh1;

  /// No description provided for @bmMktSharedCh2.
  ///
  /// In en, this message translates to:
  /// **'Organic social (community, recipes)'**
  String get bmMktSharedCh2;

  /// No description provided for @bmMktSharedCh3.
  ///
  /// In en, this message translates to:
  /// **'Local Facebook Groups'**
  String get bmMktSharedCh3;

  /// No description provided for @bmMktSharedCh4.
  ///
  /// In en, this message translates to:
  /// **'SEO blog (seasonal recipes, km0)'**
  String get bmMktSharedCh4;

  /// No description provided for @bmMktSharedCh5.
  ///
  /// In en, this message translates to:
  /// **'Local events'**
  String get bmMktSharedCh5;

  /// No description provided for @bmMktSharedCh6.
  ///
  /// In en, this message translates to:
  /// **'Upsell → Exclusive after 3-6 months'**
  String get bmMktSharedCh6;

  /// No description provided for @bmMktSharedConv.
  ///
  /// In en, this message translates to:
  /// **'Low price (€29 or €20 co-branding) = volume'**
  String get bmMktSharedConv;

  /// No description provided for @bmMktSharedHighlight.
  ///
  /// In en, this message translates to:
  /// **'Co-branding: €9 discount to customer (→ €20/month), free for partner. Qualified leads at zero cost.'**
  String get bmMktSharedHighlight;

  /// No description provided for @bmMktB2bCh1.
  ///
  /// In en, this message translates to:
  /// **'LinkedIn (outbound + HR content)'**
  String get bmMktB2bCh1;

  /// No description provided for @bmMktB2bCh2.
  ///
  /// In en, this message translates to:
  /// **'Welfare platform partnerships'**
  String get bmMktB2bCh2;

  /// No description provided for @bmMktB2bCh3.
  ///
  /// In en, this message translates to:
  /// **'Direct sales (demo)'**
  String get bmMktB2bCh3;

  /// No description provided for @bmMktB2bCh4.
  ///
  /// In en, this message translates to:
  /// **'HR/corporate welfare fairs'**
  String get bmMktB2bCh4;

  /// No description provided for @bmMktB2bCh5.
  ///
  /// In en, this message translates to:
  /// **'Corporate case studies'**
  String get bmMktB2bCh5;

  /// No description provided for @bmMktB2bConv.
  ///
  /// In en, this message translates to:
  /// **'Free 1-month demo (10 employees) → annual contract'**
  String get bmMktB2bConv;

  /// No description provided for @bmMktB2bHighlight.
  ///
  /// In en, this message translates to:
  /// **'High LTV, low churn, predictable volume. Price: €20/month per employee (discount from €29).'**
  String get bmMktB2bHighlight;

  /// No description provided for @bmPricingByChannel.
  ///
  /// In en, this message translates to:
  /// **'Pricing by acquisition channel'**
  String get bmPricingByChannel;

  /// No description provided for @bmChannel.
  ///
  /// In en, this message translates to:
  /// **'Channel'**
  String get bmChannel;

  /// No description provided for @bmNetRevenue.
  ///
  /// In en, this message translates to:
  /// **'Net revenue'**
  String get bmNetRevenue;

  /// No description provided for @bmDiscountLabel.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get bmDiscountLabel;

  /// No description provided for @bmCacVsLtv.
  ///
  /// In en, this message translates to:
  /// **'CAC vs LTV (12 months)'**
  String get bmCacVsLtv;

  /// No description provided for @bmCacNotes.
  ///
  /// In en, this message translates to:
  /// **'CAC Notes:'**
  String get bmCacNotes;

  /// No description provided for @bmCacNoteCoBranding.
  ///
  /// In en, this message translates to:
  /// **'Co-branding: CAC = €7.38 net discount (VAT excl.)'**
  String get bmCacNoteCoBranding;

  /// No description provided for @bmCacNoteB2b.
  ///
  /// In en, this message translates to:
  /// **'B2B: CAC per company ~€600, amortized over ~30 employees'**
  String get bmCacNoteB2b;

  /// No description provided for @bmCacNoteLtv.
  ///
  /// In en, this message translates to:
  /// **'LTV calculated on net gross margin x 12 months'**
  String get bmCacNoteLtv;

  /// No description provided for @bmCacNoteSustainable.
  ///
  /// In en, this message translates to:
  /// **'All segments above 6x = sustainable'**
  String get bmCacNoteSustainable;

  /// No description provided for @bmExclusiveOnePlot.
  ///
  /// In en, this message translates to:
  /// **'Exclusive (1 plot)'**
  String get bmExclusiveOnePlot;

  /// No description provided for @bmExclusiveFourPlots.
  ///
  /// In en, this message translates to:
  /// **'Exclusive (4 plots)'**
  String get bmExclusiveFourPlots;

  /// No description provided for @bmSharedDirect.
  ///
  /// In en, this message translates to:
  /// **'Shared (direct)'**
  String get bmSharedDirect;

  /// No description provided for @bmSharedCoBranding.
  ///
  /// In en, this message translates to:
  /// **'Shared (co-branding)'**
  String get bmSharedCoBranding;

  /// No description provided for @bmExclusiveFourLotsDesc.
  ///
  /// In en, this message translates to:
  /// **'Exclusive (4 plots → €34.43/plot)'**
  String get bmExclusiveFourLotsDesc;

  /// No description provided for @bmNotesColon.
  ///
  /// In en, this message translates to:
  /// **'Notes:'**
  String get bmNotesColon;

  /// No description provided for @assumptionRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue Assumptions'**
  String get assumptionRevenue;

  /// No description provided for @assumptionCost.
  ///
  /// In en, this message translates to:
  /// **'Cost Assumptions'**
  String get assumptionCost;

  /// No description provided for @assumptionFunnel.
  ///
  /// In en, this message translates to:
  /// **'Funnel & Conversion'**
  String get assumptionFunnel;

  /// No description provided for @assumptionChurn.
  ///
  /// In en, this message translates to:
  /// **'Churn & Retention'**
  String get assumptionChurn;

  /// No description provided for @assumptionUnitEconomics.
  ///
  /// In en, this message translates to:
  /// **'Unit Economics'**
  String get assumptionUnitEconomics;

  /// No description provided for @whatIfTitle.
  ///
  /// In en, this message translates to:
  /// **'What-If — Adjust the Plan'**
  String get whatIfTitle;

  /// No description provided for @whatIfSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Toggle scenarios on/off to see the impact on the budget'**
  String get whatIfSubtitle;

  /// No description provided for @whatIfInitialCapital.
  ///
  /// In en, this message translates to:
  /// **'Initial Capitalization'**
  String get whatIfInitialCapital;

  /// No description provided for @whatIfOverflow.
  ///
  /// In en, this message translates to:
  /// **'Overflow!'**
  String get whatIfOverflow;

  /// No description provided for @whatIfGrowthScenarios.
  ///
  /// In en, this message translates to:
  /// **'Growth Scenarios'**
  String get whatIfGrowthScenarios;

  /// No description provided for @whatIfCeProjection.
  ///
  /// In en, this message translates to:
  /// **'Projected P&L (18 Months)'**
  String get whatIfCeProjection;

  /// No description provided for @whatIfCashPosition.
  ///
  /// In en, this message translates to:
  /// **'Cash Position (18 Months)'**
  String get whatIfCashPosition;

  /// No description provided for @whatIfPnlTrend.
  ///
  /// In en, this message translates to:
  /// **'Monthly P&L Trend'**
  String get whatIfPnlTrend;

  /// No description provided for @whatIfRunwayValue.
  ///
  /// In en, this message translates to:
  /// **'{count} months'**
  String whatIfRunwayValue(int count);

  /// No description provided for @whatIfRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get whatIfRevenue;

  /// No description provided for @whatIfCosts.
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get whatIfCosts;

  /// No description provided for @whatIfMargin.
  ///
  /// In en, this message translates to:
  /// **'Margin'**
  String get whatIfMargin;

  /// No description provided for @whatIfGrossMargin.
  ///
  /// In en, this message translates to:
  /// **'Gross Margin'**
  String get whatIfGrossMargin;

  /// No description provided for @whatIfFixedCosts.
  ///
  /// In en, this message translates to:
  /// **'Fixed Costs'**
  String get whatIfFixedCosts;

  /// No description provided for @whatIfBaseLegend.
  ///
  /// In en, this message translates to:
  /// **'Base'**
  String get whatIfBaseLegend;

  /// No description provided for @whatIfNegative.
  ///
  /// In en, this message translates to:
  /// **'Negative'**
  String get whatIfNegative;

  /// No description provided for @whatIfExportTooltip.
  ///
  /// In en, this message translates to:
  /// **'Export Excel'**
  String get whatIfExportTooltip;

  /// No description provided for @whatIfExcelScenariosTitle.
  ///
  /// In en, this message translates to:
  /// **'What-If Scenarios'**
  String get whatIfExcelScenariosTitle;

  /// No description provided for @whatIfExcelStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get whatIfExcelStatus;

  /// No description provided for @whatIfExcelType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get whatIfExcelType;

  /// No description provided for @whatIfExcelActive.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE'**
  String get whatIfExcelActive;

  /// No description provided for @whatIfExcelOff.
  ///
  /// In en, this message translates to:
  /// **'OFF'**
  String get whatIfExcelOff;

  /// No description provided for @whatIfExcelBase.
  ///
  /// In en, this message translates to:
  /// **'Base'**
  String get whatIfExcelBase;

  /// No description provided for @whatIfExcelDifferential.
  ///
  /// In en, this message translates to:
  /// **'Differential'**
  String get whatIfExcelDifferential;

  /// No description provided for @whatIfExcelCeTitle.
  ///
  /// In en, this message translates to:
  /// **'Projected Income Statement (18 Months)'**
  String get whatIfExcelCeTitle;

  /// No description provided for @whatIfExcelInitialCash.
  ///
  /// In en, this message translates to:
  /// **'Initial Cash: {amount}'**
  String whatIfExcelInitialCash(String amount);

  /// No description provided for @whatIfExcelBaseCash.
  ///
  /// In en, this message translates to:
  /// **'Base Cash'**
  String get whatIfExcelBaseCash;

  /// No description provided for @whatIfExcelTotalCash.
  ///
  /// In en, this message translates to:
  /// **'TOTAL CASH'**
  String get whatIfExcelTotalCash;

  /// No description provided for @whatIfExcelMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get whatIfExcelMonth;

  /// No description provided for @whatIfExcelTotalCosts.
  ///
  /// In en, this message translates to:
  /// **'Total Costs'**
  String get whatIfExcelTotalCosts;

  /// No description provided for @whatIfExcelMarginPct.
  ///
  /// In en, this message translates to:
  /// **'Margin %'**
  String get whatIfExcelMarginPct;

  /// No description provided for @whatIfExcelTotal.
  ///
  /// In en, this message translates to:
  /// **'TOTAL'**
  String get whatIfExcelTotal;

  /// No description provided for @whatIfExcelDelta.
  ///
  /// In en, this message translates to:
  /// **'Delta: {name}'**
  String whatIfExcelDelta(String name);

  /// No description provided for @pdPitchDeck.
  ///
  /// In en, this message translates to:
  /// **'PITCH DECK'**
  String get pdPitchDeck;

  /// No description provided for @pdNavigateHint.
  ///
  /// In en, this message translates to:
  /// **'← → to navigate'**
  String get pdNavigateHint;

  /// No description provided for @pdCollapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get pdCollapse;

  /// No description provided for @pdExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand'**
  String get pdExpand;

  /// No description provided for @pdFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Fullscreen'**
  String get pdFullscreen;

  /// No description provided for @pdExit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get pdExit;

  /// No description provided for @pdSlideCover.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get pdSlideCover;

  /// No description provided for @pdSlideConcept.
  ///
  /// In en, this message translates to:
  /// **'The Concept'**
  String get pdSlideConcept;

  /// No description provided for @pdSlideRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue Lines'**
  String get pdSlideRevenue;

  /// No description provided for @pdSlideD2c.
  ///
  /// In en, this message translates to:
  /// **'D2C Acquisition'**
  String get pdSlideD2c;

  /// No description provided for @pdSlideTraction.
  ///
  /// In en, this message translates to:
  /// **'Traction'**
  String get pdSlideTraction;

  /// No description provided for @pdSlideUnitEconomics.
  ///
  /// In en, this message translates to:
  /// **'Unit Economics'**
  String get pdSlideUnitEconomics;

  /// No description provided for @pdSlideGrowth.
  ///
  /// In en, this message translates to:
  /// **'Growth Scenarios'**
  String get pdSlideGrowth;

  /// No description provided for @pdSlidePlatform.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get pdSlidePlatform;

  /// No description provided for @pdSlideScore.
  ///
  /// In en, this message translates to:
  /// **'Investor Score'**
  String get pdSlideScore;

  /// No description provided for @pdSlideWhy.
  ///
  /// In en, this message translates to:
  /// **'Why Oyster Bay'**
  String get pdSlideWhy;

  /// No description provided for @pdSlideClosing.
  ///
  /// In en, this message translates to:
  /// **'Closing'**
  String get pdSlideClosing;

  /// No description provided for @pdDealPresentation.
  ///
  /// In en, this message translates to:
  /// **'DEAL PRESENTATION'**
  String get pdDealPresentation;

  /// No description provided for @pdHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Grow real Italian\nfarmland from '**
  String get pdHeroTitle;

  /// No description provided for @pdHeroTitleAccent.
  ///
  /// In en, this message translates to:
  /// **'home'**
  String get pdHeroTitleAccent;

  /// No description provided for @pdHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your land. Your farmer. Your harvest. DOP certified agriculture delivered to your door — fresh or transformed into artisanal preserves.'**
  String get pdHeroSubtitle;

  /// No description provided for @pdHeroStatLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages live'**
  String get pdHeroStatLanguages;

  /// No description provided for @pdHeroStatEmployees.
  ///
  /// In en, this message translates to:
  /// **'Employees committed'**
  String get pdHeroStatEmployees;

  /// No description provided for @pdHeroStatEsrs.
  ///
  /// In en, this message translates to:
  /// **'ESRS indicators'**
  String get pdHeroStatEsrs;

  /// No description provided for @pdHeroStatMargin.
  ///
  /// In en, this message translates to:
  /// **'Gross margin'**
  String get pdHeroStatMargin;

  /// No description provided for @pdHeroPresentedBy.
  ///
  /// In en, this message translates to:
  /// **'Presented by '**
  String get pdHeroPresentedBy;

  /// No description provided for @pdHeroVenture.
  ///
  /// In en, this message translates to:
  /// **' — Pre-seed Venture Studio, Naples'**
  String get pdHeroVenture;

  /// No description provided for @pdConceptTitle.
  ///
  /// In en, this message translates to:
  /// **'Real farming. Real land.\nReal farmers. From your phone.'**
  String get pdConceptTitle;

  /// No description provided for @pdConceptDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose your crops from a seasonal DOP catalogue. A professional farmer cultivates your plot. Follow every step live on the platform. Receive the harvest at home — fresh vegetables or artisanal preserves.'**
  String get pdConceptDesc;

  /// No description provided for @pdConceptStep1.
  ///
  /// In en, this message translates to:
  /// **'You choose'**
  String get pdConceptStep1;

  /// No description provided for @pdConceptStep2.
  ///
  /// In en, this message translates to:
  /// **'Farmer grows'**
  String get pdConceptStep2;

  /// No description provided for @pdConceptStep3.
  ///
  /// In en, this message translates to:
  /// **'You follow live'**
  String get pdConceptStep3;

  /// No description provided for @pdConceptStep4.
  ///
  /// In en, this message translates to:
  /// **'Harvest at home'**
  String get pdConceptStep4;

  /// No description provided for @pdRevenueLabel.
  ///
  /// In en, this message translates to:
  /// **'Three Revenue Lines'**
  String get pdRevenueLabel;

  /// No description provided for @pdRevenueTitle.
  ///
  /// In en, this message translates to:
  /// **'From premium exclusive\nto corporate welfare'**
  String get pdRevenueTitle;

  /// No description provided for @pdExclusiveGarden.
  ///
  /// In en, this message translates to:
  /// **'Exclusive Garden'**
  String get pdExclusiveGarden;

  /// No description provided for @pdExclusiveDesc.
  ///
  /// In en, this message translates to:
  /// **'Your land. Your farmer. Your harvest. Full control over crops, methods, and timing. Premium DOP experience.'**
  String get pdExclusiveDesc;

  /// No description provided for @pdSharedGarden.
  ///
  /// In en, this message translates to:
  /// **'Shared Garden'**
  String get pdSharedGarden;

  /// No description provided for @pdSharedDesc.
  ///
  /// In en, this message translates to:
  /// **'Same products. Same quality. Costs shared with other growers. Seasonal catalogue, gamification, community.'**
  String get pdSharedDesc;

  /// No description provided for @pdB2bCorporate.
  ///
  /// In en, this message translates to:
  /// **'B2B Corporate'**
  String get pdB2bCorporate;

  /// No description provided for @pdB2bDesc.
  ///
  /// In en, this message translates to:
  /// **'Employee benefit. Every subscription generates 26 ESRS indicators for CSRD. Engagement + ESG from one product.'**
  String get pdB2bDesc;

  /// No description provided for @pdQrLabel.
  ///
  /// In en, this message translates to:
  /// **'D2C Acquisition Model'**
  String get pdQrLabel;

  /// No description provided for @pdQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Every package sold is\na customer acquisition channel'**
  String get pdQrTitle;

  /// No description provided for @pdQrDesc.
  ///
  /// In en, this message translates to:
  /// **'Partnerships with Italian food brands that place a QR code on packaging. Brand gifts the adoption, we acquire customers at zero CAC.'**
  String get pdQrDesc;

  /// No description provided for @pdQrStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Customer buys'**
  String get pdQrStep1Title;

  /// No description provided for @pdQrStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Mozzarella or pastry\nwith QR on package'**
  String get pdQrStep1Desc;

  /// No description provided for @pdQrStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Scans QR'**
  String get pdQrStep2Title;

  /// No description provided for @pdQrStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Co-branded landing\nexplaining the project'**
  String get pdQrStep2Desc;

  /// No description provided for @pdQrStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Gets free land'**
  String get pdQrStep3Title;

  /// No description provided for @pdQrStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Brand gifts a plot\ncustomer starts growing'**
  String get pdQrStep3Desc;

  /// No description provided for @pdQrStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Activates paid'**
  String get pdQrStep4Title;

  /// No description provided for @pdQrStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'€23.77/mo shared\n€120+/mo exclusive'**
  String get pdQrStep4Desc;

  /// No description provided for @pdQrFooter.
  ///
  /// In en, this message translates to:
  /// **'2 signed agreements: Caseificio La Pagliara (#1 TripAdvisor Caianello) + Sapori Veri (€40M revenue, EU/Asia distribution).'**
  String get pdQrFooter;

  /// No description provided for @pdQrPartner1.
  ///
  /// In en, this message translates to:
  /// **'Caseificio La Pagliara'**
  String get pdQrPartner1;

  /// No description provided for @pdQrPartner1Desc.
  ///
  /// In en, this message translates to:
  /// **'#1 TripAdvisor Caianello, e-commerce, Naples store — premium D2C target'**
  String get pdQrPartner1Desc;

  /// No description provided for @pdQrPartner2.
  ///
  /// In en, this message translates to:
  /// **'Sapori Veri'**
  String get pdQrPartner2;

  /// No description provided for @pdQrPartner2Desc.
  ///
  /// In en, this message translates to:
  /// **'€40M revenue, 150+ employees, millions of packages/year — industrial B2B2C channel'**
  String get pdQrPartner2Desc;

  /// No description provided for @pdTractionTitle.
  ///
  /// In en, this message translates to:
  /// **'Platform live. Contracts signed.\nIndustrial partners on board.'**
  String get pdTractionTitle;

  /// No description provided for @pdTractionStat1Value.
  ///
  /// In en, this message translates to:
  /// **'70'**
  String get pdTractionStat1Value;

  /// No description provided for @pdTractionStat1Label.
  ///
  /// In en, this message translates to:
  /// **'confirmed B2B employees'**
  String get pdTractionStat1Label;

  /// No description provided for @pdTractionStat2Value.
  ///
  /// In en, this message translates to:
  /// **'2'**
  String get pdTractionStat2Value;

  /// No description provided for @pdTractionStat2Label.
  ///
  /// In en, this message translates to:
  /// **'signed QR co-branding agreements'**
  String get pdTractionStat2Label;

  /// No description provided for @pdTractionStat3Value.
  ///
  /// In en, this message translates to:
  /// **'€40M'**
  String get pdTractionStat3Value;

  /// No description provided for @pdTractionStat3Label.
  ///
  /// In en, this message translates to:
  /// **'aggregate partner revenue'**
  String get pdTractionStat3Label;

  /// No description provided for @pdTractionStat4Value.
  ///
  /// In en, this message translates to:
  /// **'5'**
  String get pdTractionStat4Value;

  /// No description provided for @pdTractionStat4Label.
  ///
  /// In en, this message translates to:
  /// **'platform languages live'**
  String get pdTractionStat4Label;

  /// No description provided for @pdTractionCompany.
  ///
  /// In en, this message translates to:
  /// **'COMPANY'**
  String get pdTractionCompany;

  /// No description provided for @pdTractionEmployees.
  ///
  /// In en, this message translates to:
  /// **'EMPLOYEES'**
  String get pdTractionEmployees;

  /// No description provided for @pdTractionStatus.
  ///
  /// In en, this message translates to:
  /// **'STATUS'**
  String get pdTractionStatus;

  /// No description provided for @pdTractionType.
  ///
  /// In en, this message translates to:
  /// **'TYPE'**
  String get pdTractionType;

  /// No description provided for @pdStatusCommitted.
  ///
  /// In en, this message translates to:
  /// **'Committed'**
  String get pdStatusCommitted;

  /// No description provided for @pdStatusPipeline.
  ///
  /// In en, this message translates to:
  /// **'Pipeline'**
  String get pdStatusPipeline;

  /// No description provided for @pdStatusEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Email sent'**
  String get pdStatusEmailSent;

  /// No description provided for @pdTypeCorporateWelfare.
  ///
  /// In en, this message translates to:
  /// **'Corporate Welfare'**
  String get pdTypeCorporateWelfare;

  /// No description provided for @pdTypeQrCoBranding.
  ///
  /// In en, this message translates to:
  /// **'QR Co-branding'**
  String get pdTypeQrCoBranding;

  /// No description provided for @pdUeTitle.
  ///
  /// In en, this message translates to:
  /// **'60.2% gross margin. Zero fixed costs.\nEverything scales with clients.'**
  String get pdUeTitle;

  /// No description provided for @pdUeGrossMargin.
  ///
  /// In en, this message translates to:
  /// **'Gross Margin'**
  String get pdUeGrossMargin;

  /// No description provided for @pdUeGrossMarginValue.
  ///
  /// In en, this message translates to:
  /// **'60.2%'**
  String get pdUeGrossMarginValue;

  /// No description provided for @pdUeGrossMarginDesc.
  ///
  /// In en, this message translates to:
  /// **'Shared 61% · Exclusive 60% · B2B 54%'**
  String get pdUeGrossMarginDesc;

  /// No description provided for @pdUeLtvExclusive.
  ///
  /// In en, this message translates to:
  /// **'LTV:CAC Exclusive'**
  String get pdUeLtvExclusive;

  /// No description provided for @pdUeLtvExclusiveValue.
  ///
  /// In en, this message translates to:
  /// **'18x'**
  String get pdUeLtvExclusiveValue;

  /// No description provided for @pdUeLtvB2b.
  ///
  /// In en, this message translates to:
  /// **'LTV:CAC B2B'**
  String get pdUeLtvB2b;

  /// No description provided for @pdUeLtvB2bValue.
  ///
  /// In en, this message translates to:
  /// **'6.5x'**
  String get pdUeLtvB2bValue;

  /// No description provided for @pdUeFixedCosts.
  ///
  /// In en, this message translates to:
  /// **'Fixed supplier costs'**
  String get pdUeFixedCosts;

  /// No description provided for @pdUeFixedCostsValue.
  ///
  /// In en, this message translates to:
  /// **'€0'**
  String get pdUeFixedCostsValue;

  /// No description provided for @pdUeArpu.
  ///
  /// In en, this message translates to:
  /// **'ARPU Shared'**
  String get pdUeArpu;

  /// No description provided for @pdUeArpuValue.
  ///
  /// In en, this message translates to:
  /// **'€285/year'**
  String get pdUeArpuValue;

  /// No description provided for @pdUeCogsTitle.
  ///
  /// In en, this message translates to:
  /// **'COGS Model'**
  String get pdUeCogsTitle;

  /// No description provided for @pdUeCogsDesc.
  ///
  /// In en, this message translates to:
  /// **'Costs scale proportionally. €9.16/plot/mo shared, €13.74 exclusive. Zero clients = zero COGS.'**
  String get pdUeCogsDesc;

  /// No description provided for @pdUeSupplyTitle.
  ///
  /// In en, this message translates to:
  /// **'Supply Chain'**
  String get pdUeSupplyTitle;

  /// No description provided for @pdUeSupplyDesc.
  ///
  /// In en, this message translates to:
  /// **'Certified DOP suppliers with agreed terms. Agro Nocerino Sarnese, Campania.'**
  String get pdUeSupplyDesc;

  /// No description provided for @pdUeBreakevenTitle.
  ///
  /// In en, this message translates to:
  /// **'Breakeven'**
  String get pdUeBreakevenTitle;

  /// No description provided for @pdUeBreakevenDesc.
  ///
  /// In en, this message translates to:
  /// **'Operational breakeven M13. MRR M18: €311K. ARR run-rate €3.74M. EBITDA M18: €101K/month.'**
  String get pdUeBreakevenDesc;

  /// No description provided for @pdGrowthLabel.
  ///
  /// In en, this message translates to:
  /// **'Pre-Seed Round'**
  String get pdGrowthLabel;

  /// No description provided for @pdGrowthTitle.
  ///
  /// In en, this message translates to:
  /// **'Modular growth scenarios.\nYou choose the level of ambition.'**
  String get pdGrowthTitle;

  /// No description provided for @pdGrowthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Base plan plus three growth modules the investor can activate.'**
  String get pdGrowthSubtitle;

  /// No description provided for @pdGrowthBase.
  ///
  /// In en, this message translates to:
  /// **'Base Plan'**
  String get pdGrowthBase;

  /// No description provided for @pdGrowthBaseDesc.
  ///
  /// In en, this message translates to:
  /// **'2 devs, CTO, 1 sales, marketing. Breakeven M13. 2,876 subs M12, MRR €311K at M18.'**
  String get pdGrowthBaseDesc;

  /// No description provided for @pdGrowthD1.
  ///
  /// In en, this message translates to:
  /// **'D1 — Commercial Expansion'**
  String get pdGrowthD1;

  /// No description provided for @pdGrowthD1Desc.
  ///
  /// In en, this message translates to:
  /// **'Sales manager + 3 reps + aggressive marketing. Doubles B2B subscribers.'**
  String get pdGrowthD1Desc;

  /// No description provided for @pdGrowthD2.
  ///
  /// In en, this message translates to:
  /// **'D2 — Dev Scale-Up'**
  String get pdGrowthD2;

  /// No description provided for @pdGrowthD2Desc.
  ///
  /// In en, this message translates to:
  /// **'3rd dev + UX + API welfare integrations. Native app, ESG dashboard advanced.'**
  String get pdGrowthD2Desc;

  /// No description provided for @pdGrowthD3.
  ///
  /// In en, this message translates to:
  /// **'D3 — Operations & Logistics'**
  String get pdGrowthD3;

  /// No description provided for @pdGrowthD3Desc.
  ///
  /// In en, this message translates to:
  /// **'Logistics hub, cold chain, courier partnerships, order automation.'**
  String get pdGrowthD3Desc;

  /// No description provided for @pdGrowthFooter.
  ///
  /// In en, this message translates to:
  /// **'Toggle scenarios in the deal management platform to see P&L change in real time.'**
  String get pdGrowthFooter;

  /// No description provided for @pdPlatformLabel.
  ///
  /// In en, this message translates to:
  /// **'Deal Management Platform'**
  String get pdPlatformLabel;

  /// No description provided for @pdPlatformTitle.
  ///
  /// In en, this message translates to:
  /// **'Not a static PDF.\nA live system for your analysis.'**
  String get pdPlatformTitle;

  /// No description provided for @pdPlatformSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Dedicated financial management platform. Full access after the call.'**
  String get pdPlatformSubtitle;

  /// No description provided for @pdPfMonthlyPl.
  ///
  /// In en, this message translates to:
  /// **'Monthly P&L'**
  String get pdPfMonthlyPl;

  /// No description provided for @pdPfMonthlyPlDesc.
  ///
  /// In en, this message translates to:
  /// **'M1-M18 income statement'**
  String get pdPfMonthlyPlDesc;

  /// No description provided for @pdPfCashFlow.
  ///
  /// In en, this message translates to:
  /// **'Cash Flow'**
  String get pdPfCashFlow;

  /// No description provided for @pdPfCashFlowDesc.
  ///
  /// In en, this message translates to:
  /// **'Burn rate, runway, break-even'**
  String get pdPfCashFlowDesc;

  /// No description provided for @pdPfWhatIf.
  ///
  /// In en, this message translates to:
  /// **'What-If'**
  String get pdPfWhatIf;

  /// No description provided for @pdPfWhatIfDesc.
  ///
  /// In en, this message translates to:
  /// **'Toggle growth modules'**
  String get pdPfWhatIfDesc;

  /// No description provided for @pdPfGrowthMetrics.
  ///
  /// In en, this message translates to:
  /// **'Growth Metrics'**
  String get pdPfGrowthMetrics;

  /// No description provided for @pdPfGrowthMetricsDesc.
  ///
  /// In en, this message translates to:
  /// **'Subs, churn, production'**
  String get pdPfGrowthMetricsDesc;

  /// No description provided for @pdPfBusinessModel.
  ///
  /// In en, this message translates to:
  /// **'Business Model'**
  String get pdPfBusinessModel;

  /// No description provided for @pdPfBusinessModelDesc.
  ///
  /// In en, this message translates to:
  /// **'Margins, CAC vs LTV'**
  String get pdPfBusinessModelDesc;

  /// No description provided for @pdPfEsg.
  ///
  /// In en, this message translates to:
  /// **'ESG Dashboard'**
  String get pdPfEsg;

  /// No description provided for @pdPfEsgDesc.
  ///
  /// In en, this message translates to:
  /// **'26 ESRS indicators'**
  String get pdPfEsgDesc;

  /// No description provided for @pdScoreTitle.
  ///
  /// In en, this message translates to:
  /// **'How we evaluate\nevery deal.'**
  String get pdScoreTitle;

  /// No description provided for @pdScoreBadge.
  ///
  /// In en, this message translates to:
  /// **'INVESTOR SCORE'**
  String get pdScoreBadge;

  /// No description provided for @pdScoreTop20.
  ///
  /// In en, this message translates to:
  /// **'Top 20% of deals evaluated'**
  String get pdScoreTop20;

  /// No description provided for @pdScoreFounder.
  ///
  /// In en, this message translates to:
  /// **'Founder'**
  String get pdScoreFounder;

  /// No description provided for @pdScoreFounderDesc.
  ///
  /// In en, this message translates to:
  /// **'Domain expertise, track record, coachability, commitment. Evaluated through direct interview and background verification. Strong vision and execution capability.'**
  String get pdScoreFounderDesc;

  /// No description provided for @pdScoreMarket.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get pdScoreMarket;

  /// No description provided for @pdScoreMarketDesc.
  ///
  /// In en, this message translates to:
  /// **'TAM, growth rate, timing, regulatory drivers. €180B DOP/IGP market + 50,000 companies subject to CSRD. Massive and growing. Perfect timing with EU sustainability mandates.'**
  String get pdScoreMarketDesc;

  /// No description provided for @pdScoreProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get pdScoreProduct;

  /// No description provided for @pdScoreProductDesc.
  ///
  /// In en, this message translates to:
  /// **'MVP state, user feedback, buildability, technical moat. Platform live in 5 languages. Management system built. App native in roadmap. Strong user engagement metrics.'**
  String get pdScoreProductDesc;

  /// No description provided for @pdScoreUnitEcon.
  ///
  /// In en, this message translates to:
  /// **'Unit Economics'**
  String get pdScoreUnitEcon;

  /// No description provided for @pdScoreUnitEconDesc.
  ///
  /// In en, this message translates to:
  /// **'CAC, LTV, margins, pricing power, multi-market potential, network effects. 61% gross margin. All LTV:CAC above 6x. COGS proportional — infinite scalability with zero fixed supplier costs.'**
  String get pdScoreUnitEconDesc;

  /// No description provided for @pdScoreMoat.
  ///
  /// In en, this message translates to:
  /// **'Moat'**
  String get pdScoreMoat;

  /// No description provided for @pdScoreMoatDesc.
  ///
  /// In en, this message translates to:
  /// **'Defensible advantage, IP, barriers to entry, unique assets. DOP certified supply chain, proprietary platform, 26 ESRS indicators, brand, farmer network. Hard to replicate at scale.'**
  String get pdScoreMoatDesc;

  /// No description provided for @pdScoreInvReady.
  ///
  /// In en, this message translates to:
  /// **'Inv. Readiness'**
  String get pdScoreInvReady;

  /// No description provided for @pdScoreInvReadyDesc.
  ///
  /// In en, this message translates to:
  /// **'Data room quality, pitch clarity, financial structure. Full deal management platform with P&L, what-if scenarios, ESG dashboard. Budget reviewed by independent financial advisor.'**
  String get pdScoreInvReadyDesc;

  /// No description provided for @pdRadarFounder.
  ///
  /// In en, this message translates to:
  /// **'FOUNDER'**
  String get pdRadarFounder;

  /// No description provided for @pdRadarMarket.
  ///
  /// In en, this message translates to:
  /// **'MARKET'**
  String get pdRadarMarket;

  /// No description provided for @pdRadarProduct.
  ///
  /// In en, this message translates to:
  /// **'PRODUCT'**
  String get pdRadarProduct;

  /// No description provided for @pdRadarUnitEcon.
  ///
  /// In en, this message translates to:
  /// **'UNIT ECON'**
  String get pdRadarUnitEcon;

  /// No description provided for @pdRadarMoat.
  ///
  /// In en, this message translates to:
  /// **'MOAT'**
  String get pdRadarMoat;

  /// No description provided for @pdRadarInvReady.
  ///
  /// In en, this message translates to:
  /// **'INV. READY'**
  String get pdRadarInvReady;

  /// No description provided for @pdWhyTitle.
  ///
  /// In en, this message translates to:
  /// **'Italy is the heart of\nEurope\'s food system.'**
  String get pdWhyTitle;

  /// No description provided for @pdWhyDopTitle.
  ///
  /// In en, this message translates to:
  /// **'Largest DOP/IGP producer'**
  String get pdWhyDopTitle;

  /// No description provided for @pdWhyDopDesc.
  ///
  /// In en, this message translates to:
  /// **'Italy is the largest DOP and IGP producer in Europe. The food system is exactly what you invest in.'**
  String get pdWhyDopDesc;

  /// No description provided for @pdWhyCsrdTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic CSRD data'**
  String get pdWhyCsrdTitle;

  /// No description provided for @pdWhyCsrdDesc.
  ///
  /// In en, this message translates to:
  /// **'Every subscription generates 26 ESRS indicators automatically from real field operations.'**
  String get pdWhyCsrdDesc;

  /// No description provided for @pdWhyTechTitle.
  ///
  /// In en, this message translates to:
  /// **'Farm to table with tech'**
  String get pdWhyTechTitle;

  /// No description provided for @pdWhyTechDesc.
  ///
  /// In en, this message translates to:
  /// **'From AgTech to consumer — across the entire food value chain with digital engagement.'**
  String get pdWhyTechDesc;

  /// No description provided for @pdClosingBadge.
  ///
  /// In en, this message translates to:
  /// **'INVESTOR × COMPANY'**
  String get pdClosingBadge;

  /// No description provided for @pdClosingTitle.
  ///
  /// In en, this message translates to:
  /// **'What questions do you have?'**
  String get pdClosingTitle;

  /// No description provided for @pdClosingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'After this call we\'ll send you access to the deal management platform\nwhere you can run your own analysis on the full financials and growth scenarios.'**
  String get pdClosingSubtitle;

  /// No description provided for @pdContactLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get pdContactLabel;

  /// No description provided for @pdPlatformContactLabel.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get pdPlatformContactLabel;

  /// No description provided for @pdVentureLabel.
  ///
  /// In en, this message translates to:
  /// **'Venture Studio'**
  String get pdVentureLabel;

  /// No description provided for @pdClosingFooter.
  ///
  /// In en, this message translates to:
  /// **'Portfolio Company — Confidential'**
  String get pdClosingFooter;

  /// No description provided for @pdSlideProblem.
  ///
  /// In en, this message translates to:
  /// **'The Problem'**
  String get pdSlideProblem;

  /// No description provided for @pdProblemTitle.
  ///
  /// In en, this message translates to:
  /// **'Industrial food has disconnected\npeople from the land.'**
  String get pdProblemTitle;

  /// No description provided for @pdProblemStat1Value.
  ///
  /// In en, this message translates to:
  /// **'73%'**
  String get pdProblemStat1Value;

  /// No description provided for @pdProblemStat1Label.
  ///
  /// In en, this message translates to:
  /// **'of consumers want to know where their food comes from'**
  String get pdProblemStat1Label;

  /// No description provided for @pdProblemStat2Value.
  ///
  /// In en, this message translates to:
  /// **'50K+'**
  String get pdProblemStat2Value;

  /// No description provided for @pdProblemStat2Label.
  ///
  /// In en, this message translates to:
  /// **'EU companies required to comply with CSRD by 2026'**
  String get pdProblemStat2Label;

  /// No description provided for @pdProblemStat3Value.
  ///
  /// In en, this message translates to:
  /// **'0'**
  String get pdProblemStat3Value;

  /// No description provided for @pdProblemStat3Label.
  ///
  /// In en, this message translates to:
  /// **'platforms connecting land adoption + corporate ESG'**
  String get pdProblemStat3Label;

  /// No description provided for @pdProblemPain1Title.
  ///
  /// In en, this message translates to:
  /// **'Consumer'**
  String get pdProblemPain1Title;

  /// No description provided for @pdProblemPain1Desc.
  ///
  /// In en, this message translates to:
  /// **'Wants authenticity, traceability and a connection to the land. No direct access to DOP producers.'**
  String get pdProblemPain1Desc;

  /// No description provided for @pdProblemPain2Title.
  ///
  /// In en, this message translates to:
  /// **'Companies'**
  String get pdProblemPain2Title;

  /// No description provided for @pdProblemPain2Desc.
  ///
  /// In en, this message translates to:
  /// **'Must produce real ESG data for CSRD. Current benefits don\'t generate measurable impact.'**
  String get pdProblemPain2Desc;

  /// No description provided for @pdProblemPain3Title.
  ///
  /// In en, this message translates to:
  /// **'DOP Farmers'**
  String get pdProblemPain3Title;

  /// No description provided for @pdProblemPain3Desc.
  ///
  /// In en, this message translates to:
  /// **'Margins compressed by retail. No direct channel to consumers. Dependent on intermediaries.'**
  String get pdProblemPain3Desc;

  /// No description provided for @pdSlideMarket.
  ///
  /// In en, this message translates to:
  /// **'Market Size'**
  String get pdSlideMarket;

  /// No description provided for @pdMarketTitle.
  ///
  /// In en, this message translates to:
  /// **'A massive market at the intersection\nof three mega-trends.'**
  String get pdMarketTitle;

  /// No description provided for @pdMarketTam.
  ///
  /// In en, this message translates to:
  /// **'TAM'**
  String get pdMarketTam;

  /// No description provided for @pdMarketTamValue.
  ///
  /// In en, this message translates to:
  /// **'€180B'**
  String get pdMarketTamValue;

  /// No description provided for @pdMarketTamDesc.
  ///
  /// In en, this message translates to:
  /// **'European DOP/IGP market + corporate welfare + ESG compliance'**
  String get pdMarketTamDesc;

  /// No description provided for @pdMarketSam.
  ///
  /// In en, this message translates to:
  /// **'SAM'**
  String get pdMarketSam;

  /// No description provided for @pdMarketSamValue.
  ///
  /// In en, this message translates to:
  /// **'€2.4B'**
  String get pdMarketSamValue;

  /// No description provided for @pdMarketSamDesc.
  ///
  /// In en, this message translates to:
  /// **'Digital land adoption + food-tech corporate welfare Italy'**
  String get pdMarketSamDesc;

  /// No description provided for @pdMarketSom.
  ///
  /// In en, this message translates to:
  /// **'SOM'**
  String get pdMarketSom;

  /// No description provided for @pdMarketSomValue.
  ///
  /// In en, this message translates to:
  /// **'€3.7M'**
  String get pdMarketSomValue;

  /// No description provided for @pdMarketSomDesc.
  ///
  /// In en, this message translates to:
  /// **'Target M18: 2,876 subs M12, ARR run-rate €3.74M at M18'**
  String get pdMarketSomDesc;

  /// No description provided for @pdMarketDrivers.
  ///
  /// In en, this message translates to:
  /// **'Growth drivers'**
  String get pdMarketDrivers;

  /// No description provided for @pdMarketDriver1.
  ///
  /// In en, this message translates to:
  /// **'EU CSRD Directive — mandatory ESG reporting for 50K+ companies'**
  String get pdMarketDriver1;

  /// No description provided for @pdMarketDriver2.
  ///
  /// In en, this message translates to:
  /// **'Food-tech boom — sector investments +340% in 5 years'**
  String get pdMarketDriver2;

  /// No description provided for @pdMarketDriver3.
  ///
  /// In en, this message translates to:
  /// **'DOP premium trend — consumers willing to pay +35% for certified quality'**
  String get pdMarketDriver3;

  /// No description provided for @pdSlideCompetition.
  ///
  /// In en, this message translates to:
  /// **'Competition'**
  String get pdSlideCompetition;

  /// No description provided for @pdCompetitionTitle.
  ///
  /// In en, this message translates to:
  /// **'No direct competitor.\nA unique positioning.'**
  String get pdCompetitionTitle;

  /// No description provided for @pdCompetitionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The only platform combining its unique value propositions with no direct competitor in the market.'**
  String get pdCompetitionSubtitle;

  /// No description provided for @pdCompUs.
  ///
  /// In en, this message translates to:
  /// **'Our Company'**
  String get pdCompUs;

  /// No description provided for @pdCompDimension.
  ///
  /// In en, this message translates to:
  /// **'Dimension'**
  String get pdCompDimension;

  /// No description provided for @pdCompAdozione.
  ///
  /// In en, this message translates to:
  /// **'DOP land adoption'**
  String get pdCompAdozione;

  /// No description provided for @pdCompConsegna.
  ///
  /// In en, this message translates to:
  /// **'Harvest home delivery'**
  String get pdCompConsegna;

  /// No description provided for @pdCompEsg.
  ///
  /// In en, this message translates to:
  /// **'Automatic ESG reporting'**
  String get pdCompEsg;

  /// No description provided for @pdCompB2bWelfare.
  ///
  /// In en, this message translates to:
  /// **'B2B corporate welfare'**
  String get pdCompB2bWelfare;

  /// No description provided for @pdCompQrAcquisition.
  ///
  /// In en, this message translates to:
  /// **'QR zero-CAC acquisition'**
  String get pdCompQrAcquisition;

  /// No description provided for @pdCompPlatformDeal.
  ///
  /// In en, this message translates to:
  /// **'Live deal platform'**
  String get pdCompPlatformDeal;

  /// No description provided for @pdCompOrtiUrbani.
  ///
  /// In en, this message translates to:
  /// **'Urban gardens / Box'**
  String get pdCompOrtiUrbani;

  /// No description provided for @pdCompAgritech.
  ///
  /// In en, this message translates to:
  /// **'AgriTech B2B'**
  String get pdCompAgritech;

  /// No description provided for @pdCompWelfare.
  ///
  /// In en, this message translates to:
  /// **'Traditional welfare'**
  String get pdCompWelfare;

  /// No description provided for @pdSlideAsk.
  ///
  /// In en, this message translates to:
  /// **'The Ask'**
  String get pdSlideAsk;

  /// No description provided for @pdAskTitle.
  ///
  /// In en, this message translates to:
  /// **'€300K+ Crowdfunding Pre-Seed\nto breakeven in 13 months.'**
  String get pdAskTitle;

  /// No description provided for @pdAskSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Equity crowdfunding on Mamacrowd. TopCo/OpCo structure. 30% IRPEF tax credit for investors.'**
  String get pdAskSubtitle;

  /// No description provided for @pdAskRaising.
  ///
  /// In en, this message translates to:
  /// **'Target raise'**
  String get pdAskRaising;

  /// No description provided for @pdAskRaisingValue.
  ///
  /// In en, this message translates to:
  /// **'€300K+'**
  String get pdAskRaisingValue;

  /// No description provided for @pdAskValuation.
  ///
  /// In en, this message translates to:
  /// **'Pre-money'**
  String get pdAskValuation;

  /// No description provided for @pdAskValuationValue.
  ///
  /// In en, this message translates to:
  /// **'€1.8M'**
  String get pdAskValuationValue;

  /// No description provided for @pdAskRunway.
  ///
  /// In en, this message translates to:
  /// **'Runway'**
  String get pdAskRunway;

  /// No description provided for @pdAskRunwayValue.
  ///
  /// In en, this message translates to:
  /// **'18 months'**
  String get pdAskRunwayValue;

  /// No description provided for @pdAskBreakeven.
  ///
  /// In en, this message translates to:
  /// **'Breakeven'**
  String get pdAskBreakeven;

  /// No description provided for @pdAskBreakevenValue.
  ///
  /// In en, this message translates to:
  /// **'M13'**
  String get pdAskBreakevenValue;

  /// No description provided for @pdAskUseTitle.
  ///
  /// In en, this message translates to:
  /// **'Use of funds'**
  String get pdAskUseTitle;

  /// No description provided for @pdAskUse1Label.
  ///
  /// In en, this message translates to:
  /// **'Product & Tech'**
  String get pdAskUse1Label;

  /// No description provided for @pdAskUse1Pct.
  ///
  /// In en, this message translates to:
  /// **'40%'**
  String get pdAskUse1Pct;

  /// No description provided for @pdAskUse1Desc.
  ///
  /// In en, this message translates to:
  /// **'2 developers + part-time CTO, native app, API integrations'**
  String get pdAskUse1Desc;

  /// No description provided for @pdAskUse2Label.
  ///
  /// In en, this message translates to:
  /// **'Sales & Marketing'**
  String get pdAskUse2Label;

  /// No description provided for @pdAskUse2Pct.
  ///
  /// In en, this message translates to:
  /// **'30%'**
  String get pdAskUse2Pct;

  /// No description provided for @pdAskUse2Desc.
  ///
  /// In en, this message translates to:
  /// **'1 sales rep, QR co-branding campaigns, content marketing'**
  String get pdAskUse2Desc;

  /// No description provided for @pdAskUse3Label.
  ///
  /// In en, this message translates to:
  /// **'Operations & Logistics'**
  String get pdAskUse3Label;

  /// No description provided for @pdAskUse3Pct.
  ///
  /// In en, this message translates to:
  /// **'20%'**
  String get pdAskUse3Pct;

  /// No description provided for @pdAskUse3Desc.
  ///
  /// In en, this message translates to:
  /// **'Logistics setup, packaging, cold chain, DOP suppliers'**
  String get pdAskUse3Desc;

  /// No description provided for @pdAskUse4Label.
  ///
  /// In en, this message translates to:
  /// **'Buffer & Legal'**
  String get pdAskUse4Label;

  /// No description provided for @pdAskUse4Pct.
  ///
  /// In en, this message translates to:
  /// **'10%'**
  String get pdAskUse4Pct;

  /// No description provided for @pdAskUse4Desc.
  ///
  /// In en, this message translates to:
  /// **'Incorporation, contracts, consulting, contingencies'**
  String get pdAskUse4Desc;

  /// No description provided for @pdSlideStructure.
  ///
  /// In en, this message translates to:
  /// **'Investment Structure'**
  String get pdSlideStructure;

  /// No description provided for @pdStructureTitle.
  ///
  /// In en, this message translates to:
  /// **'TopCo / OpCo structure.\nClear governance for investors.'**
  String get pdStructureTitle;

  /// No description provided for @pdStructureSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The fund manages fundraising, deal management and post-investment portfolio through a dedicated platform.'**
  String get pdStructureSubtitle;

  /// No description provided for @pdStructureTopco.
  ///
  /// In en, this message translates to:
  /// **'TopCo'**
  String get pdStructureTopco;

  /// No description provided for @pdStructureTopcoDesc.
  ///
  /// In en, this message translates to:
  /// **'Control vehicle\nFounder + Fund'**
  String get pdStructureTopcoDesc;

  /// No description provided for @pdStructureOpco.
  ///
  /// In en, this message translates to:
  /// **'OpCo'**
  String get pdStructureOpco;

  /// No description provided for @pdStructureOpcoDesc.
  ///
  /// In en, this message translates to:
  /// **'Operating company\nPlatform, contracts, revenue'**
  String get pdStructureOpcoDesc;

  /// No description provided for @pdStructureInvestors.
  ///
  /// In en, this message translates to:
  /// **'Crowdfunding Investors'**
  String get pdStructureInvestors;

  /// No description provided for @pdStructureInvestorsDesc.
  ///
  /// In en, this message translates to:
  /// **'Equity in OpCo via nominee\nClean cap table'**
  String get pdStructureInvestorsDesc;

  /// No description provided for @pdStructureMc.
  ///
  /// In en, this message translates to:
  /// **'Fund'**
  String get pdStructureMc;

  /// No description provided for @pdStructureMcRole.
  ///
  /// In en, this message translates to:
  /// **'Startup Studio & Incubator'**
  String get pdStructureMcRole;

  /// No description provided for @pdStructureMcDesc.
  ///
  /// In en, this message translates to:
  /// **'Fundraising management, deal management, participatory portfolio, continuous investor reporting'**
  String get pdStructureMcDesc;

  /// No description provided for @pdStructureFounder.
  ///
  /// In en, this message translates to:
  /// **'Founder'**
  String get pdStructureFounder;

  /// No description provided for @pdStructureFounderRole.
  ///
  /// In en, this message translates to:
  /// **'Vision & Execution'**
  String get pdStructureFounderRole;

  /// No description provided for @pdStructureFounderDesc.
  ///
  /// In en, this message translates to:
  /// **'Project creator, operational management of platform and commercial partnerships'**
  String get pdStructureFounderDesc;

  /// No description provided for @pdStructureDealMgmt.
  ///
  /// In en, this message translates to:
  /// **'Deal Management Platform'**
  String get pdStructureDealMgmt;

  /// No description provided for @pdStructureDealMgmtDesc.
  ///
  /// In en, this message translates to:
  /// **'Live portfolio management system available to investors'**
  String get pdStructureDealMgmtDesc;

  /// No description provided for @pdSlideReturns.
  ///
  /// In en, this message translates to:
  /// **'Investor Returns'**
  String get pdSlideReturns;

  /// No description provided for @pdReturnsTitle.
  ///
  /// In en, this message translates to:
  /// **'30% IRPEF tax credit.\nRealistic return multiples.'**
  String get pdReturnsTitle;

  /// No description provided for @pdReturnsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Investing in an innovative startup grants a 30% IRPEF tax credit. Effective cost of €1,000 invested is €700.'**
  String get pdReturnsSubtitle;

  /// No description provided for @pdReturnsTaxLabel.
  ///
  /// In en, this message translates to:
  /// **'IRPEF TAX CREDIT'**
  String get pdReturnsTaxLabel;

  /// No description provided for @pdReturnsTaxValue.
  ///
  /// In en, this message translates to:
  /// **'30%'**
  String get pdReturnsTaxValue;

  /// No description provided for @pdReturnsTaxDesc.
  ///
  /// In en, this message translates to:
  /// **'Immediate tax benefit for individuals — Italian innovative startup law'**
  String get pdReturnsTaxDesc;

  /// No description provided for @pdReturnsEffective.
  ///
  /// In en, this message translates to:
  /// **'Effective cost'**
  String get pdReturnsEffective;

  /// No description provided for @pdReturnsEffectiveDesc.
  ///
  /// In en, this message translates to:
  /// **'Invest €1,000, deduct €300, real cost €700'**
  String get pdReturnsEffectiveDesc;

  /// No description provided for @pdReturnsScenarioLabel.
  ///
  /// In en, this message translates to:
  /// **'EXIT SCENARIOS'**
  String get pdReturnsScenarioLabel;

  /// No description provided for @pdReturnsScenario1.
  ///
  /// In en, this message translates to:
  /// **'Conservative (3x ARR)'**
  String get pdReturnsScenario1;

  /// No description provided for @pdReturnsScenario1Exit.
  ///
  /// In en, this message translates to:
  /// **'€11.2M'**
  String get pdReturnsScenario1Exit;

  /// No description provided for @pdReturnsScenario1Multiple.
  ///
  /// In en, this message translates to:
  /// **'7.6x'**
  String get pdReturnsScenario1Multiple;

  /// No description provided for @pdReturnsScenario2.
  ///
  /// In en, this message translates to:
  /// **'Base (5x ARR)'**
  String get pdReturnsScenario2;

  /// No description provided for @pdReturnsScenario2Exit.
  ///
  /// In en, this message translates to:
  /// **'€18.7M'**
  String get pdReturnsScenario2Exit;

  /// No description provided for @pdReturnsScenario2Multiple.
  ///
  /// In en, this message translates to:
  /// **'12.7x'**
  String get pdReturnsScenario2Multiple;

  /// No description provided for @pdReturnsScenario3.
  ///
  /// In en, this message translates to:
  /// **'Optimistic (8x ARR)'**
  String get pdReturnsScenario3;

  /// No description provided for @pdReturnsScenario3Exit.
  ///
  /// In en, this message translates to:
  /// **'€29.9M'**
  String get pdReturnsScenario3Exit;

  /// No description provided for @pdReturnsScenario3Multiple.
  ///
  /// In en, this message translates to:
  /// **'20.3x'**
  String get pdReturnsScenario3Multiple;

  /// No description provided for @pdReturnsNote.
  ///
  /// In en, this message translates to:
  /// **'Multiples calculated on M18 ARR run-rate €3.74M. Return net of 30% IRPEF tax credit.'**
  String get pdReturnsNote;

  /// No description provided for @pdSlideRoadmap.
  ///
  /// In en, this message translates to:
  /// **'Roadmap'**
  String get pdSlideRoadmap;

  /// No description provided for @pdRoadmapTitle.
  ///
  /// In en, this message translates to:
  /// **'From launch to seed round\nin 18 months.'**
  String get pdRoadmapTitle;

  /// No description provided for @pdRoadmapPhase1.
  ///
  /// In en, this message translates to:
  /// **'Q2 2026'**
  String get pdRoadmapPhase1;

  /// No description provided for @pdRoadmapPhase1Title.
  ///
  /// In en, this message translates to:
  /// **'Launch'**
  String get pdRoadmapPhase1Title;

  /// No description provided for @pdRoadmapPhase1Desc.
  ///
  /// In en, this message translates to:
  /// **'Platform go-live, first D2C customers, 2 QR brand partners, onboarding 3 DOP farmers'**
  String get pdRoadmapPhase1Desc;

  /// No description provided for @pdRoadmapPhase2.
  ///
  /// In en, this message translates to:
  /// **'Q3 2026'**
  String get pdRoadmapPhase2;

  /// No description provided for @pdRoadmapPhase2Title.
  ///
  /// In en, this message translates to:
  /// **'Traction'**
  String get pdRoadmapPhase2Title;

  /// No description provided for @pdRoadmapPhase2Desc.
  ///
  /// In en, this message translates to:
  /// **'500+ subscribers, first B2B welfare contracts, live ESG dashboard, seed metrics'**
  String get pdRoadmapPhase2Desc;

  /// No description provided for @pdRoadmapPhase3.
  ///
  /// In en, this message translates to:
  /// **'Q4 2026'**
  String get pdRoadmapPhase3;

  /// No description provided for @pdRoadmapPhase3Title.
  ///
  /// In en, this message translates to:
  /// **'Scale'**
  String get pdRoadmapPhase3Title;

  /// No description provided for @pdRoadmapPhase3Desc.
  ///
  /// In en, this message translates to:
  /// **'Operational breakeven M11, 2,000+ subscribers, native app, expansion to 3 Italian regions'**
  String get pdRoadmapPhase3Desc;

  /// No description provided for @pdRoadmapPhase4.
  ///
  /// In en, this message translates to:
  /// **'Q1 2027'**
  String get pdRoadmapPhase4;

  /// No description provided for @pdRoadmapPhase4Title.
  ///
  /// In en, this message translates to:
  /// **'Seed Ready'**
  String get pdRoadmapPhase4Title;

  /// No description provided for @pdRoadmapPhase4Desc.
  ///
  /// In en, this message translates to:
  /// **'4,500+ subscribers, positive cash flow, seed-ready metrics, EU expansion pipeline'**
  String get pdRoadmapPhase4Desc;

  /// No description provided for @pdRoadmapMilestone1.
  ///
  /// In en, this message translates to:
  /// **'Breakeven M11'**
  String get pdRoadmapMilestone1;

  /// No description provided for @pdRoadmapMilestone2.
  ///
  /// In en, this message translates to:
  /// **'Seed round Q1 2027'**
  String get pdRoadmapMilestone2;

  /// No description provided for @bgVoce.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get bgVoce;

  /// No description provided for @bgBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get bgBudget;

  /// No description provided for @bgActual.
  ///
  /// In en, this message translates to:
  /// **'Actual'**
  String get bgActual;

  /// No description provided for @bgDeltaEur.
  ///
  /// In en, this message translates to:
  /// **'Δ €'**
  String get bgDeltaEur;

  /// No description provided for @bgDeltaPct.
  ///
  /// In en, this message translates to:
  /// **'Δ %'**
  String get bgDeltaPct;

  /// No description provided for @bgRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get bgRevenue;

  /// No description provided for @bgCogs.
  ///
  /// In en, this message translates to:
  /// **'COGS'**
  String get bgCogs;

  /// No description provided for @bgGrossProfit.
  ///
  /// In en, this message translates to:
  /// **'Gross Profit'**
  String get bgGrossProfit;

  /// No description provided for @bgOpex.
  ///
  /// In en, this message translates to:
  /// **'OpEx'**
  String get bgOpex;

  /// No description provided for @bgEbitda.
  ///
  /// In en, this message translates to:
  /// **'EBITDA'**
  String get bgEbitda;

  /// No description provided for @bgMargin.
  ///
  /// In en, this message translates to:
  /// **'Margin'**
  String get bgMargin;

  /// No description provided for @bgFase0Title.
  ///
  /// In en, this message translates to:
  /// **'Phase 0 — Founder Expenses'**
  String get bgFase0Title;

  /// No description provided for @bgFase0Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Costs already incurred by founders before the investment'**
  String get bgFase0Subtitle;

  /// No description provided for @bgFase0Total.
  ///
  /// In en, this message translates to:
  /// **'Total Phase 0'**
  String get bgFase0Total;

  /// No description provided for @bgFase0Empty.
  ///
  /// In en, this message translates to:
  /// **'No Phase 0 expenses recorded'**
  String get bgFase0Empty;

  /// No description provided for @bgCeTitle.
  ///
  /// In en, this message translates to:
  /// **'Income Statement (Projected)'**
  String get bgCeTitle;

  /// No description provided for @bgCeViewGestionale.
  ///
  /// In en, this message translates to:
  /// **'Management View — 8 macro items'**
  String get bgCeViewGestionale;

  /// No description provided for @bgCeViewCivilistica.
  ///
  /// In en, this message translates to:
  /// **'Statutory View — Art. 2425 C.C.'**
  String get bgCeViewCivilistica;

  /// No description provided for @bgCeNoData.
  ///
  /// In en, this message translates to:
  /// **'No budget data'**
  String get bgCeNoData;

  /// No description provided for @bgMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get bgMonthly;

  /// No description provided for @bgQuarterly.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get bgQuarterly;

  /// No description provided for @bgManagement.
  ///
  /// In en, this message translates to:
  /// **'Management'**
  String get bgManagement;

  /// No description provided for @bgStatutory.
  ///
  /// In en, this message translates to:
  /// **'Statutory'**
  String get bgStatutory;

  /// No description provided for @bgRevisionLabel.
  ///
  /// In en, this message translates to:
  /// **'Revision'**
  String get bgRevisionLabel;

  /// No description provided for @bgDraftToDiscuss.
  ///
  /// In en, this message translates to:
  /// **'Draft to discuss'**
  String get bgDraftToDiscuss;

  /// No description provided for @bgStressTitle.
  ///
  /// In en, this message translates to:
  /// **'Stress Test'**
  String get bgStressTitle;

  /// No description provided for @bgStressSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Resilience analysis — what happens if revenue drops?'**
  String get bgStressSubtitle;

  /// No description provided for @bgStressEmpty.
  ///
  /// In en, this message translates to:
  /// **'No stress test data'**
  String get bgStressEmpty;

  /// No description provided for @bgStressEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Configure the budget to activate scenarios.'**
  String get bgStressEmptyHint;

  /// No description provided for @bgStressComparison.
  ///
  /// In en, this message translates to:
  /// **'Scenario Comparison'**
  String get bgStressComparison;

  /// No description provided for @bgStressCashProjection.
  ///
  /// In en, this message translates to:
  /// **'Cash Projection by Scenario'**
  String get bgStressCashProjection;

  /// No description provided for @bgStatusSafe.
  ///
  /// In en, this message translates to:
  /// **'SAFE'**
  String get bgStatusSafe;

  /// No description provided for @bgStatusWarning.
  ///
  /// In en, this message translates to:
  /// **'WARNING'**
  String get bgStatusWarning;

  /// No description provided for @bgStatusCritical.
  ///
  /// In en, this message translates to:
  /// **'CRITICAL'**
  String get bgStatusCritical;

  /// No description provided for @bgBurnRate.
  ///
  /// In en, this message translates to:
  /// **'Burn Rate'**
  String get bgBurnRate;

  /// No description provided for @bgRunway.
  ///
  /// In en, this message translates to:
  /// **'Runway'**
  String get bgRunway;

  /// No description provided for @bgMonths.
  ///
  /// In en, this message translates to:
  /// **'months'**
  String get bgMonths;

  /// No description provided for @bgMoreThan24.
  ///
  /// In en, this message translates to:
  /// **'> 24 months'**
  String get bgMoreThan24;

  /// No description provided for @bgRevenueOfPlan.
  ///
  /// In en, this message translates to:
  /// **'Revenue: {pct}% of plan'**
  String bgRevenueOfPlan(String pct);

  /// No description provided for @bgMetric.
  ///
  /// In en, this message translates to:
  /// **'Metric'**
  String get bgMetric;

  /// No description provided for @bgRevenuePercent.
  ///
  /// In en, this message translates to:
  /// **'Revenue (% plan)'**
  String get bgRevenuePercent;

  /// No description provided for @bgMonthlyBurnRate.
  ///
  /// In en, this message translates to:
  /// **'Monthly Burn Rate'**
  String get bgMonthlyBurnRate;

  /// No description provided for @bgRunwayMonths.
  ///
  /// In en, this message translates to:
  /// **'Runway (months)'**
  String get bgRunwayMonths;

  /// No description provided for @bgFinalCash.
  ///
  /// In en, this message translates to:
  /// **'Final Cash'**
  String get bgFinalCash;

  /// No description provided for @bgStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get bgStatusLabel;

  /// No description provided for @bgSafe.
  ///
  /// In en, this message translates to:
  /// **'Safe'**
  String get bgSafe;

  /// No description provided for @bgWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get bgWarning;

  /// No description provided for @bgCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get bgCritical;

  /// No description provided for @bgMilestoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Milestone Tracker'**
  String get bgMilestoneTitle;

  /// No description provided for @bgMilestoneSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Phase objectives — monitor progress towards seed'**
  String get bgMilestoneSubtitle;

  /// No description provided for @bgMilestoneDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Real data will be visible after commercial launch. Plan targets are currently shown.'**
  String get bgMilestoneDisclaimer;

  /// No description provided for @bgMilestoneEmpty.
  ///
  /// In en, this message translates to:
  /// **'No milestones configured'**
  String get bgMilestoneEmpty;

  /// No description provided for @bgMilestoneEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Milestones will be created with the budget configuration.'**
  String get bgMilestoneEmptyHint;

  /// No description provided for @bgCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get bgCompleted;

  /// No description provided for @bgInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get bgInProgress;

  /// No description provided for @bgAtRisk.
  ///
  /// In en, this message translates to:
  /// **'At Risk'**
  String get bgAtRisk;

  /// No description provided for @bgPhase1.
  ///
  /// In en, this message translates to:
  /// **'Phase 1 — Pre-Round (Bootstrap)'**
  String get bgPhase1;

  /// No description provided for @bgPhase2.
  ///
  /// In en, this message translates to:
  /// **'Phase 2 — Post-Round (Scaling)'**
  String get bgPhase2;

  /// No description provided for @bgPhase3.
  ///
  /// In en, this message translates to:
  /// **'Phase 3 — Seed Readiness'**
  String get bgPhase3;

  /// No description provided for @bgPhaseN.
  ///
  /// In en, this message translates to:
  /// **'Phase {n}'**
  String bgPhaseN(int n);

  /// No description provided for @bgAchieved.
  ///
  /// In en, this message translates to:
  /// **'Achieved'**
  String get bgAchieved;

  /// No description provided for @bgNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not Started'**
  String get bgNotStarted;

  /// No description provided for @bgCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current: '**
  String get bgCurrent;

  /// No description provided for @bgMetricLabelColon.
  ///
  /// In en, this message translates to:
  /// **'Metric: '**
  String get bgMetricLabelColon;

  /// No description provided for @bgSpEmpty.
  ///
  /// In en, this message translates to:
  /// **'No balance sheet snapshot'**
  String get bgSpEmpty;

  /// No description provided for @bgSpEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Quarterly snapshots will be generated with the budget.'**
  String get bgSpEmptyHint;

  /// No description provided for @bgAssets.
  ///
  /// In en, this message translates to:
  /// **'ASSETS'**
  String get bgAssets;

  /// No description provided for @bgFixedAssets.
  ///
  /// In en, this message translates to:
  /// **'Fixed Assets'**
  String get bgFixedAssets;

  /// No description provided for @bgCapitalizedSoftware.
  ///
  /// In en, this message translates to:
  /// **'Capitalized software (net)'**
  String get bgCapitalizedSoftware;

  /// No description provided for @bgTangibleAssets.
  ///
  /// In en, this message translates to:
  /// **'Tangible fixed assets'**
  String get bgTangibleAssets;

  /// No description provided for @bgTotalFixedAssets.
  ///
  /// In en, this message translates to:
  /// **'Total Fixed Assets'**
  String get bgTotalFixedAssets;

  /// No description provided for @bgCurrentAssets.
  ///
  /// In en, this message translates to:
  /// **'Current Assets'**
  String get bgCurrentAssets;

  /// No description provided for @bgReceivablesD2C.
  ///
  /// In en, this message translates to:
  /// **'D2C receivables'**
  String get bgReceivablesD2C;

  /// No description provided for @bgReceivablesB2B.
  ///
  /// In en, this message translates to:
  /// **'B2B receivables'**
  String get bgReceivablesB2B;

  /// No description provided for @bgInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get bgInventory;

  /// No description provided for @bgVatReceivables.
  ///
  /// In en, this message translates to:
  /// **'VAT receivables'**
  String get bgVatReceivables;

  /// No description provided for @bgAccruedIncome.
  ///
  /// In en, this message translates to:
  /// **'Accrued income'**
  String get bgAccruedIncome;

  /// No description provided for @bgCashEquivalents.
  ///
  /// In en, this message translates to:
  /// **'Cash & equivalents'**
  String get bgCashEquivalents;

  /// No description provided for @bgTotalCurrentAssets.
  ///
  /// In en, this message translates to:
  /// **'Total Current Assets'**
  String get bgTotalCurrentAssets;

  /// No description provided for @bgTotalAssets.
  ///
  /// In en, this message translates to:
  /// **'TOTAL ASSETS'**
  String get bgTotalAssets;

  /// No description provided for @bgLiabilities.
  ///
  /// In en, this message translates to:
  /// **'LIABILITIES'**
  String get bgLiabilities;

  /// No description provided for @bgEquity.
  ///
  /// In en, this message translates to:
  /// **'Shareholders\' Equity'**
  String get bgEquity;

  /// No description provided for @bgShareCapital.
  ///
  /// In en, this message translates to:
  /// **'Share Capital'**
  String get bgShareCapital;

  /// No description provided for @bgSharePremium.
  ///
  /// In en, this message translates to:
  /// **'Share Premium Reserve'**
  String get bgSharePremium;

  /// No description provided for @bgRetainedEarnings.
  ///
  /// In en, this message translates to:
  /// **'Retained Earnings'**
  String get bgRetainedEarnings;

  /// No description provided for @bgPnlForYear.
  ///
  /// In en, this message translates to:
  /// **'P&L for the Year'**
  String get bgPnlForYear;

  /// No description provided for @bgTotalEquity.
  ///
  /// In en, this message translates to:
  /// **'Total Equity'**
  String get bgTotalEquity;

  /// No description provided for @bgProvisions.
  ///
  /// In en, this message translates to:
  /// **'Provisions'**
  String get bgProvisions;

  /// No description provided for @bgRiskProvision.
  ///
  /// In en, this message translates to:
  /// **'Risk Provision'**
  String get bgRiskProvision;

  /// No description provided for @bgEmployeeSeverance.
  ///
  /// In en, this message translates to:
  /// **'Employee Severance'**
  String get bgEmployeeSeverance;

  /// No description provided for @bgTotalProvisions.
  ///
  /// In en, this message translates to:
  /// **'Total Provisions'**
  String get bgTotalProvisions;

  /// No description provided for @bgDebts.
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get bgDebts;

  /// No description provided for @bgAccountsPayable.
  ///
  /// In en, this message translates to:
  /// **'Accounts Payable'**
  String get bgAccountsPayable;

  /// No description provided for @bgTaxLiabilities.
  ///
  /// In en, this message translates to:
  /// **'Tax Liabilities'**
  String get bgTaxLiabilities;

  /// No description provided for @bgConvertibleSafe.
  ///
  /// In en, this message translates to:
  /// **'Convertible/SAFE'**
  String get bgConvertibleSafe;

  /// No description provided for @bgOtherDebts.
  ///
  /// In en, this message translates to:
  /// **'Other Debts'**
  String get bgOtherDebts;

  /// No description provided for @bgTotalDebts.
  ///
  /// In en, this message translates to:
  /// **'Total Debts'**
  String get bgTotalDebts;

  /// No description provided for @bgDeferredIncome.
  ///
  /// In en, this message translates to:
  /// **'Deferred income'**
  String get bgDeferredIncome;

  /// No description provided for @bgTotalLiabilities.
  ///
  /// In en, this message translates to:
  /// **'TOTAL LIABILITIES'**
  String get bgTotalLiabilities;

  /// No description provided for @bgBalanceCheck.
  ///
  /// In en, this message translates to:
  /// **'Balance Check (A - L)'**
  String get bgBalanceCheck;

  /// No description provided for @bgOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get bgOk;

  /// No description provided for @bgFinancialIndicators.
  ///
  /// In en, this message translates to:
  /// **'Financial Indicators'**
  String get bgFinancialIndicators;

  /// No description provided for @bgEquityLabel.
  ///
  /// In en, this message translates to:
  /// **'Shareholders\' Equity'**
  String get bgEquityLabel;

  /// No description provided for @bgNFP.
  ///
  /// In en, this message translates to:
  /// **'NFP (Net Financial Position)'**
  String get bgNFP;

  /// No description provided for @bgWorkingCapitalKpi.
  ///
  /// In en, this message translates to:
  /// **'Working Capital'**
  String get bgWorkingCapitalKpi;

  /// No description provided for @bgCurrentRatioKpi.
  ///
  /// In en, this message translates to:
  /// **'Current Ratio'**
  String get bgCurrentRatioKpi;

  /// No description provided for @bgDebtEquityKpi.
  ///
  /// In en, this message translates to:
  /// **'Debt / Equity'**
  String get bgDebtEquityKpi;

  /// No description provided for @bgVsPrev.
  ///
  /// In en, this message translates to:
  /// **'vs prev.'**
  String get bgVsPrev;

  /// No description provided for @bgVsBudget.
  ///
  /// In en, this message translates to:
  /// **'vs budget'**
  String get bgVsBudget;

  /// No description provided for @bgPhasePreLaunch.
  ///
  /// In en, this message translates to:
  /// **'Pre-launch'**
  String get bgPhasePreLaunch;

  /// No description provided for @bgPhaseLaunch.
  ///
  /// In en, this message translates to:
  /// **'Launch'**
  String get bgPhaseLaunch;

  /// No description provided for @bgPhaseTraction.
  ///
  /// In en, this message translates to:
  /// **'Traction'**
  String get bgPhaseTraction;

  /// No description provided for @bgPhaseConsolidation.
  ///
  /// In en, this message translates to:
  /// **'Consolidation'**
  String get bgPhaseConsolidation;

  /// No description provided for @bgPhaseScaling.
  ///
  /// In en, this message translates to:
  /// **'Scaling'**
  String get bgPhaseScaling;

  /// No description provided for @bgPhaseGrowth.
  ///
  /// In en, this message translates to:
  /// **'Growth'**
  String get bgPhaseGrowth;

  /// No description provided for @bgTrendPL.
  ///
  /// In en, this message translates to:
  /// **'P&L Trend'**
  String get bgTrendPL;

  /// No description provided for @bgRevenueChart.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get bgRevenueChart;

  /// No description provided for @bgCostsChart.
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get bgCostsChart;

  /// No description provided for @bgEbitdaChart.
  ///
  /// In en, this message translates to:
  /// **'EBITDA'**
  String get bgEbitdaChart;

  /// No description provided for @bgCashPosition.
  ///
  /// In en, this message translates to:
  /// **'Cash Position'**
  String get bgCashPosition;

  /// No description provided for @bgPositive.
  ///
  /// In en, this message translates to:
  /// **'Positive'**
  String get bgPositive;

  /// No description provided for @bgNegative.
  ///
  /// In en, this message translates to:
  /// **'Negative'**
  String get bgNegative;

  /// No description provided for @bgHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get bgHealthy;

  /// No description provided for @bgInitialCash.
  ///
  /// In en, this message translates to:
  /// **'Initial Cash (M0)'**
  String get bgInitialCash;

  /// No description provided for @bgCashM18.
  ///
  /// In en, this message translates to:
  /// **'Cash at M18'**
  String get bgCashM18;

  /// No description provided for @bgRunwayLabel.
  ///
  /// In en, this message translates to:
  /// **'Runway'**
  String get bgRunwayLabel;

  /// No description provided for @bgBurnRateAvg.
  ///
  /// In en, this message translates to:
  /// **'Burn Rate (3m avg)'**
  String get bgBurnRateAvg;

  /// No description provided for @bgSubscribers.
  ///
  /// In en, this message translates to:
  /// **'SUBSCRIBERS'**
  String get bgSubscribers;

  /// No description provided for @bgB2bNew.
  ///
  /// In en, this message translates to:
  /// **'B2B New'**
  String get bgB2bNew;

  /// No description provided for @bgB2bChurn.
  ///
  /// In en, this message translates to:
  /// **'B2B Churn'**
  String get bgB2bChurn;

  /// No description provided for @bgB2bNet.
  ///
  /// In en, this message translates to:
  /// **'B2B Net'**
  String get bgB2bNet;

  /// No description provided for @bgB2cNew.
  ///
  /// In en, this message translates to:
  /// **'B2C New'**
  String get bgB2cNew;

  /// No description provided for @bgB2cChurn.
  ///
  /// In en, this message translates to:
  /// **'B2C Churn'**
  String get bgB2cChurn;

  /// No description provided for @bgB2cNet.
  ///
  /// In en, this message translates to:
  /// **'B2C Net'**
  String get bgB2cNet;

  /// No description provided for @bgTotalSubscribers.
  ///
  /// In en, this message translates to:
  /// **'Total Subscribers'**
  String get bgTotalSubscribers;

  /// No description provided for @bgSlotsHectares.
  ///
  /// In en, this message translates to:
  /// **'SLOTS & HECTARES'**
  String get bgSlotsHectares;

  /// No description provided for @bgSlotMultiplier.
  ///
  /// In en, this message translates to:
  /// **'Slot Multiplier'**
  String get bgSlotMultiplier;

  /// No description provided for @bgTotalSlots.
  ///
  /// In en, this message translates to:
  /// **'Total Slots'**
  String get bgTotalSlots;

  /// No description provided for @bgHectares.
  ///
  /// In en, this message translates to:
  /// **'Hectares'**
  String get bgHectares;

  /// No description provided for @bgProductionSection.
  ///
  /// In en, this message translates to:
  /// **'PRODUCTION'**
  String get bgProductionSection;

  /// No description provided for @bgMatureSlots.
  ///
  /// In en, this message translates to:
  /// **'Mature Slots'**
  String get bgMatureSlots;

  /// No description provided for @bgJarsPerSlot.
  ///
  /// In en, this message translates to:
  /// **'Jars/Slot'**
  String get bgJarsPerSlot;

  /// No description provided for @bgTotalJars.
  ///
  /// In en, this message translates to:
  /// **'Total Jars'**
  String get bgTotalJars;

  /// No description provided for @bgGrowthDrivers.
  ///
  /// In en, this message translates to:
  /// **'Growth Metrics — Operational Drivers'**
  String get bgGrowthDrivers;

  /// No description provided for @bgMetricHeader.
  ///
  /// In en, this message translates to:
  /// **'Metric'**
  String get bgMetricHeader;

  /// No description provided for @bgPhaseHeader.
  ///
  /// In en, this message translates to:
  /// **'Phase'**
  String get bgPhaseHeader;

  /// No description provided for @bgAssetsComposition.
  ///
  /// In en, this message translates to:
  /// **'Assets Composition'**
  String get bgAssetsComposition;

  /// No description provided for @bgLiabilitiesComposition.
  ///
  /// In en, this message translates to:
  /// **'Liabilities Composition'**
  String get bgLiabilitiesComposition;

  /// No description provided for @bgFixedAssetsChart.
  ///
  /// In en, this message translates to:
  /// **'Fixed Assets'**
  String get bgFixedAssetsChart;

  /// No description provided for @bgReceivables.
  ///
  /// In en, this message translates to:
  /// **'Receivables'**
  String get bgReceivables;

  /// No description provided for @bgInventoryChart.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get bgInventoryChart;

  /// No description provided for @bgLiquidity.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get bgLiquidity;

  /// No description provided for @bgOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get bgOther;

  /// No description provided for @bgEquityChart.
  ///
  /// In en, this message translates to:
  /// **'Equity'**
  String get bgEquityChart;

  /// No description provided for @bgProvisionsChart.
  ///
  /// In en, this message translates to:
  /// **'Provisions'**
  String get bgProvisionsChart;

  /// No description provided for @bgDebtsChart.
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get bgDebtsChart;

  /// No description provided for @bgAccruedDeferred.
  ///
  /// In en, this message translates to:
  /// **'Accruals/Deferrals'**
  String get bgAccruedDeferred;

  /// No description provided for @bgTrendEquityDebt.
  ///
  /// In en, this message translates to:
  /// **'Equity vs Debt Trend'**
  String get bgTrendEquityDebt;

  /// No description provided for @bgEquityShort.
  ///
  /// In en, this message translates to:
  /// **'Eq.'**
  String get bgEquityShort;

  /// No description provided for @bgDebtsShort.
  ///
  /// In en, this message translates to:
  /// **'Debts'**
  String get bgDebtsShort;

  /// No description provided for @bgAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get bgAll;

  /// No description provided for @bgPreRound.
  ///
  /// In en, this message translates to:
  /// **'Pre-Round'**
  String get bgPreRound;

  /// No description provided for @bgPostRound.
  ///
  /// In en, this message translates to:
  /// **'Post-Round'**
  String get bgPostRound;

  /// No description provided for @bgTotalRevenue.
  ///
  /// In en, this message translates to:
  /// **'Total Revenue'**
  String get bgTotalRevenue;

  /// No description provided for @bgGrossMarginPct.
  ///
  /// In en, this message translates to:
  /// **'Gross Margin %'**
  String get bgGrossMarginPct;

  /// No description provided for @bgTotalOpCosts.
  ///
  /// In en, this message translates to:
  /// **'Total Op. Costs'**
  String get bgTotalOpCosts;

  /// No description provided for @bgEbitdaMarginPct.
  ///
  /// In en, this message translates to:
  /// **'EBITDA Margin %'**
  String get bgEbitdaMarginPct;

  /// No description provided for @bgNetResult.
  ///
  /// In en, this message translates to:
  /// **'Net Result'**
  String get bgNetResult;

  /// No description provided for @bgNetMarginPct.
  ///
  /// In en, this message translates to:
  /// **'Net Margin %'**
  String get bgNetMarginPct;

  /// No description provided for @bgRevenueMonth.
  ///
  /// In en, this message translates to:
  /// **'Revenue (Month)'**
  String get bgRevenueMonth;

  /// No description provided for @bgGrossMarginLabel.
  ///
  /// In en, this message translates to:
  /// **'Gross Margin'**
  String get bgGrossMarginLabel;

  /// No description provided for @bgEbitdaMarginKpi.
  ///
  /// In en, this message translates to:
  /// **'EBITDA Margin'**
  String get bgEbitdaMarginKpi;

  /// No description provided for @bgCostsMonth.
  ///
  /// In en, this message translates to:
  /// **'Costs (Month)'**
  String get bgCostsMonth;

  /// No description provided for @bgCeSectionA.
  ///
  /// In en, this message translates to:
  /// **'A) Value of Production'**
  String get bgCeSectionA;

  /// No description provided for @bgCeSectionB.
  ///
  /// In en, this message translates to:
  /// **'B) Production Costs'**
  String get bgCeSectionB;

  /// No description provided for @bgCeTotalA.
  ///
  /// In en, this message translates to:
  /// **'Total A)'**
  String get bgCeTotalA;

  /// No description provided for @bgCeTotalB.
  ///
  /// In en, this message translates to:
  /// **'Total B)'**
  String get bgCeTotalB;

  /// No description provided for @bgCeDiffAB.
  ///
  /// In en, this message translates to:
  /// **'Difference A - B'**
  String get bgCeDiffAB;

  /// No description provided for @bgCeSectionC.
  ///
  /// In en, this message translates to:
  /// **'C) Financial Income & Charges'**
  String get bgCeSectionC;

  /// No description provided for @bgCePreTax.
  ///
  /// In en, this message translates to:
  /// **'Result Before Tax'**
  String get bgCePreTax;

  /// No description provided for @bgCeNetResult.
  ///
  /// In en, this message translates to:
  /// **'23) Net Result'**
  String get bgCeNetResult;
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

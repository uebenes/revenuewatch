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
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_zh.dart';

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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('de'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('pt', 'BR'),
    Locale('tr'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'RevenueWatch'**
  String get appTitle;

  /// No description provided for @tabRevenueCat.
  ///
  /// In en, this message translates to:
  /// **'RevenueCat'**
  String get tabRevenueCat;

  /// No description provided for @tabAdMob.
  ///
  /// In en, this message translates to:
  /// **'AdMob'**
  String get tabAdMob;

  /// No description provided for @tabTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get tabTransactions;

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// No description provided for @demoBadge.
  ///
  /// In en, this message translates to:
  /// **'DEMO'**
  String get demoBadge;

  /// No description provided for @demoBanner.
  ///
  /// In en, this message translates to:
  /// **'Demo mode – synthetic data'**
  String get demoBanner;

  /// No description provided for @notConnectedTitle.
  ///
  /// In en, this message translates to:
  /// **'{source} not connected'**
  String notConnectedTitle(Object source);

  /// No description provided for @notConnectedBody.
  ///
  /// In en, this message translates to:
  /// **'Connect {source} to see your figures here.'**
  String notConnectedBody(Object source);

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @asOf.
  ///
  /// In en, this message translates to:
  /// **'As of {time}'**
  String asOf(Object time);

  /// No description provided for @staleHint.
  ///
  /// In en, this message translates to:
  /// **'Update failed – showing last saved data'**
  String get staleHint;

  /// No description provided for @never.
  ///
  /// In en, this message translates to:
  /// **'never'**
  String get never;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading …'**
  String get loading;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'not available'**
  String get notAvailable;

  /// No description provided for @unknownValue.
  ///
  /// In en, this message translates to:
  /// **'unknown'**
  String get unknownValue;

  /// No description provided for @provisional.
  ///
  /// In en, this message translates to:
  /// **'provisional'**
  String get provisional;

  /// No description provided for @incomplete.
  ///
  /// In en, this message translates to:
  /// **'incomplete'**
  String get incomplete;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data for this period'**
  String get noData;

  /// No description provided for @periodLabel.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get periodLabel;

  /// No description provided for @resolutionLabel.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get resolutionLabel;

  /// No description provided for @periodCurrentMonth.
  ///
  /// In en, this message translates to:
  /// **'This month to yesterday'**
  String get periodCurrentMonth;

  /// No description provided for @periodLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get periodLastMonth;

  /// No description provided for @periodDays30.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get periodDays30;

  /// No description provided for @periodDays90.
  ///
  /// In en, this message translates to:
  /// **'Last 90 days'**
  String get periodDays90;

  /// No description provided for @periodMonths.
  ///
  /// In en, this message translates to:
  /// **'Last {count} months'**
  String periodMonths(int count);

  /// No description provided for @resolutionDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get resolutionDay;

  /// No description provided for @resolutionWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get resolutionWeek;

  /// No description provided for @resolutionMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get resolutionMonth;

  /// No description provided for @dateRange.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String dateRange(Object end, Object start);

  /// No description provided for @metricGross.
  ///
  /// In en, this message translates to:
  /// **'Gross revenue'**
  String get metricGross;

  /// No description provided for @metricNet.
  ///
  /// In en, this message translates to:
  /// **'Net (model)'**
  String get metricNet;

  /// No description provided for @metricNewCustomers.
  ///
  /// In en, this message translates to:
  /// **'New customers'**
  String get metricNewCustomers;

  /// No description provided for @metricActiveCustomers.
  ///
  /// In en, this message translates to:
  /// **'Active customers'**
  String get metricActiveCustomers;

  /// No description provided for @metricMrr.
  ///
  /// In en, this message translates to:
  /// **'Monthly recurring revenue (MRR)'**
  String get metricMrr;

  /// No description provided for @metricArr.
  ///
  /// In en, this message translates to:
  /// **'Annual recurring revenue (ARR)'**
  String get metricArr;

  /// No description provided for @metricSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Active paid subscriptions'**
  String get metricSubscriptions;

  /// No description provided for @metricChurn.
  ///
  /// In en, this message translates to:
  /// **'Churn rate'**
  String get metricChurn;

  /// No description provided for @metricArpu.
  ///
  /// In en, this message translates to:
  /// **'Revenue per user'**
  String get metricArpu;

  /// No description provided for @descGross.
  ///
  /// In en, this message translates to:
  /// **'Subscription and purchase revenue after refunds in the report currency, as reported by RevenueCat.'**
  String get descGross;

  /// No description provided for @descNet.
  ///
  /// In en, this message translates to:
  /// **'Estimate: gross ÷ (1 + VAT) × (1 − store fee) with your saved percentages. Not a payout and not tax advice.'**
  String get descNet;

  /// No description provided for @descNewCustomers.
  ///
  /// In en, this message translates to:
  /// **'Newly recorded RevenueCat customers by cohort date. Not installs and not only paying users.'**
  String get descNewCustomers;

  /// No description provided for @descActiveCustomers.
  ///
  /// In en, this message translates to:
  /// **'Unique customers with RevenueCat SDK activity per day, regardless of purchases. Only the last 28 completed days are reliably available.'**
  String get descActiveCustomers;

  /// No description provided for @descMrr.
  ///
  /// In en, this message translates to:
  /// **'Recurring subscription revenue at the end of each period, normalized to one month: an annual subscription counts as one twelfth. One-time purchases are not included. Gross, before VAT and store fee are deducted. A stock value – never summed over periods.'**
  String get descMrr;

  /// No description provided for @descArr.
  ///
  /// In en, this message translates to:
  /// **'MRR × 12: extrapolates the current monthly recurring revenue to one year. A projection of the current state, not a forecast. Gross, before VAT and store fee are deducted. A stock value – never summed over periods.'**
  String get descArr;

  /// No description provided for @descSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Active paid subscriptions at the end of each period. A stock value; cancelled subscriptions stay active until access ends.'**
  String get descSubscriptions;

  /// No description provided for @descChurn.
  ///
  /// In en, this message translates to:
  /// **'Net loss of paid subscriptions ÷ active subscriptions at period start × 100. RevenueCat\'s native rate per day, week or month – never an average of daily rates.'**
  String get descChurn;

  /// No description provided for @descArpu.
  ///
  /// In en, this message translates to:
  /// **'30-day ARPU by new-customer cohort: revenue on days 0–30 per new customer. Immature cohorts are excluded.'**
  String get descArpu;

  /// No description provided for @metricAdRevenue.
  ///
  /// In en, this message translates to:
  /// **'Ad revenue'**
  String get metricAdRevenue;

  /// No description provided for @metricEcpm.
  ///
  /// In en, this message translates to:
  /// **'eCPM'**
  String get metricEcpm;

  /// No description provided for @metricImpressions.
  ///
  /// In en, this message translates to:
  /// **'Impressions'**
  String get metricImpressions;

  /// No description provided for @metricRequests.
  ///
  /// In en, this message translates to:
  /// **'Ad requests'**
  String get metricRequests;

  /// No description provided for @metricMatchRate.
  ///
  /// In en, this message translates to:
  /// **'Match rate'**
  String get metricMatchRate;

  /// No description provided for @metricShowRate.
  ///
  /// In en, this message translates to:
  /// **'Show rate'**
  String get metricShowRate;

  /// No description provided for @metricCtr.
  ///
  /// In en, this message translates to:
  /// **'CTR'**
  String get metricCtr;

  /// No description provided for @metricAndroidRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue Android'**
  String get metricAndroidRevenue;

  /// No description provided for @metricIosRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue iOS'**
  String get metricIosRevenue;

  /// No description provided for @descAdRevenue.
  ///
  /// In en, this message translates to:
  /// **'Estimated AdMob earnings of the selected apps. No store fees or VAT deductions.'**
  String get descAdRevenue;

  /// No description provided for @descEcpm.
  ///
  /// In en, this message translates to:
  /// **'Earnings per 1,000 impressions, calculated from the totals of the period (weighted by impressions).'**
  String get descEcpm;

  /// No description provided for @descImpressions.
  ///
  /// In en, this message translates to:
  /// **'Ad impressions actually served.'**
  String get descImpressions;

  /// No description provided for @descRequests.
  ///
  /// In en, this message translates to:
  /// **'Number of ad requests.'**
  String get descRequests;

  /// No description provided for @descMatchRate.
  ///
  /// In en, this message translates to:
  /// **'Matched requests ÷ ad requests × 100, calculated from totals – never an average of rates.'**
  String get descMatchRate;

  /// No description provided for @descShowRate.
  ///
  /// In en, this message translates to:
  /// **'Impressions ÷ matched requests × 100.'**
  String get descShowRate;

  /// No description provided for @descCtr.
  ///
  /// In en, this message translates to:
  /// **'Clicks ÷ impressions × 100.'**
  String get descCtr;

  /// No description provided for @descAndroidRevenue.
  ///
  /// In en, this message translates to:
  /// **'Estimated AdMob earnings of the selected Android apps.'**
  String get descAndroidRevenue;

  /// No description provided for @descIosRevenue.
  ///
  /// In en, this message translates to:
  /// **'Estimated AdMob earnings of the selected iOS apps.'**
  String get descIosRevenue;

  /// No description provided for @metricInfo.
  ///
  /// In en, this message translates to:
  /// **'About this metric'**
  String get metricInfo;

  /// No description provided for @window28.
  ///
  /// In en, this message translates to:
  /// **'28-day window'**
  String get window28;

  /// No description provided for @excludedPoints.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 incomplete period excluded} other{{count} incomplete periods excluded}}'**
  String excludedPoints(int count);

  /// No description provided for @chartError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the chart.'**
  String get chartError;

  /// No description provided for @chartSemantics.
  ///
  /// In en, this message translates to:
  /// **'{metric}, {start} to {end}. Minimum {min}, maximum {max}, latest {last}.'**
  String chartSemantics(Object end, Object last, Object max, Object metric, Object min, Object start);

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsv;

  /// No description provided for @netModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Model · VAT {vat} % · store fee {fee} %'**
  String netModelLabel(Object fee, Object vat);

  /// No description provided for @netModelDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Estimate – not a payout and not tax advice.'**
  String get netModelDisclaimer;

  /// No description provided for @appsIncluded.
  ///
  /// In en, this message translates to:
  /// **'{selected} of {total} apps'**
  String appsIncluded(Object selected, Object total);

  /// No description provided for @admobDelay.
  ///
  /// In en, this message translates to:
  /// **'AdMob data arrives with a delay of a few hours; recent days are provisional.'**
  String get admobDelay;

  /// No description provided for @admobTimezone.
  ///
  /// In en, this message translates to:
  /// **'Report days in {tz}'**
  String admobTimezone(Object tz);

  /// No description provided for @backfillProgress.
  ///
  /// In en, this message translates to:
  /// **'Loading history … {percent} %'**
  String backfillProgress(Object percent);

  /// No description provided for @lastCompleteDay.
  ///
  /// In en, this message translates to:
  /// **'Last complete day: {date}'**
  String lastCompleteDay(Object date);

  /// No description provided for @currencyMismatch.
  ///
  /// In en, this message translates to:
  /// **'AdMob delivered amounts in {currency} instead of the report currency.'**
  String currencyMismatch(Object currency);

  /// No description provided for @newAppsHint.
  ///
  /// In en, this message translates to:
  /// **'New apps in your AdMob account are not included yet.'**
  String get newAppsHint;

  /// No description provided for @historyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No data available before {date}'**
  String historyUnavailable(Object date);

  /// No description provided for @mixedBasisHint.
  ///
  /// In en, this message translates to:
  /// **'Total = booked subscription revenue + estimated ad revenue. Mixed basis, not a payout.'**
  String get mixedBasisHint;

  /// No description provided for @tzHint.
  ///
  /// In en, this message translates to:
  /// **'AdMob days in {tz}, RevenueCat days in UTC'**
  String tzHint(Object tz);

  /// No description provided for @currencyDiffers.
  ///
  /// In en, this message translates to:
  /// **'AdMob amounts are in {adCurrency}, subscriptions in {rcCurrency} – no total is formed.'**
  String currencyDiffers(Object adCurrency, Object rcCurrency);

  /// No description provided for @basisGross.
  ///
  /// In en, this message translates to:
  /// **'Gross'**
  String get basisGross;

  /// No description provided for @basisNet.
  ///
  /// In en, this message translates to:
  /// **'Net model'**
  String get basisNet;

  /// No description provided for @firstLoad.
  ///
  /// In en, this message translates to:
  /// **'Loading your data for the first time …'**
  String get firstLoad;

  /// No description provided for @txCoverageComplete.
  ///
  /// In en, this message translates to:
  /// **'Fully checked · {time}'**
  String txCoverageComplete(Object time);

  /// No description provided for @txCoveragePartial.
  ///
  /// In en, this message translates to:
  /// **'History not fully checked yet – completing in the background'**
  String get txCoveragePartial;

  /// No description provided for @txScanProgress.
  ///
  /// In en, this message translates to:
  /// **'Completing history in the background · {count} customers checked'**
  String txScanProgress(Object count);

  /// No description provided for @txScanProgressPayers.
  ///
  /// In en, this message translates to:
  /// **'Completing history in the background · {count} paying customers checked'**
  String txScanProgressPayers(Object count);

  /// No description provided for @txPayersProgress.
  ///
  /// In en, this message translates to:
  /// **'Updating paying customers · {done} of {total}'**
  String txPayersProgress(Object done, Object total);

  /// No description provided for @txTodayProgress.
  ///
  /// In en, this message translates to:
  /// **'Loading today\'s purchases'**
  String get txTodayProgress;

  /// No description provided for @syncRunning.
  ///
  /// In en, this message translates to:
  /// **'Syncing …'**
  String get syncRunning;

  /// No description provided for @filterToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get filterToday;

  /// No description provided for @filter7.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get filter7;

  /// No description provided for @filter30.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get filter30;

  /// No description provided for @filterAllStores.
  ///
  /// In en, this message translates to:
  /// **'All stores'**
  String get filterAllStores;

  /// No description provided for @filterAllTypes.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get filterAllTypes;

  /// No description provided for @filterAllCountries.
  ///
  /// In en, this message translates to:
  /// **'All countries'**
  String get filterAllCountries;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Product, customer or transaction ID'**
  String get searchHint;

  /// No description provided for @dayHeader.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 payment} other{{count} payments}} · {sum}'**
  String dayHeader(int count, String sum);

  /// No description provided for @totalHeader.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 payment} other{{count} payments}} in total · {sum}'**
  String totalHeader(int count, String sum);

  /// No description provided for @otherCurrencyPlus.
  ///
  /// In en, this message translates to:
  /// **'+ {amount}'**
  String otherCurrencyPlus(Object amount);

  /// No description provided for @noTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions for this filter'**
  String get noTransactions;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @eventRenewal.
  ///
  /// In en, this message translates to:
  /// **'Renewal'**
  String get eventRenewal;

  /// No description provided for @eventInitial.
  ///
  /// In en, this message translates to:
  /// **'First purchase'**
  String get eventInitial;

  /// No description provided for @eventOneTime.
  ///
  /// In en, this message translates to:
  /// **'One-time purchase'**
  String get eventOneTime;

  /// No description provided for @eventChange.
  ///
  /// In en, this message translates to:
  /// **'Product change'**
  String get eventChange;

  /// No description provided for @eventRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get eventRefund;

  /// No description provided for @eventUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get eventUnknown;

  /// No description provided for @statusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get statusPaid;

  /// No description provided for @statusRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get statusRefunded;

  /// No description provided for @statusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Status unknown'**
  String get statusUnknown;

  /// No description provided for @storeApple.
  ///
  /// In en, this message translates to:
  /// **'App Store'**
  String get storeApple;

  /// No description provided for @storeGoogle.
  ///
  /// In en, this message translates to:
  /// **'Google Play'**
  String get storeGoogle;

  /// No description provided for @storeOther.
  ///
  /// In en, this message translates to:
  /// **'Other store'**
  String get storeOther;

  /// No description provided for @txDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get txDetailTitle;

  /// No description provided for @txIdentifiers.
  ///
  /// In en, this message translates to:
  /// **'Identifiers'**
  String get txIdentifiers;

  /// No description provided for @txId.
  ///
  /// In en, this message translates to:
  /// **'Transaction ID'**
  String get txId;

  /// No description provided for @txCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer (pseudonymised)'**
  String get txCustomer;

  /// No description provided for @txProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get txProduct;

  /// No description provided for @txSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription ID'**
  String get txSubscription;

  /// No description provided for @txPurchasedAt.
  ///
  /// In en, this message translates to:
  /// **'Purchased'**
  String get txPurchasedAt;

  /// No description provided for @txExpiresAt.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get txExpiresAt;

  /// No description provided for @txCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get txCountry;

  /// No description provided for @txComponents.
  ///
  /// In en, this message translates to:
  /// **'Provider amounts (original currency)'**
  String get txComponents;

  /// No description provided for @txGross.
  ///
  /// In en, this message translates to:
  /// **'Gross'**
  String get txGross;

  /// No description provided for @txTax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get txTax;

  /// No description provided for @txCommission.
  ///
  /// In en, this message translates to:
  /// **'Commission'**
  String get txCommission;

  /// No description provided for @txProceeds.
  ///
  /// In en, this message translates to:
  /// **'Proceeds'**
  String get txProceeds;

  /// No description provided for @txNetModel.
  ///
  /// In en, this message translates to:
  /// **'Net model'**
  String get txNetModel;

  /// No description provided for @txNetModelUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Only for amounts in the report currency'**
  String get txNetModelUnavailable;

  /// No description provided for @txSubscriptionState.
  ///
  /// In en, this message translates to:
  /// **'Subscription (current snapshot)'**
  String get txSubscriptionState;

  /// No description provided for @txSubStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get txSubStatus;

  /// No description provided for @txAutoRenew.
  ///
  /// In en, this message translates to:
  /// **'Auto-renewal'**
  String get txAutoRenew;

  /// No description provided for @txAccess.
  ///
  /// In en, this message translates to:
  /// **'Grants access'**
  String get txAccess;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @txIndexAsOf.
  ///
  /// In en, this message translates to:
  /// **'Index as of {time}'**
  String txIndexAsOf(Object time);

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @rcConnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect RevenueCat'**
  String get rcConnectTitle;

  /// No description provided for @rcKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Secret API key (v2)'**
  String get rcKeyLabel;

  /// No description provided for @rcGuide.
  ///
  /// In en, this message translates to:
  /// **'In RevenueCat open Project settings → API keys and create a new secret key (API v2) with read-only access to Charts & metrics, Customer information, Audiences and Project configuration. The key is stored only in your device\'s secure storage and is sent only to api.revenuecat.com. A key belongs to exactly one project: create a separate key for each additional project.'**
  String get rcGuide;

  /// No description provided for @rcKeyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter a key.'**
  String get rcKeyEmpty;

  /// No description provided for @rcKeyPublic.
  ///
  /// In en, this message translates to:
  /// **'This is a public SDK key. RevenueWatch needs a secret API key (v2).'**
  String get rcKeyPublic;

  /// No description provided for @rcKeyFormat.
  ///
  /// In en, this message translates to:
  /// **'This does not look like a secret API key (v2).'**
  String get rcKeyFormat;

  /// No description provided for @rcKeyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Key invalid or without permission'**
  String get rcKeyInvalid;

  /// No description provided for @rcNoProjects.
  ///
  /// In en, this message translates to:
  /// **'This key cannot access any project.'**
  String get rcNoProjects;

  /// No description provided for @rcChooseProject.
  ///
  /// In en, this message translates to:
  /// **'Choose project'**
  String get rcChooseProject;

  /// No description provided for @rcAudienceHint.
  ///
  /// In en, this message translates to:
  /// **'This key lacks read access to Audiences. Transactions are still completed, but much faster with Audiences read access.'**
  String get rcAudienceHint;

  /// No description provided for @txAudienceHint.
  ///
  /// In en, this message translates to:
  /// **'With Audiences read access for the RevenueCat key, completing the history would be much faster.'**
  String get txAudienceHint;

  /// No description provided for @rcCheck.
  ///
  /// In en, this message translates to:
  /// **'Check key'**
  String get rcCheck;

  /// No description provided for @rcDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect RevenueCat'**
  String get rcDisconnect;

  /// No description provided for @rcDisconnectBody.
  ///
  /// In en, this message translates to:
  /// **'The keys of all projects will be removed. Keep the cached RevenueCat data and transaction index of all projects as historical data?'**
  String get rcDisconnectBody;

  /// No description provided for @disconnectKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep data'**
  String get disconnectKeep;

  /// No description provided for @disconnectDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete data'**
  String get disconnectDelete;

  /// No description provided for @historicalBadge.
  ///
  /// In en, this message translates to:
  /// **'Disconnected – historical data'**
  String get historicalBadge;

  /// No description provided for @rcReauth.
  ///
  /// In en, this message translates to:
  /// **'Key invalid – reconnect'**
  String get rcReauth;

  /// No description provided for @reconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get reconnect;

  /// No description provided for @project.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get project;

  /// No description provided for @apiKey.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get apiKey;

  /// No description provided for @reportCurrency.
  ///
  /// In en, this message translates to:
  /// **'Report currency'**
  String get reportCurrency;

  /// No description provided for @admobConnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect AdMob'**
  String get admobConnectTitle;

  /// No description provided for @admobConnectBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google and allow read-only access to AdMob reports. No password is entered in RevenueWatch.'**
  String get admobConnectBody;

  /// No description provided for @admobScopeDenied.
  ///
  /// In en, this message translates to:
  /// **'Access to AdMob reports is required to show your ad revenue.'**
  String get admobScopeDenied;

  /// No description provided for @admobNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No AdMob account found for this Google account'**
  String get admobNoAccount;

  /// No description provided for @admobConfirm.
  ///
  /// In en, this message translates to:
  /// **'Publisher {id} · {currency} · {tz}'**
  String admobConfirm(Object currency, Object id, Object tz);

  /// No description provided for @admobChooseApps.
  ///
  /// In en, this message translates to:
  /// **'Apps to include'**
  String get admobChooseApps;

  /// No description provided for @admobMinOneApp.
  ///
  /// In en, this message translates to:
  /// **'Select at least one app'**
  String get admobMinOneApp;

  /// No description provided for @admobPermissionMissing.
  ///
  /// In en, this message translates to:
  /// **'Permission missing'**
  String get admobPermissionMissing;

  /// No description provided for @admobReauth.
  ///
  /// In en, this message translates to:
  /// **'AdMob access expired – reconnect'**
  String get admobReauth;

  /// No description provided for @admobAccountSwitch.
  ///
  /// In en, this message translates to:
  /// **'This Google account belongs to another AdMob account ({id}). Replace the existing AdMob data?'**
  String admobAccountSwitch(Object id);

  /// No description provided for @admobReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace data'**
  String get admobReplace;

  /// No description provided for @admobLocalDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnected locally – revocation at Google not confirmed'**
  String get admobLocalDisconnect;

  /// No description provided for @googlePermissions.
  ///
  /// In en, this message translates to:
  /// **'Open Google account permissions'**
  String get googlePermissions;

  /// No description provided for @admobDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect AdMob'**
  String get admobDisconnect;

  /// No description provided for @admobDisconnectBody.
  ///
  /// In en, this message translates to:
  /// **'Access will be revoked at Google. Keep the cached AdMob data as historical data?'**
  String get admobDisconnectBody;

  /// No description provided for @publisherId.
  ///
  /// In en, this message translates to:
  /// **'Publisher ID'**
  String get publisherId;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @timezone.
  ///
  /// In en, this message translates to:
  /// **'Time zone'**
  String get timezone;

  /// No description provided for @lastFetch.
  ///
  /// In en, this message translates to:
  /// **'Last fetch'**
  String get lastFetch;

  /// No description provided for @lastError.
  ///
  /// In en, this message translates to:
  /// **'Last error: {kind}, {time}'**
  String lastError(Object kind, Object time);

  /// No description provided for @statusConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get statusConnected;

  /// No description provided for @statusNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get statusNotConnected;

  /// No description provided for @errAuth.
  ///
  /// In en, this message translates to:
  /// **'Authorization'**
  String get errAuth;

  /// No description provided for @errForbidden.
  ///
  /// In en, this message translates to:
  /// **'Permission'**
  String get errForbidden;

  /// No description provided for @errRateLimit.
  ///
  /// In en, this message translates to:
  /// **'Temporarily too many requests'**
  String get errRateLimit;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get errNetwork;

  /// No description provided for @errServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get errServer;

  /// No description provided for @errInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid response'**
  String get errInvalid;

  /// No description provided for @errUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get errUnknown;

  /// No description provided for @netModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Net model'**
  String get netModelTitle;

  /// No description provided for @vatLabel.
  ///
  /// In en, this message translates to:
  /// **'VAT (%)'**
  String get vatLabel;

  /// No description provided for @feeLabel.
  ///
  /// In en, this message translates to:
  /// **'Store fee (%)'**
  String get feeLabel;

  /// No description provided for @invalidPercent.
  ///
  /// In en, this message translates to:
  /// **'Enter a value between 0 and 100'**
  String get invalidPercent;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @systemLanguage.
  ///
  /// In en, this message translates to:
  /// **'System language'**
  String get systemLanguage;

  /// No description provided for @backgroundRefresh.
  ///
  /// In en, this message translates to:
  /// **'Background refresh'**
  String get backgroundRefresh;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get terms;

  /// No description provided for @deleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete all local data'**
  String get deleteAll;

  /// No description provided for @deleteAllBody.
  ///
  /// In en, this message translates to:
  /// **'Removes cached data, the transaction index, sync states and all access keys. Premium stays active.'**
  String get deleteAllBody;

  /// No description provided for @demoStart.
  ///
  /// In en, this message translates to:
  /// **'View demo'**
  String get demoStart;

  /// No description provided for @demoEnd.
  ///
  /// In en, this message translates to:
  /// **'Connect real data'**
  String get demoEnd;

  /// No description provided for @demoActive.
  ///
  /// In en, this message translates to:
  /// **'Demo mode is active'**
  String get demoActive;

  /// No description provided for @premium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premium;

  /// No description provided for @removeAds.
  ///
  /// In en, this message translates to:
  /// **'Remove ads'**
  String get removeAds;

  /// No description provided for @rateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate app'**
  String get rateApp;

  /// No description provided for @sendFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get sendFeedback;

  /// No description provided for @adPrivacyOptions.
  ///
  /// In en, this message translates to:
  /// **'Ad privacy options'**
  String get adPrivacyOptions;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'All your app revenue at a glance'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions from RevenueCat and ad revenue from AdMob – combined, read-only and offline-capable.'**
  String get welcomeBody;

  /// No description provided for @noBackend.
  ///
  /// In en, this message translates to:
  /// **'No backend of our own – your data stays on your device.'**
  String get noBackend;

  /// No description provided for @onboardingRcBody.
  ///
  /// In en, this message translates to:
  /// **'Connect your RevenueCat project with a read-only secret key.'**
  String get onboardingRcBody;

  /// No description provided for @onboardingAdBody.
  ///
  /// In en, this message translates to:
  /// **'Connect your AdMob account via Google sign-in.'**
  String get onboardingAdBody;

  /// No description provided for @onboardingNeedOne.
  ///
  /// In en, this message translates to:
  /// **'Connect at least one source or view the demo.'**
  String get onboardingNeedOne;

  /// No description provided for @premiumTitle.
  ///
  /// In en, this message translates to:
  /// **'RevenueWatch Premium'**
  String get premiumTitle;

  /// No description provided for @premiumBody.
  ///
  /// In en, this message translates to:
  /// **'One-time purchase, valid forever. Removes all ads and supports further development. All features stay free.'**
  String get premiumBody;

  /// No description provided for @buy.
  ///
  /// In en, this message translates to:
  /// **'Buy for {price}'**
  String buy(Object price);

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get restorePurchases;

  /// No description provided for @purchasePending.
  ///
  /// In en, this message translates to:
  /// **'Purchase pending'**
  String get purchasePending;

  /// No description provided for @purchaseThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Premium is active.'**
  String get purchaseThanks;

  /// No description provided for @nothingToRestore.
  ///
  /// In en, this message translates to:
  /// **'No purchase found'**
  String get nothingToRestore;

  /// No description provided for @purchaseError.
  ///
  /// In en, this message translates to:
  /// **'The purchase could not be completed. Please try again later.'**
  String get purchaseError;

  /// No description provided for @premiumActive.
  ///
  /// In en, this message translates to:
  /// **'Premium active – thank you!'**
  String get premiumActive;

  /// No description provided for @priceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Price currently unavailable'**
  String get priceUnavailable;

  /// No description provided for @lockedTitle.
  ///
  /// In en, this message translates to:
  /// **'RevenueWatch is locked'**
  String get lockedTitle;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @unlockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock to view your revenue'**
  String get unlockReason;

  /// No description provided for @feedbackSubject.
  ///
  /// In en, this message translates to:
  /// **'RevenueWatch feedback'**
  String get feedbackSubject;

  /// Generic network error
  ///
  /// In en, this message translates to:
  /// **'No connection to the server. Please try again.'**
  String get networkError;

  /// Toggle to reveal API key
  ///
  /// In en, this message translates to:
  /// **'Show key'**
  String get showKey;

  /// Toggle to hide API key
  ///
  /// In en, this message translates to:
  /// **'Hide key'**
  String get hideKey;

  /// Paste from clipboard
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get paste;

  /// RevenueCat project after successful check
  ///
  /// In en, this message translates to:
  /// **'Connected to {project}'**
  String rcConnectedTo(String project);

  /// Confirm button
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// Start Google authorization
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get admobSignIn;

  /// Heading for publisher account choice
  ///
  /// In en, this message translates to:
  /// **'AdMob account'**
  String get admobChooseAccount;

  /// Account has no apps
  ///
  /// In en, this message translates to:
  /// **'There are no apps in this AdMob account yet.'**
  String get admobNoApps;

  /// Google sign-in error
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed. Please try again.'**
  String get admobAuthFailed;

  /// Progress while verifying with first report
  ///
  /// In en, this message translates to:
  /// **'Loading the first report …'**
  String get admobFirstReport;

  /// 403 on first report
  ///
  /// In en, this message translates to:
  /// **'Google sign-in worked, but AdMob refused access to the reports. Check that this Google account has access to the AdMob account.'**
  String get admobPermissionMissingBody;

  /// AdMob settings page title
  ///
  /// In en, this message translates to:
  /// **'AdMob'**
  String get admobSettingsTitle;

  /// RevenueCat settings page title
  ///
  /// In en, this message translates to:
  /// **'RevenueCat'**
  String get rcSettingsTitle;

  /// Settings row for app selection
  ///
  /// In en, this message translates to:
  /// **'Included apps'**
  String get includedApps;

  /// Label in AdMob settings
  ///
  /// In en, this message translates to:
  /// **'Last complete day'**
  String get lastCompleteDayLabel;

  /// Badge for newly discovered app
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newBadge;

  /// Snackbar after disconnect
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get disconnected;

  /// Developer configuration missing
  ///
  /// In en, this message translates to:
  /// **'Google sign-in is not configured in this build (client ID missing).'**
  String get googleNotConfigured;

  /// Snackbar after saving
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// Transactions filter: current month including today
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get filterCurrentMonth;

  /// Detail page when row disappeared
  ///
  /// In en, this message translates to:
  /// **'This transaction is no longer in the index.'**
  String get txNotFound;

  /// Detail label for the store
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get txStore;

  /// Detail label for event type
  ///
  /// In en, this message translates to:
  /// **'Event type'**
  String get txType;

  /// Detail label
  ///
  /// In en, this message translates to:
  /// **'Payment status'**
  String get txPaymentStatus;

  /// Detail label for original amount
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get txAmount;

  /// Detail label
  ///
  /// In en, this message translates to:
  /// **'Amount in report currency'**
  String get txReportAmount;

  /// Settings: appearance (light/dark) row title
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// Appearance option: follow the device setting
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get appearanceSystem;

  /// Appearance option: light mode
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appearanceLight;

  /// Appearance option: dark mode
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appearanceDark;

  /// Screen reader: increase vs. comparison, value e.g. '€20.00 (20 %)'
  ///
  /// In en, this message translates to:
  /// **'Up {value}'**
  String deltaUp(String value);

  /// Screen reader: decrease vs. comparison
  ///
  /// In en, this message translates to:
  /// **'Down {value}'**
  String deltaDown(String value);

  /// Screen reader: change below 0.5 % counts as unchanged
  ///
  /// In en, this message translates to:
  /// **'Unchanged ({value})'**
  String deltaFlat(String value);

  /// Screen reader: comparison value is zero, no percentage
  ///
  /// In en, this message translates to:
  /// **'No comparison value'**
  String get deltaNoBase;

  /// Screen reader: share bar RevenueCat vs. AdMob
  ///
  /// In en, this message translates to:
  /// **'RevenueCat {rc}, AdMob {ad}'**
  String splitSemantics(String rc, String ad);

  /// Period card: comparison period not fully covered
  ///
  /// In en, this message translates to:
  /// **'Comparison not available'**
  String get comparisonUnavailable;

  /// Period: the last 7 completed days
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get periodDays7;

  /// Bottom navigation tab: combined overview of all sources
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get tabOverview;

  /// Meta line under the large title: data is fresh; {time} is a time (14:02) or date and time
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String metaUpdated(String time);

  /// Meta line: data is outdated, showing the time of the last successful fetch
  ///
  /// In en, this message translates to:
  /// **'Outdated · as of {time}'**
  String metaStale(String time);

  /// Meta line: device is offline, showing cached data as of the given time
  ///
  /// In en, this message translates to:
  /// **'Offline · as of {time}'**
  String metaOffline(String time);

  /// Meta line: data is currently being refreshed
  ///
  /// In en, this message translates to:
  /// **'Updating …'**
  String get metaUpdating;

  /// Period card: today
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get cardToday;

  /// Period card: yesterday
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get cardYesterday;

  /// Period card: this month up to yesterday
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get cardThisMonth;

  /// Period card: this year up to yesterday
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get cardThisYear;

  /// Period card: the whole previous calendar year
  ///
  /// In en, this message translates to:
  /// **'Last year'**
  String get cardLastYear;

  /// Comparison: same weekday previous week
  ///
  /// In en, this message translates to:
  /// **'vs. same day last week'**
  String get cmpSameWeekday;

  /// Comparison: the 7 days before
  ///
  /// In en, this message translates to:
  /// **'vs. previous 7 days'**
  String get cmpPrev7;

  /// Comparison: same number of days of previous month
  ///
  /// In en, this message translates to:
  /// **'vs. same period last month'**
  String get cmpPrevMonthSame;

  /// Comparison: the month before last month
  ///
  /// In en, this message translates to:
  /// **'vs. month before'**
  String get cmpPrevMonth;

  /// Comparison: same period previous year
  ///
  /// In en, this message translates to:
  /// **'vs. same period last year'**
  String get cmpPrevYearSame;

  /// Comparison: the year before last year
  ///
  /// In en, this message translates to:
  /// **'vs. year before'**
  String get cmpPrevYear;

  /// Section label above period cards
  ///
  /// In en, this message translates to:
  /// **'Periods'**
  String get sectionPeriods;

  /// Today card: value as of a time
  ///
  /// In en, this message translates to:
  /// **'As of {time}'**
  String todayAsOf(String time);

  /// Today card: purchases in another currency not included
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{+ 1 purchase in another currency} other{+ {count} purchases in other currencies}}'**
  String otherCurrencyPurchases(int count);

  /// Info sheet title on the today card
  ///
  /// In en, this message translates to:
  /// **'About these figures'**
  String get overviewInfoTitle;

  /// Short hint on today card when AdMob time zone differs
  ///
  /// In en, this message translates to:
  /// **'AdMob day in {tz}'**
  String todayTzShort(String tz);

  /// KPI card window: current value
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get kpiCurrent;

  /// KPI card window for MRR and ARR: current value, before VAT and store fee
  ///
  /// In en, this message translates to:
  /// **'Current · gross'**
  String get kpiCurrentGross;

  /// KPI card showing an older saved state: last day included
  ///
  /// In en, this message translates to:
  /// **'Data until {date}'**
  String kpiDataUntil(String date);

  /// KPI card window: last 28 completed days
  ///
  /// In en, this message translates to:
  /// **'Last 28 days'**
  String get windowLast28;

  /// KPI card window for revenue per user
  ///
  /// In en, this message translates to:
  /// **'30-day ARPU'**
  String get windowArpu30;

  /// KPI card could not be loaded
  ///
  /// In en, this message translates to:
  /// **'Could not be loaded'**
  String get kpiLoadError;

  /// Chart legend: selected period line
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get legendPeriod;

  /// Comparison line of the previous period
  ///
  /// In en, this message translates to:
  /// **'Previous period'**
  String get previousPeriod;

  /// Statistic: sum
  ///
  /// In en, this message translates to:
  /// **'Sum'**
  String get statSum;

  /// Statistic: average per resolution step, {unit} is Day/Week/Month
  ///
  /// In en, this message translates to:
  /// **'Avg. per {unit}'**
  String statAverage(String unit);

  /// Statistic: maximum
  ///
  /// In en, this message translates to:
  /// **'Maximum'**
  String get statMax;

  /// Statistic: minimum
  ///
  /// In en, this message translates to:
  /// **'Minimum'**
  String get statMin;

  /// Statistic: last value
  ///
  /// In en, this message translates to:
  /// **'Last value'**
  String get statLast;

  /// Detail settings: revenue basis gross/net
  ///
  /// In en, this message translates to:
  /// **'Basis'**
  String get basisLabel;

  /// Detail settings: filters
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filterLabel;

  /// Detail settings: comparison
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get compareLabel;

  /// Filter option: all products
  ///
  /// In en, this message translates to:
  /// **'All products'**
  String get filterAllProducts;

  /// Active filter chip, e.g. 'Country: DE'
  ///
  /// In en, this message translates to:
  /// **'{name}: {value}'**
  String filterChipValue(String name, String value);

  /// Relative purchase time in minutes
  ///
  /// In en, this message translates to:
  /// **'{n} min ago'**
  String relMinutes(int n);

  /// Relative purchase time in hours
  ///
  /// In en, this message translates to:
  /// **'{n} h ago'**
  String relHours(int n);

  /// Relative purchase time in days
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day ago} other{{n} days ago}}'**
  String relDays(int n);

  /// Transactions filter chip: payment status
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get txFilterStatus;

  /// Filter option: all payment statuses
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get filterAllStatuses;

  /// Screen reader text of a transaction row
  ///
  /// In en, this message translates to:
  /// **'{product}, {amount}, {status}, {type}, {store}, country {country}, {time}'**
  String txRowSemantics(
    String product,
    String amount,
    String status,
    String type,
    String store,
    String country,
    String time,
  );

  /// AdMob subview: analysis
  ///
  /// In en, this message translates to:
  /// **'Analysis'**
  String get tabAnalysis;

  /// AdMob today card: provisional with account time zone
  ///
  /// In en, this message translates to:
  /// **'Provisional · account time {tz}'**
  String adTodayProvisional(String tz);

  /// AdMob metric: clicks
  ///
  /// In en, this message translates to:
  /// **'Clicks'**
  String get metricClicks;

  /// AdMob metric: matched requests
  ///
  /// In en, this message translates to:
  /// **'Matched requests'**
  String get metricMatched;

  /// AdMob metric: cost per click
  ///
  /// In en, this message translates to:
  /// **'CPC'**
  String get metricCpc;

  /// Section: revenue split by app
  ///
  /// In en, this message translates to:
  /// **'By app'**
  String get sectionByApp;

  /// Analysis filter label: app
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get filterApp;

  /// Analysis filter label: platform
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get filterPlatform;

  /// Filter option: all (apps or platforms)
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// Screen reader text for an app's revenue share
  ///
  /// In en, this message translates to:
  /// **'{app}: {amount}, {share} of revenue'**
  String appShareSemantics(String app, String amount, String share);

  /// Settings group: data sources
  ///
  /// In en, this message translates to:
  /// **'Data sources'**
  String get settingsDataSources;

  /// Settings group: presentation (appearance, currency, net model, language)
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get settingsPresentation;

  /// Settings group: security
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSecurity;

  /// Settings group: local data (delete)
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsData;

  /// No description provided for @customersOpen.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customersOpen;

  /// No description provided for @customersTitle.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customersTitle;

  /// No description provided for @customerStateActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get customerStateActive;

  /// No description provided for @customerStateCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled – still active'**
  String get customerStateCancelled;

  /// No description provided for @customerStateBillingIssue.
  ///
  /// In en, this message translates to:
  /// **'Billing issue'**
  String get customerStateBillingIssue;

  /// No description provided for @customerStatePaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get customerStatePaused;

  /// No description provided for @customerStateExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get customerStateExpired;

  /// No description provided for @customerStateOneTime.
  ///
  /// In en, this message translates to:
  /// **'One-time purchase only'**
  String get customerStateOneTime;

  /// No description provided for @customerTrial.
  ///
  /// In en, this message translates to:
  /// **'Trial'**
  String get customerTrial;

  /// No description provided for @customerWithAccess.
  ///
  /// In en, this message translates to:
  /// **'with access'**
  String get customerWithAccess;

  /// No description provided for @customerWithoutAccess.
  ///
  /// In en, this message translates to:
  /// **'without access'**
  String get customerWithoutAccess;

  /// No description provided for @customerEndingSoon.
  ///
  /// In en, this message translates to:
  /// **'Ending within 7 days'**
  String get customerEndingSoon;

  /// No description provided for @customerReasonVoluntary.
  ///
  /// In en, this message translates to:
  /// **'voluntary'**
  String get customerReasonVoluntary;

  /// No description provided for @customerReasonBillingError.
  ///
  /// In en, this message translates to:
  /// **'billing error'**
  String get customerReasonBillingError;

  /// No description provided for @customerReasonUnknown.
  ///
  /// In en, this message translates to:
  /// **'reason unknown'**
  String get customerReasonUnknown;

  /// No description provided for @customerExpiredReason.
  ///
  /// In en, this message translates to:
  /// **'Expired – {reason}'**
  String customerExpiredReason(String reason);

  /// No description provided for @customerUntil.
  ///
  /// In en, this message translates to:
  /// **'until {date}'**
  String customerUntil(String date);

  /// No description provided for @customersLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading customers: {done} of {total}'**
  String customersLoading(String done, String total);

  /// No description provided for @customersLoadingHint.
  ///
  /// In en, this message translates to:
  /// **'The figures appear once every paying customer has been checked.'**
  String get customersLoadingHint;

  /// No description provided for @customersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No customers match these filters.'**
  String get customersEmpty;

  /// No description provided for @customerFilterState.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get customerFilterState;

  /// No description provided for @customerFilterAllStates.
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get customerFilterAllStates;

  /// No description provided for @customerSort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get customerSort;

  /// No description provided for @customerSortRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get customerSortRevenue;

  /// No description provided for @customerSortActiveTime.
  ///
  /// In en, this message translates to:
  /// **'Active time'**
  String get customerSortActiveTime;

  /// No description provided for @customerSortLastPurchase.
  ///
  /// In en, this message translates to:
  /// **'Last purchase'**
  String get customerSortLastPurchase;

  /// No description provided for @customerSortEndsAt.
  ///
  /// In en, this message translates to:
  /// **'Next expiry'**
  String get customerSortEndsAt;

  /// No description provided for @customerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search customer ID'**
  String get customerSearchHint;

  /// No description provided for @customersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} customers'**
  String customersCount(String count);

  /// No description provided for @customerFilterReason.
  ///
  /// In en, this message translates to:
  /// **'Ended: {reason}'**
  String customerFilterReason(String reason);

  /// No description provided for @customerFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Active time: {range}'**
  String customerFilterActive(String range);

  /// No description provided for @customerFilterClear.
  ///
  /// In en, this message translates to:
  /// **'Remove filter'**
  String get customerFilterClear;

  /// No description provided for @customerDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 day} other{{count} days}}'**
  String customerDays(int count);

  /// No description provided for @customerMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 month} other{{count} months}}'**
  String customerMonths(int count);

  /// No description provided for @customersReasonsTitle.
  ///
  /// In en, this message translates to:
  /// **'Why subscriptions ended'**
  String get customersReasonsTitle;

  /// No description provided for @customersActiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Active time of customers'**
  String get customersActiveTitle;

  /// No description provided for @customerBucketUnder1.
  ///
  /// In en, this message translates to:
  /// **'< 1 month'**
  String get customerBucketUnder1;

  /// No description provided for @customerBucket1to3.
  ///
  /// In en, this message translates to:
  /// **'1–3 months'**
  String get customerBucket1to3;

  /// No description provided for @customerBucket3to12.
  ///
  /// In en, this message translates to:
  /// **'3–12 months'**
  String get customerBucket3to12;

  /// No description provided for @customerBucketOver12.
  ///
  /// In en, this message translates to:
  /// **'> 12 months'**
  String get customerBucketOver12;

  /// No description provided for @customerWindow30.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get customerWindow30;

  /// No description provided for @customerWindow90.
  ///
  /// In en, this message translates to:
  /// **'90 days'**
  String get customerWindow90;

  /// No description provided for @customerWindow12m.
  ///
  /// In en, this message translates to:
  /// **'12 months'**
  String get customerWindow12m;

  /// No description provided for @customerDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customerDetailTitle;

  /// No description provided for @customerIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Customer ID'**
  String get customerIdLabel;

  /// No description provided for @customerCopyId.
  ///
  /// In en, this message translates to:
  /// **'Copy customer ID'**
  String get customerCopyId;

  /// No description provided for @customerIdCopied.
  ///
  /// In en, this message translates to:
  /// **'Customer ID copied'**
  String get customerIdCopied;

  /// No description provided for @customerStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get customerStatus;

  /// No description provided for @customerActiveTime.
  ///
  /// In en, this message translates to:
  /// **'Active time'**
  String get customerActiveTime;

  /// No description provided for @customerRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get customerRevenue;

  /// No description provided for @customerRenewals.
  ///
  /// In en, this message translates to:
  /// **'Renewals'**
  String get customerRenewals;

  /// No description provided for @customerSince.
  ///
  /// In en, this message translates to:
  /// **'Customer since'**
  String get customerSince;

  /// No description provided for @customerEndsAt.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get customerEndsAt;

  /// No description provided for @customerCancelledAt.
  ///
  /// In en, this message translates to:
  /// **'Cancelled on'**
  String get customerCancelledAt;

  /// No description provided for @customerTimeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get customerTimeline;

  /// Section title in the customer detail: subscription facts (revenue, renewals, product)
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get customerSectionSubscription;

  /// Section title in the customer detail: when, where and with what the customer last used the app
  ///
  /// In en, this message translates to:
  /// **'Usage'**
  String get customerSectionUsage;

  /// When the customer last opened the app; row label and timeline entry
  ///
  /// In en, this message translates to:
  /// **'Last opened'**
  String get customerLastOpened;

  /// Row label: country where the customer last opened the app; followed by a country code
  ///
  /// In en, this message translates to:
  /// **'Last seen in'**
  String get customerLastSeenCountry;

  /// Row label: store country of the latest transaction, as opposed to customerLastSeenCountry
  ///
  /// In en, this message translates to:
  /// **'Country (store)'**
  String get customerStoreCountry;

  /// Row label: app version the customer last used
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get customerAppVersion;

  /// Row label: when the usage data was fetched; followed by date and time
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get customerUsageAsOf;

  /// Screen reader text of a placeholder while usage data is loading
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get customerUsageLoading;

  /// Shown instead of the usage data when it could not be fetched and nothing is stored
  ///
  /// In en, this message translates to:
  /// **'Usage data could not be loaded'**
  String get customerUsageFailed;

  /// App version in the timeline entry "Last opened", e.g. App 2.2.8
  ///
  /// In en, this message translates to:
  /// **'App {version}'**
  String timelineApp(String version);

  /// Screen reader text of a payment in the customer timeline
  ///
  /// In en, this message translates to:
  /// **'{date}: {event}, {product}, {amount}'**
  String customerTimelinePaymentSemantics(String date, String event, String product, String amount);

  /// No description provided for @timelineStarted.
  ///
  /// In en, this message translates to:
  /// **'{product} started'**
  String timelineStarted(String product);

  /// No description provided for @timelineEnded.
  ///
  /// In en, this message translates to:
  /// **'{product} ended'**
  String timelineEnded(String product);

  /// No description provided for @timelineCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled ({reason})'**
  String timelineCancelled(String reason);

  /// No description provided for @timelineUncancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancellation withdrawn'**
  String get timelineUncancelled;

  /// No description provided for @timelineExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired ({reason})'**
  String timelineExpired(String reason);

  /// No description provided for @timelineBillingIssue.
  ///
  /// In en, this message translates to:
  /// **'Billing issue'**
  String get timelineBillingIssue;

  /// No description provided for @timelineProductChange.
  ///
  /// In en, this message translates to:
  /// **'Switched from {from} to {to}'**
  String timelineProductChange(String from, String to);

  /// No description provided for @timelinePaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get timelinePaused;

  /// No description provided for @customerOpenDashboard.
  ///
  /// In en, this message translates to:
  /// **'Open in RevenueCat'**
  String get customerOpenDashboard;

  /// No description provided for @customerDashboardDemo.
  ///
  /// In en, this message translates to:
  /// **'Not available in demo mode'**
  String get customerDashboardDemo;

  /// No description provided for @customerDashboardFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the browser'**
  String get customerDashboardFailed;

  /// No description provided for @txShowCustomer.
  ///
  /// In en, this message translates to:
  /// **'Show customer'**
  String get txShowCustomer;

  /// No description provided for @customerRowSemantics.
  ///
  /// In en, this message translates to:
  /// **'{id}, {state}, {product}, {store}, active for {time}, revenue {revenue}'**
  String customerRowSemantics(String id, String state, String product, String store, String time, String revenue);

  /// No description provided for @customerTileSemantics.
  ///
  /// In en, this message translates to:
  /// **'{label}: {count} customers'**
  String customerTileSemantics(String label, String count);

  /// No description provided for @customerTimelineSemantics.
  ///
  /// In en, this message translates to:
  /// **'{date}: {event}'**
  String customerTimelineSemantics(String date, String event);

  /// No description provided for @rcAddProject.
  ///
  /// In en, this message translates to:
  /// **'Add project'**
  String get rcAddProject;

  /// No description provided for @rcAddAnotherProject.
  ///
  /// In en, this message translates to:
  /// **'Add another project'**
  String get rcAddAnotherProject;

  /// No description provided for @rcReplaceKey.
  ///
  /// In en, this message translates to:
  /// **'Replace key'**
  String get rcReplaceKey;

  /// No description provided for @rcEnterKey.
  ///
  /// In en, this message translates to:
  /// **'Enter key'**
  String get rcEnterKey;

  /// No description provided for @rcKeyDeveloper.
  ///
  /// In en, this message translates to:
  /// **'This is a developer key. RevenueWatch needs a secret API key (v2) for each project.'**
  String get rcKeyDeveloper;

  /// No description provided for @rcKeyOtherProject.
  ///
  /// In en, this message translates to:
  /// **'This key belongs to a different project. Nothing was saved.'**
  String get rcKeyOtherProject;

  /// No description provided for @rcRemoveProject.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get rcRemoveProject;

  /// No description provided for @rcRemoveProjectTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {project}?'**
  String rcRemoveProjectTitle(String project);

  /// No description provided for @rcRemoveProjectBody.
  ///
  /// In en, this message translates to:
  /// **'This project\'s key, icon, metrics, transactions and customers will be deleted from this device. Other projects stay unchanged.'**
  String get rcRemoveProjectBody;

  /// No description provided for @rcProjectCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 project} other{{count} projects}}'**
  String rcProjectCount(int count);

  /// No description provided for @filterAllProjects.
  ///
  /// In en, this message translates to:
  /// **'All projects'**
  String get filterAllProjects;

  /// No description provided for @perProject.
  ///
  /// In en, this message translates to:
  /// **'per project'**
  String get perProject;

  /// No description provided for @withoutProjects.
  ///
  /// In en, this message translates to:
  /// **'without project {projects}'**
  String withoutProjects(String projects);

  /// No description provided for @staleProjects.
  ///
  /// In en, this message translates to:
  /// **'Outdated: {projects}'**
  String staleProjects(String projects);

  /// No description provided for @txProjectsPending.
  ///
  /// In en, this message translates to:
  /// **'Still being checked: {projects}'**
  String txProjectsPending(String projects);

  /// No description provided for @filterNeedsProject.
  ///
  /// In en, this message translates to:
  /// **'Store, country and product can only be filtered for a single project.'**
  String get filterNeedsProject;

  /// Approximate change of the today total, e.g. approx. ▲ €12.30 (18%)
  ///
  /// In en, this message translates to:
  /// **'approx. {value}'**
  String approxValue(String value);

  /// Today total and comparison value are both 0
  ///
  /// In en, this message translates to:
  /// **'unchanged'**
  String get deltaUnchanged;

  /// Comparison of the today card
  ///
  /// In en, this message translates to:
  /// **'vs. last week, same time'**
  String get cmpSameTime;

  /// Screen reader text for the approximate change
  ///
  /// In en, this message translates to:
  /// **'{change}, approximate, {comparison}'**
  String deltaApproxSemantics(String change, String comparison);

  /// Info sheet
  ///
  /// In en, this message translates to:
  /// **'The comparison for today is an approximation: it covers the same weekday last week up to the time of the value shown.'**
  String get todayApproxHint;

  /// Info sheet, only with AdMob connected
  ///
  /// In en, this message translates to:
  /// **'The AdMob comparison value is calculated pro rata by time of day, because AdMob does not provide hourly values.'**
  String get todayApproxAdHint;

  /// Setting: gross or net revenue in the overview
  ///
  /// In en, this message translates to:
  /// **'Revenue in the overview'**
  String get overviewBasis;

  /// Info sheet: selected revenue basis
  ///
  /// In en, this message translates to:
  /// **'RevenueCat share: {basis}'**
  String overviewBasisInfo(String basis);

  /// Detail sheet of the today card: comparison up to the same time
  ///
  /// In en, this message translates to:
  /// **'Last week until {time}'**
  String lastWeekUntil(String time);

  /// No description provided for @lastWeekFullDay.
  ///
  /// In en, this message translates to:
  /// **'Last week, full day'**
  String get lastWeekFullDay;

  /// No description provided for @comparisonValue.
  ///
  /// In en, this message translates to:
  /// **'Comparison value'**
  String get comparisonValue;

  /// No description provided for @sectionFromIndex.
  ///
  /// In en, this message translates to:
  /// **'From the transaction index'**
  String get sectionFromIndex;

  /// Marks counts and products in the detail sheet
  ///
  /// In en, this message translates to:
  /// **'incomplete – the transaction history has not been fully checked yet'**
  String get indexIncompleteHint;

  /// No description provided for @countNewPurchases.
  ///
  /// In en, this message translates to:
  /// **'New purchases'**
  String get countNewPurchases;

  /// No description provided for @countRenewals.
  ///
  /// In en, this message translates to:
  /// **'Renewals'**
  String get countRenewals;

  /// No description provided for @countOneTime.
  ///
  /// In en, this message translates to:
  /// **'One-time purchases'**
  String get countOneTime;

  /// Paid purchases of unknown type or product changes
  ///
  /// In en, this message translates to:
  /// **'Other purchases'**
  String get countOther;

  /// No description provided for @countRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get countRefunded;

  /// No description provided for @sectionTopProducts.
  ///
  /// In en, this message translates to:
  /// **'Top products by revenue'**
  String get sectionTopProducts;

  /// No description provided for @sectionByProject.
  ///
  /// In en, this message translates to:
  /// **'By project'**
  String get sectionByProject;

  /// No description provided for @sectionLatestPurchases.
  ///
  /// In en, this message translates to:
  /// **'Latest purchases today'**
  String get sectionLatestPurchases;

  /// No description provided for @noPurchasesToday.
  ///
  /// In en, this message translates to:
  /// **'No purchases yet today'**
  String get noPurchasesToday;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'es', 'fr', 'it', 'ja', 'ko', 'nl', 'pl', 'pt', 'tr', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hans':
            return AppLocalizationsZhHans();
        }
        break;
      }
  }

  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'BR':
            return AppLocalizationsPtBr();
        }
        break;
      }
  }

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
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'nl':
      return AppLocalizationsNl();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'tr':
      return AppLocalizationsTr();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'RevenueWatch';

  @override
  String get tabRevenueCat => 'RevenueCat';

  @override
  String get tabAdMob => 'AdMob';

  @override
  String get tabTransactions => 'Transactions';

  @override
  String get tabSettings => 'Settings';

  @override
  String get demoBadge => 'DEMO';

  @override
  String get demoBanner => 'Demo mode – synthetic data';

  @override
  String notConnectedTitle(Object source) {
    return '$source not connected';
  }

  @override
  String notConnectedBody(Object source) {
    return 'Connect $source to see your figures here.';
  }

  @override
  String get connect => 'Connect';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get close => 'Close';

  @override
  String get next => 'Next';

  @override
  String get skip => 'Skip';

  @override
  String get done => 'Done';

  @override
  String asOf(Object time) {
    return 'As of $time';
  }

  @override
  String get staleHint => 'Update failed – showing last saved data';

  @override
  String get never => 'never';

  @override
  String get loading => 'Loading …';

  @override
  String get notAvailable => 'not available';

  @override
  String get unknownValue => 'unknown';

  @override
  String get provisional => 'provisional';

  @override
  String get incomplete => 'incomplete';

  @override
  String get noData => 'No data for this period';

  @override
  String get periodLabel => 'Period';

  @override
  String get resolutionLabel => 'Resolution';

  @override
  String get periodCurrentMonth => 'This month to yesterday';

  @override
  String get periodLastMonth => 'Last month';

  @override
  String get periodDays30 => 'Last 30 days';

  @override
  String get periodDays90 => 'Last 90 days';

  @override
  String periodMonths(int count) {
    return 'Last $count months';
  }

  @override
  String get resolutionDay => 'Day';

  @override
  String get resolutionWeek => 'Week';

  @override
  String get resolutionMonth => 'Month';

  @override
  String dateRange(Object end, Object start) {
    return '$start – $end';
  }

  @override
  String get metricGross => 'Gross revenue';

  @override
  String get metricNet => 'Net (model)';

  @override
  String get metricNewCustomers => 'New customers';

  @override
  String get metricActiveCustomers => 'Active customers';

  @override
  String get metricMrr => 'Monthly recurring revenue (MRR)';

  @override
  String get metricArr => 'Annual recurring revenue (ARR)';

  @override
  String get metricSubscriptions => 'Active paid subscriptions';

  @override
  String get metricChurn => 'Churn rate';

  @override
  String get metricArpu => 'Revenue per user';

  @override
  String get descGross =>
      'Subscription and purchase revenue after refunds in the report currency, as reported by RevenueCat.';

  @override
  String get descNet =>
      'Estimate: gross ÷ (1 + VAT) × (1 − store fee) with your saved percentages. Not a payout and not tax advice.';

  @override
  String get descNewCustomers =>
      'Newly recorded RevenueCat customers by cohort date. Not installs and not only paying users.';

  @override
  String get descActiveCustomers =>
      'Unique customers with RevenueCat SDK activity per day, regardless of purchases. Only the last 28 completed days are reliably available.';

  @override
  String get descMrr =>
      'Recurring subscription revenue at the end of each period, normalized to one month: an annual subscription counts as one twelfth. One-time purchases are not included. Gross, before VAT and store fee are deducted. A stock value – never summed over periods.';

  @override
  String get descArr =>
      'MRR × 12: extrapolates the current monthly recurring revenue to one year. A projection of the current state, not a forecast. Gross, before VAT and store fee are deducted. A stock value – never summed over periods.';

  @override
  String get descSubscriptions =>
      'Active paid subscriptions at the end of each period. A stock value; cancelled subscriptions stay active until access ends.';

  @override
  String get descChurn =>
      'Net loss of paid subscriptions ÷ active subscriptions at period start × 100. RevenueCat\'s native rate per day, week or month – never an average of daily rates.';

  @override
  String get descArpu =>
      '30-day ARPU by new-customer cohort: revenue on days 0–30 per new customer. Immature cohorts are excluded.';

  @override
  String get metricAdRevenue => 'Ad revenue';

  @override
  String get metricEcpm => 'eCPM';

  @override
  String get metricImpressions => 'Impressions';

  @override
  String get metricRequests => 'Ad requests';

  @override
  String get metricMatchRate => 'Match rate';

  @override
  String get metricShowRate => 'Show rate';

  @override
  String get metricCtr => 'CTR';

  @override
  String get metricAndroidRevenue => 'Revenue Android';

  @override
  String get metricIosRevenue => 'Revenue iOS';

  @override
  String get descAdRevenue => 'Estimated AdMob earnings of the selected apps. No store fees or VAT deductions.';

  @override
  String get descEcpm =>
      'Earnings per 1,000 impressions, calculated from the totals of the period (weighted by impressions).';

  @override
  String get descImpressions => 'Ad impressions actually served.';

  @override
  String get descRequests => 'Number of ad requests.';

  @override
  String get descMatchRate =>
      'Matched requests ÷ ad requests × 100, calculated from totals – never an average of rates.';

  @override
  String get descShowRate => 'Impressions ÷ matched requests × 100.';

  @override
  String get descCtr => 'Clicks ÷ impressions × 100.';

  @override
  String get descAndroidRevenue => 'Estimated AdMob earnings of the selected Android apps.';

  @override
  String get descIosRevenue => 'Estimated AdMob earnings of the selected iOS apps.';

  @override
  String get metricInfo => 'About this metric';

  @override
  String get window28 => '28-day window';

  @override
  String excludedPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count incomplete periods excluded',
      one: '1 incomplete period excluded',
    );
    return '$_temp0';
  }

  @override
  String get chartError => 'Could not load the chart.';

  @override
  String chartSemantics(Object end, Object last, Object max, Object metric, Object min, Object start) {
    return '$metric, $start to $end. Minimum $min, maximum $max, latest $last.';
  }

  @override
  String get exportCsv => 'Export CSV';

  @override
  String netModelLabel(Object fee, Object vat) {
    return 'Model · VAT $vat % · store fee $fee %';
  }

  @override
  String get netModelDisclaimer => 'Estimate – not a payout and not tax advice.';

  @override
  String appsIncluded(Object selected, Object total) {
    return '$selected of $total apps';
  }

  @override
  String get admobDelay => 'AdMob data arrives with a delay of a few hours; recent days are provisional.';

  @override
  String admobTimezone(Object tz) {
    return 'Report days in $tz';
  }

  @override
  String backfillProgress(Object percent) {
    return 'Loading history … $percent %';
  }

  @override
  String lastCompleteDay(Object date) {
    return 'Last complete day: $date';
  }

  @override
  String currencyMismatch(Object currency) {
    return 'AdMob delivered amounts in $currency instead of the report currency.';
  }

  @override
  String get newAppsHint => 'New apps in your AdMob account are not included yet.';

  @override
  String historyUnavailable(Object date) {
    return 'No data available before $date';
  }

  @override
  String get mixedBasisHint => 'Total = booked subscription revenue + estimated ad revenue. Mixed basis, not a payout.';

  @override
  String tzHint(Object tz) {
    return 'AdMob days in $tz, RevenueCat days in UTC';
  }

  @override
  String currencyDiffers(Object adCurrency, Object rcCurrency) {
    return 'AdMob amounts are in $adCurrency, subscriptions in $rcCurrency – no total is formed.';
  }

  @override
  String get basisGross => 'Gross';

  @override
  String get basisNet => 'Net model';

  @override
  String get firstLoad => 'Loading your data for the first time …';

  @override
  String txCoverageComplete(Object time) {
    return 'Fully checked · $time';
  }

  @override
  String get txCoveragePartial => 'History not fully checked yet – completing in the background';

  @override
  String txScanProgress(Object count) {
    return 'Completing history in the background · $count customers checked';
  }

  @override
  String txScanProgressPayers(Object count) {
    return 'Completing history in the background · $count paying customers checked';
  }

  @override
  String txPayersProgress(Object done, Object total) {
    return 'Updating paying customers · $done of $total';
  }

  @override
  String get txTodayProgress => 'Loading today\'s purchases';

  @override
  String get syncRunning => 'Syncing …';

  @override
  String get filterToday => 'Today';

  @override
  String get filter7 => '7 days';

  @override
  String get filter30 => '30 days';

  @override
  String get filterAllStores => 'All stores';

  @override
  String get filterAllTypes => 'All types';

  @override
  String get filterAllCountries => 'All countries';

  @override
  String get searchHint => 'Product, customer or transaction ID';

  @override
  String dayHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count payments', one: '1 payment');
    return '$_temp0 · $sum';
  }

  @override
  String totalHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count payments', one: '1 payment');
    return '$_temp0 in total · $sum';
  }

  @override
  String otherCurrencyPlus(Object amount) {
    return '+ $amount';
  }

  @override
  String get noTransactions => 'No transactions for this filter';

  @override
  String get loadMore => 'Load more';

  @override
  String get eventRenewal => 'Renewal';

  @override
  String get eventInitial => 'First purchase';

  @override
  String get eventOneTime => 'One-time purchase';

  @override
  String get eventChange => 'Product change';

  @override
  String get eventRefund => 'Refund';

  @override
  String get eventUnknown => 'Unknown';

  @override
  String get statusPaid => 'Paid';

  @override
  String get statusRefunded => 'Refunded';

  @override
  String get statusUnknown => 'Status unknown';

  @override
  String get storeApple => 'App Store';

  @override
  String get storeGoogle => 'Google Play';

  @override
  String get storeOther => 'Other store';

  @override
  String get txDetailTitle => 'Transaction';

  @override
  String get txIdentifiers => 'Identifiers';

  @override
  String get txId => 'Transaction ID';

  @override
  String get txCustomer => 'Customer (pseudonymised)';

  @override
  String get txProduct => 'Product';

  @override
  String get txSubscription => 'Subscription ID';

  @override
  String get txPurchasedAt => 'Purchased';

  @override
  String get txExpiresAt => 'Expires';

  @override
  String get txCountry => 'Country';

  @override
  String get txComponents => 'Provider amounts (original currency)';

  @override
  String get txGross => 'Gross';

  @override
  String get txTax => 'Tax';

  @override
  String get txCommission => 'Commission';

  @override
  String get txProceeds => 'Proceeds';

  @override
  String get txNetModel => 'Net model';

  @override
  String get txNetModelUnavailable => 'Only for amounts in the report currency';

  @override
  String get txSubscriptionState => 'Subscription (current snapshot)';

  @override
  String get txSubStatus => 'Status';

  @override
  String get txAutoRenew => 'Auto-renewal';

  @override
  String get txAccess => 'Grants access';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String txIndexAsOf(Object time) {
    return 'Index as of $time';
  }

  @override
  String get settingsAbout => 'About';

  @override
  String get rcConnectTitle => 'Connect RevenueCat';

  @override
  String get rcKeyLabel => 'Secret API key (v2)';

  @override
  String get rcGuide =>
      'In RevenueCat open Project settings → API keys and create a new secret key (API v2) with read-only access to Charts & metrics, Customer information, Audiences and Project configuration. The key is stored only in your device\'s secure storage and is sent only to api.revenuecat.com. A key belongs to exactly one project: create a separate key for each additional project.';

  @override
  String get rcKeyEmpty => 'Please enter a key.';

  @override
  String get rcKeyPublic => 'This is a public SDK key. RevenueWatch needs a secret API key (v2).';

  @override
  String get rcKeyFormat => 'This does not look like a secret API key (v2).';

  @override
  String get rcKeyInvalid => 'Key invalid or without permission';

  @override
  String get rcNoProjects => 'This key cannot access any project.';

  @override
  String get rcChooseProject => 'Choose project';

  @override
  String get rcAudienceHint =>
      'This key lacks read access to Audiences. Transactions are still completed, but much faster with Audiences read access.';

  @override
  String get txAudienceHint =>
      'With Audiences read access for the RevenueCat key, completing the history would be much faster.';

  @override
  String get rcCheck => 'Check key';

  @override
  String get rcDisconnect => 'Disconnect RevenueCat';

  @override
  String get rcDisconnectBody =>
      'The keys of all projects will be removed. Keep the cached RevenueCat data and transaction index of all projects as historical data?';

  @override
  String get disconnectKeep => 'Keep data';

  @override
  String get disconnectDelete => 'Delete data';

  @override
  String get historicalBadge => 'Disconnected – historical data';

  @override
  String get rcReauth => 'Key invalid – reconnect';

  @override
  String get reconnect => 'Reconnect';

  @override
  String get project => 'Project';

  @override
  String get apiKey => 'API key';

  @override
  String get reportCurrency => 'Report currency';

  @override
  String get admobConnectTitle => 'Connect AdMob';

  @override
  String get admobConnectBody =>
      'Sign in with Google and allow read-only access to AdMob reports. No password is entered in RevenueWatch.';

  @override
  String get admobScopeDenied => 'Access to AdMob reports is required to show your ad revenue.';

  @override
  String get admobNoAccount => 'No AdMob account found for this Google account';

  @override
  String admobConfirm(Object currency, Object id, Object tz) {
    return 'Publisher $id · $currency · $tz';
  }

  @override
  String get admobChooseApps => 'Apps to include';

  @override
  String get admobMinOneApp => 'Select at least one app';

  @override
  String get admobPermissionMissing => 'Permission missing';

  @override
  String get admobReauth => 'AdMob access expired – reconnect';

  @override
  String admobAccountSwitch(Object id) {
    return 'This Google account belongs to another AdMob account ($id). Replace the existing AdMob data?';
  }

  @override
  String get admobReplace => 'Replace data';

  @override
  String get admobLocalDisconnect => 'Disconnected locally – revocation at Google not confirmed';

  @override
  String get googlePermissions => 'Open Google account permissions';

  @override
  String get admobDisconnect => 'Disconnect AdMob';

  @override
  String get admobDisconnectBody => 'Access will be revoked at Google. Keep the cached AdMob data as historical data?';

  @override
  String get publisherId => 'Publisher ID';

  @override
  String get currency => 'Currency';

  @override
  String get timezone => 'Time zone';

  @override
  String get lastFetch => 'Last fetch';

  @override
  String lastError(Object kind, Object time) {
    return 'Last error: $kind, $time';
  }

  @override
  String get statusConnected => 'Connected';

  @override
  String get statusNotConnected => 'Not connected';

  @override
  String get errAuth => 'Authorization';

  @override
  String get errForbidden => 'Permission';

  @override
  String get errRateLimit => 'Temporarily too many requests';

  @override
  String get errNetwork => 'Network';

  @override
  String get errServer => 'Server';

  @override
  String get errInvalid => 'Invalid response';

  @override
  String get errUnknown => 'Unknown';

  @override
  String get netModelTitle => 'Net model';

  @override
  String get vatLabel => 'VAT (%)';

  @override
  String get feeLabel => 'Store fee (%)';

  @override
  String get invalidPercent => 'Enter a value between 0 and 100';

  @override
  String get language => 'Language';

  @override
  String get systemLanguage => 'System language';

  @override
  String get backgroundRefresh => 'Background refresh';

  @override
  String get appLock => 'App lock';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get terms => 'Terms of use';

  @override
  String get deleteAll => 'Delete all local data';

  @override
  String get deleteAllBody =>
      'Removes cached data, the transaction index, sync states and all access keys. Premium stays active.';

  @override
  String get demoStart => 'View demo';

  @override
  String get demoEnd => 'Connect real data';

  @override
  String get demoActive => 'Demo mode is active';

  @override
  String get premium => 'Premium';

  @override
  String get removeAds => 'Remove ads';

  @override
  String get rateApp => 'Rate app';

  @override
  String get sendFeedback => 'Send feedback';

  @override
  String get adPrivacyOptions => 'Ad privacy options';

  @override
  String get welcomeTitle => 'All your app revenue at a glance';

  @override
  String get welcomeBody =>
      'Subscriptions from RevenueCat and ad revenue from AdMob – combined, read-only and offline-capable.';

  @override
  String get noBackend => 'No backend of our own – your data stays on your device.';

  @override
  String get onboardingRcBody => 'Connect your RevenueCat project with a read-only secret key.';

  @override
  String get onboardingAdBody => 'Connect your AdMob account via Google sign-in.';

  @override
  String get onboardingNeedOne => 'Connect at least one source or view the demo.';

  @override
  String get premiumTitle => 'RevenueWatch Premium';

  @override
  String get premiumBody =>
      'One-time purchase, valid forever. Removes all ads and supports further development. All features stay free.';

  @override
  String buy(Object price) {
    return 'Buy for $price';
  }

  @override
  String get restorePurchases => 'Restore purchases';

  @override
  String get purchasePending => 'Purchase pending';

  @override
  String get purchaseThanks => 'Thank you! Premium is active.';

  @override
  String get nothingToRestore => 'No purchase found';

  @override
  String get purchaseError => 'The purchase could not be completed. Please try again later.';

  @override
  String get premiumActive => 'Premium active – thank you!';

  @override
  String get priceUnavailable => 'Price currently unavailable';

  @override
  String get lockedTitle => 'RevenueWatch is locked';

  @override
  String get unlock => 'Unlock';

  @override
  String get unlockReason => 'Unlock to view your revenue';

  @override
  String get feedbackSubject => 'RevenueWatch feedback';

  @override
  String get networkError => 'No connection to the server. Please try again.';

  @override
  String get showKey => 'Show key';

  @override
  String get hideKey => 'Hide key';

  @override
  String get paste => 'Paste';

  @override
  String rcConnectedTo(String project) {
    return 'Connected to $project';
  }

  @override
  String get confirm => 'Confirm';

  @override
  String get admobSignIn => 'Sign in with Google';

  @override
  String get admobChooseAccount => 'AdMob account';

  @override
  String get admobNoApps => 'There are no apps in this AdMob account yet.';

  @override
  String get admobAuthFailed => 'Google sign-in failed. Please try again.';

  @override
  String get admobFirstReport => 'Loading the first report …';

  @override
  String get admobPermissionMissingBody =>
      'Google sign-in worked, but AdMob refused access to the reports. Check that this Google account has access to the AdMob account.';

  @override
  String get admobSettingsTitle => 'AdMob';

  @override
  String get rcSettingsTitle => 'RevenueCat';

  @override
  String get includedApps => 'Included apps';

  @override
  String get lastCompleteDayLabel => 'Last complete day';

  @override
  String get newBadge => 'New';

  @override
  String get disconnected => 'Disconnected';

  @override
  String get googleNotConfigured => 'Google sign-in is not configured in this build (client ID missing).';

  @override
  String get saved => 'Saved';

  @override
  String get filterCurrentMonth => 'This month';

  @override
  String get txNotFound => 'This transaction is no longer in the index.';

  @override
  String get txStore => 'Store';

  @override
  String get txType => 'Event type';

  @override
  String get txPaymentStatus => 'Payment status';

  @override
  String get txAmount => 'Amount';

  @override
  String get txReportAmount => 'Amount in report currency';

  @override
  String get appearance => 'Appearance';

  @override
  String get appearanceSystem => 'System';

  @override
  String get appearanceLight => 'Light';

  @override
  String get appearanceDark => 'Dark';

  @override
  String deltaUp(String value) {
    return 'Up $value';
  }

  @override
  String deltaDown(String value) {
    return 'Down $value';
  }

  @override
  String deltaFlat(String value) {
    return 'Unchanged ($value)';
  }

  @override
  String get deltaNoBase => 'No comparison value';

  @override
  String splitSemantics(String rc, String ad) {
    return 'RevenueCat $rc, AdMob $ad';
  }

  @override
  String get comparisonUnavailable => 'Comparison not available';

  @override
  String get periodDays7 => 'Last 7 days';

  @override
  String get tabOverview => 'Overview';

  @override
  String metaUpdated(String time) {
    return 'Updated $time';
  }

  @override
  String metaStale(String time) {
    return 'Outdated · as of $time';
  }

  @override
  String metaOffline(String time) {
    return 'Offline · as of $time';
  }

  @override
  String get metaUpdating => 'Updating …';

  @override
  String get cardToday => 'Today';

  @override
  String get cardYesterday => 'Yesterday';

  @override
  String get cardThisMonth => 'This month';

  @override
  String get cardThisYear => 'This year';

  @override
  String get cardLastYear => 'Last year';

  @override
  String get cmpSameWeekday => 'vs. same day last week';

  @override
  String get cmpPrev7 => 'vs. previous 7 days';

  @override
  String get cmpPrevMonthSame => 'vs. same period last month';

  @override
  String get cmpPrevMonth => 'vs. month before';

  @override
  String get cmpPrevYearSame => 'vs. same period last year';

  @override
  String get cmpPrevYear => 'vs. year before';

  @override
  String get sectionPeriods => 'Periods';

  @override
  String todayAsOf(String time) {
    return 'As of $time';
  }

  @override
  String otherCurrencyPurchases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count purchases in other currencies',
      one: '+ 1 purchase in another currency',
    );
    return '$_temp0';
  }

  @override
  String get overviewInfoTitle => 'About these figures';

  @override
  String todayTzShort(String tz) {
    return 'AdMob day in $tz';
  }

  @override
  String get kpiCurrent => 'Current';

  @override
  String get kpiCurrentGross => 'Current · gross';

  @override
  String kpiDataUntil(String date) {
    return 'Data until $date';
  }

  @override
  String get windowLast28 => 'Last 28 days';

  @override
  String get windowArpu30 => '30-day ARPU';

  @override
  String get kpiLoadError => 'Could not be loaded';

  @override
  String get legendPeriod => 'Period';

  @override
  String get previousPeriod => 'Previous period';

  @override
  String get statSum => 'Sum';

  @override
  String statAverage(String unit) {
    return 'Avg. per $unit';
  }

  @override
  String get statMax => 'Maximum';

  @override
  String get statMin => 'Minimum';

  @override
  String get statLast => 'Last value';

  @override
  String get basisLabel => 'Basis';

  @override
  String get filterLabel => 'Filter';

  @override
  String get compareLabel => 'Compare';

  @override
  String get filterAllProducts => 'All products';

  @override
  String filterChipValue(String name, String value) {
    return '$name: $value';
  }

  @override
  String relMinutes(int n) {
    return '$n min ago';
  }

  @override
  String relHours(int n) {
    return '$n h ago';
  }

  @override
  String relDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n days ago', one: '1 day ago');
    return '$_temp0';
  }

  @override
  String get txFilterStatus => 'Status';

  @override
  String get filterAllStatuses => 'All statuses';

  @override
  String txRowSemantics(
    String product,
    String amount,
    String status,
    String type,
    String store,
    String country,
    String time,
  ) {
    return '$product, $amount, $status, $type, $store, country $country, $time';
  }

  @override
  String get tabAnalysis => 'Analysis';

  @override
  String adTodayProvisional(String tz) {
    return 'Provisional · account time $tz';
  }

  @override
  String get metricClicks => 'Clicks';

  @override
  String get metricMatched => 'Matched requests';

  @override
  String get metricCpc => 'CPC';

  @override
  String get sectionByApp => 'By app';

  @override
  String get filterApp => 'App';

  @override
  String get filterPlatform => 'Platform';

  @override
  String get filterAll => 'All';

  @override
  String appShareSemantics(String app, String amount, String share) {
    return '$app: $amount, $share of revenue';
  }

  @override
  String get settingsDataSources => 'Data sources';

  @override
  String get settingsPresentation => 'Display';

  @override
  String get settingsSecurity => 'Security';

  @override
  String get settingsData => 'Data';

  @override
  String get customersOpen => 'Customers';

  @override
  String get customersTitle => 'Customers';

  @override
  String get customerStateActive => 'Active';

  @override
  String get customerStateCancelled => 'Cancelled – still active';

  @override
  String get customerStateBillingIssue => 'Billing issue';

  @override
  String get customerStatePaused => 'Paused';

  @override
  String get customerStateExpired => 'Expired';

  @override
  String get customerStateOneTime => 'One-time purchase only';

  @override
  String get customerTrial => 'Trial';

  @override
  String get customerWithAccess => 'with access';

  @override
  String get customerWithoutAccess => 'without access';

  @override
  String get customerEndingSoon => 'Ending within 7 days';

  @override
  String get customerReasonVoluntary => 'voluntary';

  @override
  String get customerReasonBillingError => 'billing error';

  @override
  String get customerReasonUnknown => 'reason unknown';

  @override
  String customerExpiredReason(String reason) {
    return 'Expired – $reason';
  }

  @override
  String customerUntil(String date) {
    return 'until $date';
  }

  @override
  String customersLoading(String done, String total) {
    return 'Loading customers: $done of $total';
  }

  @override
  String get customersLoadingHint => 'The figures appear once every paying customer has been checked.';

  @override
  String get customersEmpty => 'No customers match these filters.';

  @override
  String get customerFilterState => 'Status';

  @override
  String get customerFilterAllStates => 'All statuses';

  @override
  String get customerSort => 'Sort';

  @override
  String get customerSortRevenue => 'Revenue';

  @override
  String get customerSortActiveTime => 'Active time';

  @override
  String get customerSortLastPurchase => 'Last purchase';

  @override
  String get customerSortEndsAt => 'Next expiry';

  @override
  String get customerSearchHint => 'Search customer ID';

  @override
  String customersCount(String count) {
    return '$count customers';
  }

  @override
  String customerFilterReason(String reason) {
    return 'Ended: $reason';
  }

  @override
  String customerFilterActive(String range) {
    return 'Active time: $range';
  }

  @override
  String get customerFilterClear => 'Remove filter';

  @override
  String customerDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count days', one: '1 day');
    return '$_temp0';
  }

  @override
  String customerMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count months', one: '1 month');
    return '$_temp0';
  }

  @override
  String get customersReasonsTitle => 'Why subscriptions ended';

  @override
  String get customersActiveTitle => 'Active time of customers';

  @override
  String get customerBucketUnder1 => '< 1 month';

  @override
  String get customerBucket1to3 => '1–3 months';

  @override
  String get customerBucket3to12 => '3–12 months';

  @override
  String get customerBucketOver12 => '> 12 months';

  @override
  String get customerWindow30 => '30 days';

  @override
  String get customerWindow90 => '90 days';

  @override
  String get customerWindow12m => '12 months';

  @override
  String get customerDetailTitle => 'Customer';

  @override
  String get customerIdLabel => 'Customer ID';

  @override
  String get customerCopyId => 'Copy customer ID';

  @override
  String get customerIdCopied => 'Customer ID copied';

  @override
  String get customerStatus => 'Status';

  @override
  String get customerActiveTime => 'Active time';

  @override
  String get customerRevenue => 'Revenue';

  @override
  String get customerRenewals => 'Renewals';

  @override
  String get customerSince => 'Customer since';

  @override
  String get customerEndsAt => 'Ends';

  @override
  String get customerCancelledAt => 'Cancelled on';

  @override
  String get customerTimeline => 'Timeline';

  @override
  String get customerSectionSubscription => 'Subscription';

  @override
  String get customerSectionUsage => 'Usage';

  @override
  String get customerLastOpened => 'Last opened';

  @override
  String get customerLastSeenCountry => 'Last seen in';

  @override
  String get customerStoreCountry => 'Country (store)';

  @override
  String get customerAppVersion => 'App version';

  @override
  String get customerUsageAsOf => 'Updated';

  @override
  String get customerUsageLoading => 'Loading';

  @override
  String get customerUsageFailed => 'Usage data could not be loaded';

  @override
  String timelineApp(String version) {
    return 'App $version';
  }

  @override
  String customerTimelinePaymentSemantics(String date, String event, String product, String amount) {
    return '$date: $event, $product, $amount';
  }

  @override
  String timelineStarted(String product) {
    return '$product started';
  }

  @override
  String timelineEnded(String product) {
    return '$product ended';
  }

  @override
  String timelineCancelled(String reason) {
    return 'Cancelled ($reason)';
  }

  @override
  String get timelineUncancelled => 'Cancellation withdrawn';

  @override
  String timelineExpired(String reason) {
    return 'Expired ($reason)';
  }

  @override
  String get timelineBillingIssue => 'Billing issue';

  @override
  String timelineProductChange(String from, String to) {
    return 'Switched from $from to $to';
  }

  @override
  String get timelinePaused => 'Paused';

  @override
  String get customerOpenDashboard => 'Open in RevenueCat';

  @override
  String get customerDashboardDemo => 'Not available in demo mode';

  @override
  String get customerDashboardFailed => 'Could not open the browser';

  @override
  String get txShowCustomer => 'Show customer';

  @override
  String customerRowSemantics(String id, String state, String product, String store, String time, String revenue) {
    return '$id, $state, $product, $store, active for $time, revenue $revenue';
  }

  @override
  String customerTileSemantics(String label, String count) {
    return '$label: $count customers';
  }

  @override
  String customerTimelineSemantics(String date, String event) {
    return '$date: $event';
  }

  @override
  String get rcAddProject => 'Add project';

  @override
  String get rcAddAnotherProject => 'Add another project';

  @override
  String get rcReplaceKey => 'Replace key';

  @override
  String get rcEnterKey => 'Enter key';

  @override
  String get rcKeyDeveloper => 'This is a developer key. RevenueWatch needs a secret API key (v2) for each project.';

  @override
  String get rcKeyOtherProject => 'This key belongs to a different project. Nothing was saved.';

  @override
  String get rcRemoveProject => 'Remove';

  @override
  String rcRemoveProjectTitle(String project) {
    return 'Remove $project?';
  }

  @override
  String get rcRemoveProjectBody =>
      'This project\'s key, icon, metrics, transactions and customers will be deleted from this device. Other projects stay unchanged.';

  @override
  String rcProjectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count projects', one: '1 project');
    return '$_temp0';
  }

  @override
  String get filterAllProjects => 'All projects';

  @override
  String get perProject => 'per project';

  @override
  String withoutProjects(String projects) {
    return 'without project $projects';
  }

  @override
  String staleProjects(String projects) {
    return 'Outdated: $projects';
  }

  @override
  String txProjectsPending(String projects) {
    return 'Still being checked: $projects';
  }

  @override
  String get filterNeedsProject => 'Store, country and product can only be filtered for a single project.';

  @override
  String approxValue(String value) {
    return 'approx. $value';
  }

  @override
  String get deltaUnchanged => 'unchanged';

  @override
  String get cmpSameTime => 'vs. last week, same time';

  @override
  String deltaApproxSemantics(String change, String comparison) {
    return '$change, approximate, $comparison';
  }

  @override
  String get todayApproxHint =>
      'The comparison for today is an approximation: it covers the same weekday last week up to the time of the value shown.';

  @override
  String get todayApproxAdHint =>
      'The AdMob comparison value is calculated pro rata by time of day, because AdMob does not provide hourly values.';

  @override
  String get overviewBasis => 'Revenue in the overview';

  @override
  String overviewBasisInfo(String basis) {
    return 'RevenueCat share: $basis';
  }

  @override
  String lastWeekUntil(String time) {
    return 'Last week until $time';
  }

  @override
  String get lastWeekFullDay => 'Last week, full day';

  @override
  String get comparisonValue => 'Comparison value';

  @override
  String get sectionFromIndex => 'From the transaction index';

  @override
  String get indexIncompleteHint => 'incomplete – the transaction history has not been fully checked yet';

  @override
  String get countNewPurchases => 'New purchases';

  @override
  String get countRenewals => 'Renewals';

  @override
  String get countOneTime => 'One-time purchases';

  @override
  String get countOther => 'Other purchases';

  @override
  String get countRefunded => 'Refunded';

  @override
  String get sectionTopProducts => 'Top products by revenue';

  @override
  String get sectionByProject => 'By project';

  @override
  String get sectionLatestPurchases => 'Latest purchases today';

  @override
  String get noPurchasesToday => 'No purchases yet today';
}

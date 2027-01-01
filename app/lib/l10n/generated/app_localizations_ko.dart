// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'RevenueWatch';

  @override
  String get tabRevenueCat => 'RevenueCat';

  @override
  String get tabAdMob => 'AdMob';

  @override
  String get tabTransactions => '거래';

  @override
  String get tabSettings => '설정';

  @override
  String get demoBadge => '데모';

  @override
  String get demoBanner => '데모 모드 – 합성 데이터';

  @override
  String notConnectedTitle(Object source) {
    return '$source 연결 안 됨';
  }

  @override
  String notConnectedBody(Object source) {
    return '$source을(를) 연결하면 여기에 수치가 표시됩니다.';
  }

  @override
  String get connect => '연결';

  @override
  String get retry => '다시 시도';

  @override
  String get cancel => '취소';

  @override
  String get save => '저장';

  @override
  String get delete => '삭제';

  @override
  String get close => '닫기';

  @override
  String get next => '다음';

  @override
  String get skip => '건너뛰기';

  @override
  String get done => '완료';

  @override
  String asOf(Object time) {
    return '$time 기준';
  }

  @override
  String get staleHint => '업데이트 실패 – 마지막으로 저장된 데이터를 표시합니다';

  @override
  String get never => '없음';

  @override
  String get loading => '불러오는 중 …';

  @override
  String get notAvailable => '사용할 수 없음';

  @override
  String get unknownValue => '알 수 없음';

  @override
  String get provisional => '잠정';

  @override
  String get incomplete => '불완전';

  @override
  String get noData => '이 기간의 데이터가 없습니다';

  @override
  String get periodLabel => '기간';

  @override
  String get resolutionLabel => '단위';

  @override
  String get periodCurrentMonth => '이번 달(어제까지)';

  @override
  String get periodLastMonth => '지난달';

  @override
  String get periodDays30 => '최근 30일';

  @override
  String get periodDays90 => '최근 90일';

  @override
  String periodMonths(int count) {
    return '최근 $count개월';
  }

  @override
  String get resolutionDay => '일';

  @override
  String get resolutionWeek => '주';

  @override
  String get resolutionMonth => '월';

  @override
  String dateRange(Object end, Object start) {
    return '$start – $end';
  }

  @override
  String get metricGross => '총수익';

  @override
  String get metricNet => '순수익(모델)';

  @override
  String get metricNewCustomers => '신규 고객';

  @override
  String get metricActiveCustomers => '활성 고객';

  @override
  String get metricMrr => '월간 반복 수익(MRR)';

  @override
  String get metricArr => '연간 반복 수익(ARR)';

  @override
  String get metricSubscriptions => '활성 유료 구독';

  @override
  String get metricChurn => '이탈률';

  @override
  String get metricArpu => '사용자당 수익';

  @override
  String get descGross => '환불 후 구독 및 구매 수익(보고 통화 기준, RevenueCat 보고값).';

  @override
  String get descNet => '추정치: 총액 ÷ (1 + 부가세) × (1 − 스토어 수수료), 저장된 비율 사용. 지급액이나 세무 조언이 아닙니다.';

  @override
  String get descNewCustomers => '코호트 날짜별로 새로 기록된 RevenueCat 고객. 설치 수가 아니며 유료 사용자만 포함하지도 않습니다.';

  @override
  String get descActiveCustomers => '구매와 관계없이 하루에 RevenueCat SDK 활동이 있는 고유 고객. 최근 28일(완료된 날)만 신뢰할 수 있게 제공됩니다.';

  @override
  String get descMrr =>
      '각 기간 말의 구독 반복 수익을 한 달 기준으로 환산한 값입니다. 연간 구독은 12분의 1로 계산됩니다. 일회성 구매는 포함되지 않습니다. 부가세와 스토어 수수료를 차감하기 전의 총액입니다. 잔액 값이므로 기간 간에 합산하지 않습니다.';

  @override
  String get descArr =>
      'MRR × 12: 현재 월간 반복 수익을 1년으로 환산한 값입니다. 단순 환산이며 예측이 아닙니다. 부가세와 스토어 수수료를 차감하기 전의 총액입니다. 잔액 값이므로 기간 간에 합산하지 않습니다.';

  @override
  String get descSubscriptions => '각 기간 말의 활성 유료 구독. 잔액 값이며, 해지된 구독도 이용 기간이 끝날 때까지 활성으로 집계됩니다.';

  @override
  String get descChurn => '유료 구독 순감소 ÷ 기간 시작 시 활성 구독 × 100. 일·주·월 단위의 RevenueCat 자체 비율이며, 일별 비율의 평균이 아닙니다.';

  @override
  String get descArpu => '신규 고객 코호트별 30일 ARPU: 신규 고객 1명당 0~30일차 수익. 아직 성숙하지 않은 코호트는 제외됩니다.';

  @override
  String get metricAdRevenue => '광고 수익';

  @override
  String get metricEcpm => 'eCPM';

  @override
  String get metricImpressions => '노출수';

  @override
  String get metricRequests => '광고 요청';

  @override
  String get metricMatchRate => '일치율';

  @override
  String get metricShowRate => '노출률';

  @override
  String get metricCtr => 'CTR';

  @override
  String get metricAndroidRevenue => 'Android 수익';

  @override
  String get metricIosRevenue => 'iOS 수익';

  @override
  String get descAdRevenue => '선택한 앱의 예상 AdMob 수익. 스토어 수수료나 부가세는 차감되지 않습니다.';

  @override
  String get descEcpm => '노출 1,000회당 수익, 기간 합계로 계산(노출수 가중).';

  @override
  String get descImpressions => '실제로 게재된 광고 노출수.';

  @override
  String get descRequests => '광고 요청 수.';

  @override
  String get descMatchRate => '일치된 요청 ÷ 광고 요청 × 100, 합계로 계산하며 비율의 평균이 아닙니다.';

  @override
  String get descShowRate => '노출수 ÷ 일치된 요청 × 100.';

  @override
  String get descCtr => '클릭수 ÷ 노출수 × 100.';

  @override
  String get descAndroidRevenue => '선택한 Android 앱의 예상 AdMob 수익.';

  @override
  String get descIosRevenue => '선택한 iOS 앱의 예상 AdMob 수익.';

  @override
  String get metricInfo => '이 지표 정보';

  @override
  String get window28 => '28일 기간';

  @override
  String excludedPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '불완전한 기간 $count개 제외');
    return '$_temp0';
  }

  @override
  String get chartError => '차트를 불러오지 못했습니다.';

  @override
  String chartSemantics(Object end, Object last, Object max, Object metric, Object min, Object start) {
    return '$metric, $start부터 $end까지. 최소 $min, 최대 $max, 최신 $last.';
  }

  @override
  String get exportCsv => 'CSV 내보내기';

  @override
  String netModelLabel(Object fee, Object vat) {
    return '모델 · 부가세 $vat% · 스토어 수수료 $fee%';
  }

  @override
  String get netModelDisclaimer => '추정치 – 지급액이나 세무 조언이 아닙니다.';

  @override
  String appsIncluded(Object selected, Object total) {
    return '앱 $total개 중 $selected개';
  }

  @override
  String get admobDelay => 'AdMob 데이터는 몇 시간 늦게 도착하며, 최근 날짜는 잠정치입니다.';

  @override
  String admobTimezone(Object tz) {
    return '보고 날짜 기준: $tz';
  }

  @override
  String backfillProgress(Object percent) {
    return '기록 불러오는 중 … $percent%';
  }

  @override
  String lastCompleteDay(Object date) {
    return '마지막 완료일: $date';
  }

  @override
  String currencyMismatch(Object currency) {
    return 'AdMob이 보고 통화 대신 $currency(으)로 금액을 전달했습니다.';
  }

  @override
  String get newAppsHint => 'AdMob 계정의 새 앱은 아직 포함되지 않았습니다.';

  @override
  String historyUnavailable(Object date) {
    return '$date 이전 데이터가 없습니다';
  }

  @override
  String get mixedBasisHint => '합계 = 확정된 구독 수익 + 예상 광고 수익. 기준이 혼합되어 있으며 지급액이 아닙니다.';

  @override
  String tzHint(Object tz) {
    return 'AdMob 날짜는 $tz, RevenueCat 날짜는 UTC';
  }

  @override
  String currencyDiffers(Object adCurrency, Object rcCurrency) {
    return 'AdMob 금액은 $adCurrency, 구독은 $rcCurrency이므로 합계를 계산하지 않습니다.';
  }

  @override
  String get basisGross => '총액';

  @override
  String get basisNet => '순수익 모델';

  @override
  String get firstLoad => '데이터를 처음 불러오는 중 …';

  @override
  String txCoverageComplete(Object time) {
    return '전체 확인 완료 · $time';
  }

  @override
  String get txCoveragePartial => '기록이 아직 모두 확인되지 않음 – 백그라운드에서 보완 중';

  @override
  String txScanProgress(Object count) {
    return '백그라운드에서 기록 보완 중 · 고객 $count명 확인됨';
  }

  @override
  String txScanProgressPayers(Object count) {
    return '백그라운드에서 기록 보완 중 · 유료 고객 $count명 확인됨';
  }

  @override
  String txPayersProgress(Object done, Object total) {
    return '유료 고객 업데이트 중 · $total명 중 $done명';
  }

  @override
  String get txTodayProgress => '오늘 구매를 불러오는 중';

  @override
  String get syncRunning => '동기화 중 …';

  @override
  String get filterToday => '오늘';

  @override
  String get filter7 => '7일';

  @override
  String get filter30 => '30일';

  @override
  String get filterAllStores => '모든 스토어';

  @override
  String get filterAllTypes => '모든 유형';

  @override
  String get filterAllCountries => '모든 국가';

  @override
  String get searchHint => '상품, 고객 또는 거래 ID';

  @override
  String dayHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '결제 $count건');
    return '$_temp0 · $sum';
  }

  @override
  String totalHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '결제 $count건');
    return '총 $_temp0 · $sum';
  }

  @override
  String otherCurrencyPlus(Object amount) {
    return '+ $amount';
  }

  @override
  String get noTransactions => '이 필터에 해당하는 거래가 없습니다';

  @override
  String get loadMore => '더 불러오기';

  @override
  String get eventRenewal => '갱신';

  @override
  String get eventInitial => '첫 구매';

  @override
  String get eventOneTime => '일회성 구매';

  @override
  String get eventChange => '상품 변경';

  @override
  String get eventRefund => '환불';

  @override
  String get eventUnknown => '알 수 없음';

  @override
  String get statusPaid => '결제됨';

  @override
  String get statusRefunded => '환불됨';

  @override
  String get statusUnknown => '상태 알 수 없음';

  @override
  String get storeApple => 'App Store';

  @override
  String get storeGoogle => 'Google Play';

  @override
  String get storeOther => '기타 스토어';

  @override
  String get txDetailTitle => '거래';

  @override
  String get txIdentifiers => '식별자';

  @override
  String get txId => '거래 ID';

  @override
  String get txCustomer => '고객(가명 처리)';

  @override
  String get txProduct => '상품';

  @override
  String get txSubscription => '구독 ID';

  @override
  String get txPurchasedAt => '구매 일시';

  @override
  String get txExpiresAt => '만료';

  @override
  String get txCountry => '국가';

  @override
  String get txComponents => '제공자 금액(원래 통화)';

  @override
  String get txGross => '총액';

  @override
  String get txTax => '세금';

  @override
  String get txCommission => '수수료';

  @override
  String get txProceeds => '수령액';

  @override
  String get txNetModel => '순수익 모델';

  @override
  String get txNetModelUnavailable => '보고 통화 금액에만 해당';

  @override
  String get txSubscriptionState => '구독(현재 상태)';

  @override
  String get txSubStatus => '상태';

  @override
  String get txAutoRenew => '자동 갱신';

  @override
  String get txAccess => '이용 권한 부여';

  @override
  String get yes => '예';

  @override
  String get no => '아니요';

  @override
  String txIndexAsOf(Object time) {
    return '$time 기준 인덱스';
  }

  @override
  String get settingsAbout => '정보';

  @override
  String get rcConnectTitle => 'RevenueCat 연결';

  @override
  String get rcKeyLabel => '비밀 API 키(v2)';

  @override
  String get rcGuide =>
      'RevenueCat에서 Project settings → API keys를 열고 Charts & metrics, Customer information, Audiences, Project configuration에 읽기 전용 액세스 권한이 있는 새 비밀 키(API v2)를 만드세요. 키는 기기의 보안 저장소에만 저장되며 api.revenuecat.com으로만 전송됩니다. 키 하나는 프로젝트 하나에만 속합니다. 추가할 프로젝트마다 별도의 키를 만드세요.';

  @override
  String get rcKeyEmpty => '키를 입력하세요.';

  @override
  String get rcKeyPublic => '공개 SDK 키입니다. RevenueWatch에는 비밀 API 키(v2)가 필요합니다.';

  @override
  String get rcKeyFormat => '비밀 API 키(v2)가 아닌 것 같습니다.';

  @override
  String get rcKeyInvalid => '키가 잘못되었거나 권한이 없습니다';

  @override
  String get rcNoProjects => '이 키로 액세스할 수 있는 프로젝트가 없습니다.';

  @override
  String get rcChooseProject => '프로젝트 선택';

  @override
  String get rcAudienceHint => '이 키에는 Audiences 읽기 권한이 없습니다. 거래는 그래도 보완되지만 Audiences 읽기 권한이 있으면 훨씬 빠릅니다.';

  @override
  String get txAudienceHint => 'RevenueCat 키에 Audiences 읽기 권한이 있으면 기록 보완이 훨씬 빨라집니다.';

  @override
  String get rcCheck => '키 확인';

  @override
  String get rcDisconnect => 'RevenueCat 연결 해제';

  @override
  String get rcDisconnectBody => '모든 프로젝트의 키가 삭제됩니다. 모든 프로젝트의 캐시된 RevenueCat 데이터와 거래 인덱스를 기록 데이터로 보관할까요?';

  @override
  String get disconnectKeep => '데이터 보관';

  @override
  String get disconnectDelete => '데이터 삭제';

  @override
  String get historicalBadge => '연결 해제됨 – 기록 데이터';

  @override
  String get rcReauth => '키가 잘못됨 – 다시 연결하세요';

  @override
  String get reconnect => '다시 연결';

  @override
  String get project => '프로젝트';

  @override
  String get apiKey => 'API 키';

  @override
  String get reportCurrency => '보고 통화';

  @override
  String get admobConnectTitle => 'AdMob 연결';

  @override
  String get admobConnectBody => 'Google로 로그인하고 AdMob 보고서에 대한 읽기 전용 액세스를 허용하세요. RevenueWatch에는 비밀번호를 입력하지 않습니다.';

  @override
  String get admobScopeDenied => '광고 수익을 표시하려면 AdMob 보고서 액세스 권한이 필요합니다.';

  @override
  String get admobNoAccount => '이 Google 계정에 연결된 AdMob 계정이 없습니다';

  @override
  String admobConfirm(Object currency, Object id, Object tz) {
    return '게시자 $id · $currency · $tz';
  }

  @override
  String get admobChooseApps => '포함할 앱';

  @override
  String get admobMinOneApp => '앱을 하나 이상 선택하세요';

  @override
  String get admobPermissionMissing => '권한 없음';

  @override
  String get admobReauth => 'AdMob 액세스 만료 – 다시 연결하세요';

  @override
  String admobAccountSwitch(Object id) {
    return '이 Google 계정은 다른 AdMob 계정($id)에 속합니다. 기존 AdMob 데이터를 바꿀까요?';
  }

  @override
  String get admobReplace => '데이터 바꾸기';

  @override
  String get admobLocalDisconnect => '기기에서 연결 해제됨 – Google에서의 권한 취소는 확인되지 않음';

  @override
  String get googlePermissions => 'Google 계정 권한 열기';

  @override
  String get admobDisconnect => 'AdMob 연결 해제';

  @override
  String get admobDisconnectBody => 'Google에서 액세스가 취소됩니다. 캐시된 AdMob 데이터를 기록 데이터로 보관할까요?';

  @override
  String get publisherId => '게시자 ID';

  @override
  String get currency => '통화';

  @override
  String get timezone => '시간대';

  @override
  String get lastFetch => '마지막 가져오기';

  @override
  String lastError(Object kind, Object time) {
    return '마지막 오류: $kind, $time';
  }

  @override
  String get statusConnected => '연결됨';

  @override
  String get statusNotConnected => '연결 안 됨';

  @override
  String get errAuth => '인증';

  @override
  String get errForbidden => '권한';

  @override
  String get errRateLimit => '일시적으로 요청이 너무 많음';

  @override
  String get errNetwork => '네트워크';

  @override
  String get errServer => '서버';

  @override
  String get errInvalid => '잘못된 응답';

  @override
  String get errUnknown => '알 수 없음';

  @override
  String get netModelTitle => '순수익 모델';

  @override
  String get vatLabel => '부가세(%)';

  @override
  String get feeLabel => '스토어 수수료(%)';

  @override
  String get invalidPercent => '0에서 100 사이의 값을 입력하세요';

  @override
  String get language => '언어';

  @override
  String get systemLanguage => '시스템 언어';

  @override
  String get backgroundRefresh => '백그라운드 새로고침';

  @override
  String get appLock => '앱 잠금';

  @override
  String get privacyPolicy => '개인정보처리방침';

  @override
  String get terms => '이용약관';

  @override
  String get deleteAll => '모든 로컬 데이터 삭제';

  @override
  String get deleteAllBody => '캐시된 데이터, 거래 인덱스, 동기화 상태 및 모든 액세스 키를 삭제합니다. Premium은 계속 유지됩니다.';

  @override
  String get demoStart => '데모 보기';

  @override
  String get demoEnd => '실제 데이터 연결';

  @override
  String get demoActive => '데모 모드가 활성화되어 있습니다';

  @override
  String get premium => 'Premium';

  @override
  String get removeAds => '광고 제거';

  @override
  String get rateApp => '앱 평가';

  @override
  String get sendFeedback => '피드백 보내기';

  @override
  String get adPrivacyOptions => '광고 개인정보 옵션';

  @override
  String get welcomeTitle => '앱 수익을 한눈에';

  @override
  String get welcomeBody => 'RevenueCat 구독과 AdMob 광고 수익을 함께, 읽기 전용으로, 오프라인에서도 확인하세요.';

  @override
  String get noBackend => '자체 서버가 없습니다 – 데이터는 기기에만 저장됩니다.';

  @override
  String get onboardingRcBody => '읽기 전용 비밀 키로 RevenueCat 프로젝트를 연결하세요.';

  @override
  String get onboardingAdBody => 'Google 로그인으로 AdMob 계정을 연결하세요.';

  @override
  String get onboardingNeedOne => '소스를 하나 이상 연결하거나 데모를 보세요.';

  @override
  String get premiumTitle => 'RevenueWatch Premium';

  @override
  String get premiumBody => '한 번 구매로 영구 사용. 모든 광고를 제거하고 개발을 지원합니다. 모든 기능은 계속 무료입니다.';

  @override
  String buy(Object price) {
    return '$price에 구매';
  }

  @override
  String get restorePurchases => '구매 복원';

  @override
  String get purchasePending => '구매 대기 중';

  @override
  String get purchaseThanks => '감사합니다! Premium이 활성화되었습니다.';

  @override
  String get nothingToRestore => '구매 내역이 없습니다';

  @override
  String get purchaseError => '구매를 완료할 수 없습니다. 나중에 다시 시도하세요.';

  @override
  String get premiumActive => 'Premium 활성 – 감사합니다!';

  @override
  String get priceUnavailable => '현재 가격을 확인할 수 없습니다';

  @override
  String get lockedTitle => 'RevenueWatch가 잠겨 있습니다';

  @override
  String get unlock => '잠금 해제';

  @override
  String get unlockReason => '수익을 보려면 잠금을 해제하세요';

  @override
  String get feedbackSubject => 'RevenueWatch 피드백';

  @override
  String get networkError => '서버에 연결할 수 없습니다. 다시 시도하세요.';

  @override
  String get showKey => '키 표시';

  @override
  String get hideKey => '키 숨기기';

  @override
  String get paste => '붙여넣기';

  @override
  String rcConnectedTo(String project) {
    return '$project에 연결됨';
  }

  @override
  String get confirm => '확인';

  @override
  String get admobSignIn => 'Google로 로그인';

  @override
  String get admobChooseAccount => 'AdMob 계정';

  @override
  String get admobNoApps => '이 AdMob 계정에 아직 앱이 없습니다.';

  @override
  String get admobAuthFailed => 'Google 로그인에 실패했습니다. 다시 시도하세요.';

  @override
  String get admobFirstReport => '첫 보고서를 불러오는 중 …';

  @override
  String get admobPermissionMissingBody =>
      'Google 로그인은 성공했지만 AdMob이 보고서 액세스를 거부했습니다. 이 Google 계정에 AdMob 계정 액세스 권한이 있는지 확인하세요.';

  @override
  String get admobSettingsTitle => 'AdMob';

  @override
  String get rcSettingsTitle => 'RevenueCat';

  @override
  String get includedApps => '포함된 앱';

  @override
  String get lastCompleteDayLabel => '마지막 완료일';

  @override
  String get newBadge => '새 앱';

  @override
  String get disconnected => '연결 해제됨';

  @override
  String get googleNotConfigured => '이 빌드에는 Google 로그인이 구성되어 있지 않습니다(클라이언트 ID 없음).';

  @override
  String get saved => '저장됨';

  @override
  String get filterCurrentMonth => '이번 달';

  @override
  String get txNotFound => '이 거래는 더 이상 인덱스에 없습니다.';

  @override
  String get txStore => '스토어';

  @override
  String get txType => '이벤트 유형';

  @override
  String get txPaymentStatus => '결제 상태';

  @override
  String get txAmount => '금액';

  @override
  String get txReportAmount => '보고 통화 금액';

  @override
  String get appearance => '화면 모드';

  @override
  String get appearanceSystem => '시스템';

  @override
  String get appearanceLight => '라이트';

  @override
  String get appearanceDark => '다크';

  @override
  String deltaUp(String value) {
    return '$value 증가';
  }

  @override
  String deltaDown(String value) {
    return '$value 감소';
  }

  @override
  String deltaFlat(String value) {
    return '변화 없음 ($value)';
  }

  @override
  String get deltaNoBase => '비교 값 없음';

  @override
  String splitSemantics(String rc, String ad) {
    return 'RevenueCat $rc, AdMob $ad';
  }

  @override
  String get comparisonUnavailable => '비교 불가';

  @override
  String get periodDays7 => '최근 7일';

  @override
  String get tabOverview => '개요';

  @override
  String metaUpdated(String time) {
    return '$time 업데이트됨';
  }

  @override
  String metaStale(String time) {
    return '오래됨 · $time 기준';
  }

  @override
  String metaOffline(String time) {
    return '오프라인 · $time 기준';
  }

  @override
  String get metaUpdating => '업데이트 중 …';

  @override
  String get cardToday => '오늘';

  @override
  String get cardYesterday => '어제';

  @override
  String get cardThisMonth => '이번 달';

  @override
  String get cardThisYear => '올해';

  @override
  String get cardLastYear => '지난해';

  @override
  String get cmpSameWeekday => '지난주 같은 요일 대비';

  @override
  String get cmpPrev7 => '이전 7일 대비';

  @override
  String get cmpPrevMonthSame => '지난달 같은 기간 대비';

  @override
  String get cmpPrevMonth => '전전월 대비';

  @override
  String get cmpPrevYearSame => '전년 동기 대비';

  @override
  String get cmpPrevYear => '전전년 대비';

  @override
  String get sectionPeriods => '기간';

  @override
  String todayAsOf(String time) {
    return '$time 기준';
  }

  @override
  String otherCurrencyPurchases(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '+ 다른 통화 구매 $count건');
    return '$_temp0';
  }

  @override
  String get overviewInfoTitle => '이 수치에 대해';

  @override
  String todayTzShort(String tz) {
    return 'AdMob 날짜: $tz';
  }

  @override
  String get kpiCurrent => '현재';

  @override
  String get kpiCurrentGross => '현재 · 총액';

  @override
  String kpiDataUntil(String date) {
    return '$date까지의 데이터';
  }

  @override
  String get windowLast28 => '최근 28일';

  @override
  String get windowArpu30 => '30일 ARPU';

  @override
  String get kpiLoadError => '불러올 수 없음';

  @override
  String get legendPeriod => '기간';

  @override
  String get previousPeriod => '이전 기간';

  @override
  String get statSum => '합계';

  @override
  String statAverage(String unit) {
    return '$unit당 평균';
  }

  @override
  String get statMax => '최대';

  @override
  String get statMin => '최소';

  @override
  String get statLast => '최근 값';

  @override
  String get basisLabel => '기준';

  @override
  String get filterLabel => '필터';

  @override
  String get compareLabel => '비교';

  @override
  String get filterAllProducts => '모든 상품';

  @override
  String filterChipValue(String name, String value) {
    return '$name: $value';
  }

  @override
  String relMinutes(int n) {
    return '$n분 전';
  }

  @override
  String relHours(int n) {
    return '$n시간 전';
  }

  @override
  String relDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n일 전');
    return '$_temp0';
  }

  @override
  String get txFilterStatus => '상태';

  @override
  String get filterAllStatuses => '모든 상태';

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
    return '$product, $amount, $status, $type, $store, 국가 $country, $time';
  }

  @override
  String get tabAnalysis => '분석';

  @override
  String adTodayProvisional(String tz) {
    return '잠정 · 계정 시간 $tz';
  }

  @override
  String get metricClicks => '클릭수';

  @override
  String get metricMatched => '일치하는 요청';

  @override
  String get metricCpc => 'CPC';

  @override
  String get sectionByApp => '앱별';

  @override
  String get filterApp => '앱';

  @override
  String get filterPlatform => '플랫폼';

  @override
  String get filterAll => '전체';

  @override
  String appShareSemantics(String app, String amount, String share) {
    return '$app: $amount, 수익의 $share';
  }

  @override
  String get settingsDataSources => '데이터 소스';

  @override
  String get settingsPresentation => '표시';

  @override
  String get settingsSecurity => '보안';

  @override
  String get settingsData => '데이터';

  @override
  String get customersOpen => '고객';

  @override
  String get customersTitle => '고객';

  @override
  String get customerStateActive => '활성';

  @override
  String get customerStateCancelled => '해지됨 – 아직 유효';

  @override
  String get customerStateBillingIssue => '결제 문제';

  @override
  String get customerStatePaused => '일시 중지';

  @override
  String get customerStateExpired => '만료됨';

  @override
  String get customerStateOneTime => '일회성 구매만';

  @override
  String get customerTrial => '체험';

  @override
  String get customerWithAccess => '이용 가능';

  @override
  String get customerWithoutAccess => '이용 불가';

  @override
  String get customerEndingSoon => '7일 내 종료';

  @override
  String get customerReasonVoluntary => '자발적';

  @override
  String get customerReasonBillingError => '결제 오류';

  @override
  String get customerReasonUnknown => '사유 알 수 없음';

  @override
  String customerExpiredReason(String reason) {
    return '만료됨 – $reason';
  }

  @override
  String customerUntil(String date) {
    return '$date까지';
  }

  @override
  String customersLoading(String done, String total) {
    return '고객 불러오는 중: $total명 중 $done명';
  }

  @override
  String get customersLoadingHint => '모든 유료 고객을 확인하면 수치가 표시됩니다.';

  @override
  String get customersEmpty => '이 필터에 맞는 고객이 없습니다.';

  @override
  String get customerFilterState => '상태';

  @override
  String get customerFilterAllStates => '모든 상태';

  @override
  String get customerSort => '정렬';

  @override
  String get customerSortRevenue => '매출';

  @override
  String get customerSortActiveTime => '활성 기간';

  @override
  String get customerSortLastPurchase => '최근 구매';

  @override
  String get customerSortEndsAt => '가까운 만료일';

  @override
  String get customerSearchHint => '고객 ID 검색';

  @override
  String customersCount(String count) {
    return '고객 $count명';
  }

  @override
  String customerFilterReason(String reason) {
    return '종료: $reason';
  }

  @override
  String customerFilterActive(String range) {
    return '활성 기간: $range';
  }

  @override
  String get customerFilterClear => '필터 제거';

  @override
  String customerDays(int count) {
    return '$count일';
  }

  @override
  String customerMonths(int count) {
    return '$count개월';
  }

  @override
  String get customersReasonsTitle => '구독 종료 사유';

  @override
  String get customersActiveTitle => '고객 활성 기간';

  @override
  String get customerBucketUnder1 => '1개월 미만';

  @override
  String get customerBucket1to3 => '1~3개월';

  @override
  String get customerBucket3to12 => '3~12개월';

  @override
  String get customerBucketOver12 => '12개월 초과';

  @override
  String get customerWindow30 => '30일';

  @override
  String get customerWindow90 => '90일';

  @override
  String get customerWindow12m => '12개월';

  @override
  String get customerDetailTitle => '고객';

  @override
  String get customerIdLabel => '고객 ID';

  @override
  String get customerCopyId => '고객 ID 복사';

  @override
  String get customerIdCopied => '고객 ID를 복사했습니다';

  @override
  String get customerStatus => '상태';

  @override
  String get customerActiveTime => '활성 기간';

  @override
  String get customerRevenue => '매출';

  @override
  String get customerRenewals => '갱신 횟수';

  @override
  String get customerSince => '고객 시작일';

  @override
  String get customerEndsAt => '종료';

  @override
  String get customerCancelledAt => '해지일';

  @override
  String get customerTimeline => '타임라인';

  @override
  String get customerSectionSubscription => '구독';

  @override
  String get customerSectionUsage => '사용 현황';

  @override
  String get customerLastOpened => '마지막 실행';

  @override
  String get customerLastSeenCountry => '마지막 확인 국가';

  @override
  String get customerStoreCountry => '국가(스토어)';

  @override
  String get customerAppVersion => '앱 버전';

  @override
  String get customerUsageAsOf => '업데이트 시각';

  @override
  String get customerUsageLoading => '불러오는 중';

  @override
  String get customerUsageFailed => '사용 현황을 불러올 수 없습니다';

  @override
  String timelineApp(String version) {
    return '앱 $version';
  }

  @override
  String customerTimelinePaymentSemantics(String date, String event, String product, String amount) {
    return '$date: $event, $product, $amount';
  }

  @override
  String timelineStarted(String product) {
    return '$product 시작';
  }

  @override
  String timelineEnded(String product) {
    return '$product 종료';
  }

  @override
  String timelineCancelled(String reason) {
    return '해지($reason)';
  }

  @override
  String get timelineUncancelled => '해지 철회';

  @override
  String timelineExpired(String reason) {
    return '만료($reason)';
  }

  @override
  String get timelineBillingIssue => '결제 문제';

  @override
  String timelineProductChange(String from, String to) {
    return '$from에서 $to(으)로 변경';
  }

  @override
  String get timelinePaused => '일시 중지';

  @override
  String get customerOpenDashboard => 'RevenueCat에서 열기';

  @override
  String get customerDashboardDemo => '데모 모드에서는 사용할 수 없습니다';

  @override
  String get customerDashboardFailed => '브라우저를 열 수 없습니다';

  @override
  String get txShowCustomer => '고객 보기';

  @override
  String customerRowSemantics(String id, String state, String product, String store, String time, String revenue) {
    return '$id, $state, $product, $store, 활성 $time, 매출 $revenue';
  }

  @override
  String customerTileSemantics(String label, String count) {
    return '$label: $count명';
  }

  @override
  String customerTimelineSemantics(String date, String event) {
    return '$date: $event';
  }

  @override
  String get rcAddProject => '프로젝트 추가';

  @override
  String get rcAddAnotherProject => '다른 프로젝트 추가';

  @override
  String get rcReplaceKey => '키 교체';

  @override
  String get rcEnterKey => '키 입력';

  @override
  String get rcKeyDeveloper => '개발자 키입니다. RevenueWatch에는 프로젝트마다 비밀 API 키(v2)가 필요합니다.';

  @override
  String get rcKeyOtherProject => '이 키는 다른 프로젝트의 키입니다. 아무것도 저장되지 않았습니다.';

  @override
  String get rcRemoveProject => '제거';

  @override
  String rcRemoveProjectTitle(String project) {
    return '$project을(를) 제거할까요?';
  }

  @override
  String get rcRemoveProjectBody => '이 프로젝트의 키, 아이콘, 지표, 거래, 고객이 이 기기에서 삭제됩니다. 다른 프로젝트는 그대로 유지됩니다.';

  @override
  String rcProjectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '프로젝트 $count개');
    return '$_temp0';
  }

  @override
  String get filterAllProjects => '모든 프로젝트';

  @override
  String get perProject => '프로젝트별';

  @override
  String withoutProjects(String projects) {
    return '프로젝트 $projects 제외';
  }

  @override
  String staleProjects(String projects) {
    return '오래됨: $projects';
  }

  @override
  String txProjectsPending(String projects) {
    return '아직 확인 중: $projects';
  }

  @override
  String get filterNeedsProject => '스토어, 국가, 상품은 단일 프로젝트에서만 필터링할 수 있습니다.';

  @override
  String approxValue(String value) {
    return '약 $value';
  }

  @override
  String get deltaUnchanged => '변동 없음';

  @override
  String get cmpSameTime => '지난주 같은 시각 대비';

  @override
  String deltaApproxSemantics(String change, String comparison) {
    return '$change, 근사치, $comparison';
  }

  @override
  String get todayApproxHint => '오늘의 비교는 근사치입니다. 지난주 같은 요일의, 표시된 값의 시각까지를 기준으로 합니다.';

  @override
  String get todayApproxAdHint => 'AdMob은 시간별 값을 제공하지 않으므로 AdMob 비교값은 시각에 비례해 계산됩니다.';

  @override
  String get overviewBasis => '개요의 수익';

  @override
  String overviewBasisInfo(String basis) {
    return 'RevenueCat 부분: $basis';
  }

  @override
  String lastWeekUntil(String time) {
    return '지난주 $time까지';
  }

  @override
  String get lastWeekFullDay => '지난주, 하루 전체';

  @override
  String get comparisonValue => '비교값';

  @override
  String get sectionFromIndex => '거래 인덱스 기준';

  @override
  String get indexIncompleteHint => '불완전 – 거래 내역이 아직 모두 확인되지 않았습니다';

  @override
  String get countNewPurchases => '신규 구매';

  @override
  String get countRenewals => '갱신';

  @override
  String get countOneTime => '일회성 구매';

  @override
  String get countOther => '기타 구매';

  @override
  String get countRefunded => '환불됨';

  @override
  String get sectionTopProducts => '수익 상위 제품';

  @override
  String get sectionByProject => '프로젝트별';

  @override
  String get sectionLatestPurchases => '오늘의 최근 구매';

  @override
  String get noPurchasesToday => '오늘은 아직 구매가 없습니다';
}

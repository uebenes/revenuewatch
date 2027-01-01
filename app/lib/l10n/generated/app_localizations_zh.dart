// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'RevenueWatch';

  @override
  String get tabRevenueCat => 'RevenueCat';

  @override
  String get tabAdMob => 'AdMob';

  @override
  String get tabTransactions => '交易';

  @override
  String get tabSettings => '设置';

  @override
  String get demoBadge => '演示';

  @override
  String get demoBanner => '演示模式 – 合成数据';

  @override
  String notConnectedTitle(Object source) {
    return '未连接 $source';
  }

  @override
  String notConnectedBody(Object source) {
    return '连接 $source 后即可在此查看数据。';
  }

  @override
  String get connect => '连接';

  @override
  String get retry => '重试';

  @override
  String get cancel => '取消';

  @override
  String get save => '保存';

  @override
  String get delete => '删除';

  @override
  String get close => '关闭';

  @override
  String get next => '下一步';

  @override
  String get skip => '跳过';

  @override
  String get done => '完成';

  @override
  String asOf(Object time) {
    return '截至 $time';
  }

  @override
  String get staleHint => '更新失败 – 正在显示上次保存的数据';

  @override
  String get never => '从未';

  @override
  String get loading => '正在加载 …';

  @override
  String get notAvailable => '不可用';

  @override
  String get unknownValue => '未知';

  @override
  String get provisional => '暂定';

  @override
  String get incomplete => '不完整';

  @override
  String get noData => '该时段没有数据';

  @override
  String get periodLabel => '时段';

  @override
  String get resolutionLabel => '粒度';

  @override
  String get periodCurrentMonth => '本月（截至昨天）';

  @override
  String get periodLastMonth => '上个月';

  @override
  String get periodDays30 => '最近 30 天';

  @override
  String get periodDays90 => '最近 90 天';

  @override
  String periodMonths(int count) {
    return '最近 $count 个月';
  }

  @override
  String get resolutionDay => '日';

  @override
  String get resolutionWeek => '周';

  @override
  String get resolutionMonth => '月';

  @override
  String dateRange(Object end, Object start) {
    return '$start – $end';
  }

  @override
  String get metricGross => '总收入';

  @override
  String get metricNet => '净额（模型）';

  @override
  String get metricNewCustomers => '新客户';

  @override
  String get metricActiveCustomers => '活跃客户';

  @override
  String get metricMrr => '月度经常性收入（MRR）';

  @override
  String get metricArr => '年度经常性收入（ARR）';

  @override
  String get metricSubscriptions => '有效付费订阅';

  @override
  String get metricChurn => '流失率';

  @override
  String get metricArpu => '每用户收入';

  @override
  String get descGross => '扣除退款后的订阅和购买收入（报告货币），以 RevenueCat 报告为准。';

  @override
  String get descNet => '估算：总额 ÷ (1 + 增值税) × (1 − 商店佣金)，使用您保存的百分比。并非实际到账金额，也不构成税务建议。';

  @override
  String get descNewCustomers => '按同期群日期新记录的 RevenueCat 客户。不是安装量，也不仅限于付费用户。';

  @override
  String get descActiveCustomers => '每天有 RevenueCat SDK 活动的唯一客户，与是否购买无关。仅最近 28 个完整日的数据可靠。';

  @override
  String get descMrr => '每个时段末的订阅经常性收入，折算为一个月：年度订阅按十二分之一计算。不含一次性购买。为扣除增值税和商店佣金之前的总额。属于存量值 – 不会跨时段累加。';

  @override
  String get descArr => 'MRR × 12：将当前月度经常性收入折算为一年。仅为折算，并非预测。为扣除增值税和商店佣金之前的总额。属于存量值 – 不会跨时段累加。';

  @override
  String get descSubscriptions => '每个时段末的有效付费订阅。属于存量值；已取消的订阅在访问结束前仍计为有效。';

  @override
  String get descChurn => '付费订阅净流失 ÷ 时段开始时的有效订阅 × 100。RevenueCat 按日、周或月计算的原生比率 – 绝非日比率的平均值。';

  @override
  String get descArpu => '按新客户同期群计算的 30 天 ARPU：每位新客户第 0–30 天的收入。未成熟的同期群不计入。';

  @override
  String get metricAdRevenue => '广告收入';

  @override
  String get metricEcpm => 'eCPM';

  @override
  String get metricImpressions => '展示次数';

  @override
  String get metricRequests => '广告请求';

  @override
  String get metricMatchRate => '匹配率';

  @override
  String get metricShowRate => '展示率';

  @override
  String get metricCtr => '点击率';

  @override
  String get metricAndroidRevenue => 'Android 收入';

  @override
  String get metricIosRevenue => 'iOS 收入';

  @override
  String get descAdRevenue => '所选应用的 AdMob 预估收入。未扣除商店佣金或增值税。';

  @override
  String get descEcpm => '每千次展示收入，按时段总计计算（按展示次数加权）。';

  @override
  String get descImpressions => '实际投放的广告展示次数。';

  @override
  String get descRequests => '广告请求数量。';

  @override
  String get descMatchRate => '匹配的请求 ÷ 广告请求 × 100，按总计计算 – 绝非比率的平均值。';

  @override
  String get descShowRate => '展示次数 ÷ 匹配的请求 × 100。';

  @override
  String get descCtr => '点击次数 ÷ 展示次数 × 100。';

  @override
  String get descAndroidRevenue => '所选 Android 应用的 AdMob 预估收入。';

  @override
  String get descIosRevenue => '所选 iOS 应用的 AdMob 预估收入。';

  @override
  String get metricInfo => '关于此指标';

  @override
  String get window28 => '28 天窗口';

  @override
  String excludedPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '已排除 $count 个不完整时段');
    return '$_temp0';
  }

  @override
  String get chartError => '无法加载图表。';

  @override
  String chartSemantics(Object end, Object last, Object max, Object metric, Object min, Object start) {
    return '$metric，$start 至 $end。最小值 $min，最大值 $max，最新值 $last。';
  }

  @override
  String get exportCsv => '导出 CSV';

  @override
  String netModelLabel(Object fee, Object vat) {
    return '模型 · 增值税 $vat% · 商店佣金 $fee%';
  }

  @override
  String get netModelDisclaimer => '估算值 – 并非实际到账金额，也不构成税务建议。';

  @override
  String appsIncluded(Object selected, Object total) {
    return '$total 个应用中的 $selected 个';
  }

  @override
  String get admobDelay => 'AdMob 数据会延迟几个小时到达；最近几天的数据为暂定值。';

  @override
  String admobTimezone(Object tz) {
    return '报告日期按 $tz';
  }

  @override
  String backfillProgress(Object percent) {
    return '正在加载历史数据 … $percent%';
  }

  @override
  String lastCompleteDay(Object date) {
    return '最后完整日：$date';
  }

  @override
  String currencyMismatch(Object currency) {
    return 'AdMob 返回的金额为 $currency，而非报告货币。';
  }

  @override
  String get newAppsHint => '您 AdMob 账号中的新应用尚未包含在内。';

  @override
  String historyUnavailable(Object date) {
    return '$date 之前没有数据';
  }

  @override
  String get mixedBasisHint => '总计 = 已入账的订阅收入 + 预估广告收入。口径不同，并非实际到账金额。';

  @override
  String tzHint(Object tz) {
    return 'AdMob 日期按 $tz，RevenueCat 日期按 UTC';
  }

  @override
  String currencyDiffers(Object adCurrency, Object rcCurrency) {
    return 'AdMob 金额为 $adCurrency，订阅为 $rcCurrency – 不计算总计。';
  }

  @override
  String get basisGross => '总额';

  @override
  String get basisNet => '净额模型';

  @override
  String get firstLoad => '正在首次加载您的数据 …';

  @override
  String txCoverageComplete(Object time) {
    return '已全部核对 · $time';
  }

  @override
  String get txCoveragePartial => '历史记录尚未全部核对 – 正在后台补全';

  @override
  String txScanProgress(Object count) {
    return '正在后台补全历史记录 · 已核对 $count 位客户';
  }

  @override
  String txScanProgressPayers(Object count) {
    return '正在后台补全历史记录 · 已核对 $count 位付费客户';
  }

  @override
  String txPayersProgress(Object done, Object total) {
    return '正在更新付费客户 · $done/$total';
  }

  @override
  String get txTodayProgress => '正在加载今天的购买';

  @override
  String get syncRunning => '正在同步 …';

  @override
  String get filterToday => '今天';

  @override
  String get filter7 => '7 天';

  @override
  String get filter30 => '30 天';

  @override
  String get filterAllStores => '所有商店';

  @override
  String get filterAllTypes => '所有类型';

  @override
  String get filterAllCountries => '所有国家/地区';

  @override
  String get searchHint => '产品、客户或交易 ID';

  @override
  String dayHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 笔付款');
    return '$_temp0 · $sum';
  }

  @override
  String totalHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 笔付款');
    return '共 $_temp0 · $sum';
  }

  @override
  String otherCurrencyPlus(Object amount) {
    return '+ $amount';
  }

  @override
  String get noTransactions => '此筛选条件下没有交易';

  @override
  String get loadMore => '加载更多';

  @override
  String get eventRenewal => '续订';

  @override
  String get eventInitial => '首次购买';

  @override
  String get eventOneTime => '一次性购买';

  @override
  String get eventChange => '产品变更';

  @override
  String get eventRefund => '退款';

  @override
  String get eventUnknown => '未知';

  @override
  String get statusPaid => '已付款';

  @override
  String get statusRefunded => '已退款';

  @override
  String get statusUnknown => '状态未知';

  @override
  String get storeApple => 'App Store';

  @override
  String get storeGoogle => 'Google Play';

  @override
  String get storeOther => '其他商店';

  @override
  String get txDetailTitle => '交易';

  @override
  String get txIdentifiers => '标识符';

  @override
  String get txId => '交易 ID';

  @override
  String get txCustomer => '客户（已假名化）';

  @override
  String get txProduct => '产品';

  @override
  String get txSubscription => '订阅 ID';

  @override
  String get txPurchasedAt => '购买时间';

  @override
  String get txExpiresAt => '到期时间';

  @override
  String get txCountry => '国家/地区';

  @override
  String get txComponents => '提供方金额（原始货币）';

  @override
  String get txGross => '总额';

  @override
  String get txTax => '税费';

  @override
  String get txCommission => '佣金';

  @override
  String get txProceeds => '收益';

  @override
  String get txNetModel => '净额模型';

  @override
  String get txNetModelUnavailable => '仅适用于报告货币金额';

  @override
  String get txSubscriptionState => '订阅（当前状态）';

  @override
  String get txSubStatus => '状态';

  @override
  String get txAutoRenew => '自动续订';

  @override
  String get txAccess => '授予访问权限';

  @override
  String get yes => '是';

  @override
  String get no => '否';

  @override
  String txIndexAsOf(Object time) {
    return '索引截至 $time';
  }

  @override
  String get settingsAbout => '关于';

  @override
  String get rcConnectTitle => '连接 RevenueCat';

  @override
  String get rcKeyLabel => '密钥 API 密钥（v2）';

  @override
  String get rcGuide =>
      '在 RevenueCat 中打开 Project settings → API keys，创建一个新的密钥（API v2），并授予对 Charts & metrics、Customer information、Audiences 和 Project configuration 的只读访问权限。密钥仅保存在设备的安全存储中，且只发送到 api.revenuecat.com。每个密钥只属于一个项目：请为每个其他项目分别创建密钥。';

  @override
  String get rcKeyEmpty => '请输入密钥。';

  @override
  String get rcKeyPublic => '这是公开的 SDK 密钥。RevenueWatch 需要密钥 API 密钥（v2）。';

  @override
  String get rcKeyFormat => '这看起来不像密钥 API 密钥（v2）。';

  @override
  String get rcKeyInvalid => '密钥无效或没有权限';

  @override
  String get rcNoProjects => '此密钥无法访问任何项目。';

  @override
  String get rcChooseProject => '选择项目';

  @override
  String get rcAudienceHint => '此密钥缺少 Audiences 的读取权限。交易仍会补全，但拥有 Audiences 读取权限时会快得多。';

  @override
  String get txAudienceHint => '如果 RevenueCat 密钥拥有 Audiences 读取权限，历史记录的补全会快得多。';

  @override
  String get rcCheck => '检查密钥';

  @override
  String get rcDisconnect => '断开 RevenueCat';

  @override
  String get rcDisconnectBody => '所有项目的密钥都将被删除。是否将所有项目缓存的 RevenueCat 数据和交易索引保留为历史数据？';

  @override
  String get disconnectKeep => '保留数据';

  @override
  String get disconnectDelete => '删除数据';

  @override
  String get historicalBadge => '已断开 – 历史数据';

  @override
  String get rcReauth => '密钥无效 – 请重新连接';

  @override
  String get reconnect => '重新连接';

  @override
  String get project => '项目';

  @override
  String get apiKey => 'API 密钥';

  @override
  String get reportCurrency => '报告货币';

  @override
  String get admobConnectTitle => '连接 AdMob';

  @override
  String get admobConnectBody => '使用 Google 登录并允许以只读方式访问 AdMob 报告。无需在 RevenueWatch 中输入密码。';

  @override
  String get admobScopeDenied => '需要访问 AdMob 报告才能显示您的广告收入。';

  @override
  String get admobNoAccount => '未找到此 Google 账号对应的 AdMob 账号';

  @override
  String admobConfirm(Object currency, Object id, Object tz) {
    return '发布商 $id · $currency · $tz';
  }

  @override
  String get admobChooseApps => '要包含的应用';

  @override
  String get admobMinOneApp => '请至少选择一个应用';

  @override
  String get admobPermissionMissing => '缺少权限';

  @override
  String get admobReauth => 'AdMob 访问已过期 – 请重新连接';

  @override
  String admobAccountSwitch(Object id) {
    return '此 Google 账号属于另一个 AdMob 账号（$id）。是否替换现有 AdMob 数据？';
  }

  @override
  String get admobReplace => '替换数据';

  @override
  String get admobLocalDisconnect => '已在本地断开 – 未确认已在 Google 撤销授权';

  @override
  String get googlePermissions => '打开 Google 账号权限';

  @override
  String get admobDisconnect => '断开 AdMob';

  @override
  String get admobDisconnectBody => '将在 Google 撤销访问权限。是否将缓存的 AdMob 数据保留为历史数据？';

  @override
  String get publisherId => '发布商 ID';

  @override
  String get currency => '货币';

  @override
  String get timezone => '时区';

  @override
  String get lastFetch => '上次获取';

  @override
  String lastError(Object kind, Object time) {
    return '上次错误：$kind，$time';
  }

  @override
  String get statusConnected => '已连接';

  @override
  String get statusNotConnected => '未连接';

  @override
  String get errAuth => '授权';

  @override
  String get errForbidden => '权限';

  @override
  String get errRateLimit => '暂时请求过多';

  @override
  String get errNetwork => '网络';

  @override
  String get errServer => '服务器';

  @override
  String get errInvalid => '无效响应';

  @override
  String get errUnknown => '未知';

  @override
  String get netModelTitle => '净额模型';

  @override
  String get vatLabel => '增值税（%）';

  @override
  String get feeLabel => '商店佣金（%）';

  @override
  String get invalidPercent => '请输入 0 到 100 之间的值';

  @override
  String get language => '语言';

  @override
  String get systemLanguage => '系统语言';

  @override
  String get backgroundRefresh => '后台刷新';

  @override
  String get appLock => '应用锁';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get terms => '使用条款';

  @override
  String get deleteAll => '删除所有本地数据';

  @override
  String get deleteAllBody => '删除缓存数据、交易索引、同步状态和所有访问密钥。Premium 保持有效。';

  @override
  String get demoStart => '查看演示';

  @override
  String get demoEnd => '连接真实数据';

  @override
  String get demoActive => '演示模式已开启';

  @override
  String get premium => 'Premium';

  @override
  String get removeAds => '移除广告';

  @override
  String get rateApp => '评价应用';

  @override
  String get sendFeedback => '发送反馈';

  @override
  String get adPrivacyOptions => '广告隐私选项';

  @override
  String get welcomeTitle => '一眼掌握所有应用收入';

  @override
  String get welcomeBody => 'RevenueCat 订阅与 AdMob 广告收入合并展示，只读且可离线使用。';

  @override
  String get noBackend => '没有自建服务器 – 您的数据仅保存在设备上。';

  @override
  String get onboardingRcBody => '使用只读密钥连接您的 RevenueCat 项目。';

  @override
  String get onboardingAdBody => '通过 Google 登录连接您的 AdMob 账号。';

  @override
  String get onboardingNeedOne => '请至少连接一个数据源，或查看演示。';

  @override
  String get premiumTitle => 'RevenueWatch Premium';

  @override
  String get premiumBody => '一次购买，永久有效。移除所有广告并支持后续开发。所有功能仍然免费。';

  @override
  String buy(Object price) {
    return '以 $price 购买';
  }

  @override
  String get restorePurchases => '恢复购买';

  @override
  String get purchasePending => '购买处理中';

  @override
  String get purchaseThanks => '谢谢！Premium 已开启。';

  @override
  String get nothingToRestore => '未找到购买记录';

  @override
  String get purchaseError => '无法完成购买，请稍后重试。';

  @override
  String get premiumActive => 'Premium 已开启 – 谢谢！';

  @override
  String get priceUnavailable => '暂时无法获取价格';

  @override
  String get lockedTitle => 'RevenueWatch 已锁定';

  @override
  String get unlock => '解锁';

  @override
  String get unlockReason => '解锁以查看您的收入';

  @override
  String get feedbackSubject => 'RevenueWatch 反馈';

  @override
  String get networkError => '无法连接到服务器，请重试。';

  @override
  String get showKey => '显示密钥';

  @override
  String get hideKey => '隐藏密钥';

  @override
  String get paste => '粘贴';

  @override
  String rcConnectedTo(String project) {
    return '已连接到 $project';
  }

  @override
  String get confirm => '确认';

  @override
  String get admobSignIn => '使用 Google 登录';

  @override
  String get admobChooseAccount => 'AdMob 账号';

  @override
  String get admobNoApps => '此 AdMob 账号中还没有应用。';

  @override
  String get admobAuthFailed => 'Google 登录失败，请重试。';

  @override
  String get admobFirstReport => '正在加载第一份报告 …';

  @override
  String get admobPermissionMissingBody => 'Google 登录成功，但 AdMob 拒绝访问报告。请检查此 Google 账号是否有权访问该 AdMob 账号。';

  @override
  String get admobSettingsTitle => 'AdMob';

  @override
  String get rcSettingsTitle => 'RevenueCat';

  @override
  String get includedApps => '包含的应用';

  @override
  String get lastCompleteDayLabel => '最后完整日';

  @override
  String get newBadge => '新';

  @override
  String get disconnected => '已断开';

  @override
  String get googleNotConfigured => '此版本未配置 Google 登录（缺少客户端 ID）。';

  @override
  String get saved => '已保存';

  @override
  String get filterCurrentMonth => '本月';

  @override
  String get txNotFound => '此交易已不在索引中。';

  @override
  String get txStore => '商店';

  @override
  String get txType => '事件类型';

  @override
  String get txPaymentStatus => '付款状态';

  @override
  String get txAmount => '金额';

  @override
  String get txReportAmount => '报告货币金额';

  @override
  String get appearance => '外观';

  @override
  String get appearanceSystem => '跟随系统';

  @override
  String get appearanceLight => '浅色';

  @override
  String get appearanceDark => '深色';

  @override
  String deltaUp(String value) {
    return '增加 $value';
  }

  @override
  String deltaDown(String value) {
    return '减少 $value';
  }

  @override
  String deltaFlat(String value) {
    return '无变化（$value）';
  }

  @override
  String get deltaNoBase => '无对比值';

  @override
  String splitSemantics(String rc, String ad) {
    return 'RevenueCat $rc，AdMob $ad';
  }

  @override
  String get comparisonUnavailable => '无法对比';

  @override
  String get periodDays7 => '最近 7 天';

  @override
  String get tabOverview => '概览';

  @override
  String metaUpdated(String time) {
    return '$time 已更新';
  }

  @override
  String metaStale(String time) {
    return '已过时 · 截至 $time';
  }

  @override
  String metaOffline(String time) {
    return '离线 · 截至 $time';
  }

  @override
  String get metaUpdating => '正在更新 …';

  @override
  String get cardToday => '今天';

  @override
  String get cardYesterday => '昨天';

  @override
  String get cardThisMonth => '本月';

  @override
  String get cardThisYear => '今年';

  @override
  String get cardLastYear => '去年';

  @override
  String get cmpSameWeekday => '较上周同日';

  @override
  String get cmpPrev7 => '较前7天';

  @override
  String get cmpPrevMonthSame => '较上月同期';

  @override
  String get cmpPrevMonth => '较前一个月';

  @override
  String get cmpPrevYearSame => '较去年同期';

  @override
  String get cmpPrevYear => '较前一年';

  @override
  String get sectionPeriods => '时间段';

  @override
  String todayAsOf(String time) {
    return '截至 $time';
  }

  @override
  String otherCurrencyPurchases(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '+ 其他货币购买 $count 笔');
    return '$_temp0';
  }

  @override
  String get overviewInfoTitle => '关于这些数字';

  @override
  String todayTzShort(String tz) {
    return 'AdMob 日期：$tz';
  }

  @override
  String get kpiCurrent => '当前';

  @override
  String get kpiCurrentGross => '当前 · 总额';

  @override
  String kpiDataUntil(String date) {
    return '数据截至 $date';
  }

  @override
  String get windowLast28 => '最近 28 天';

  @override
  String get windowArpu30 => '30 天 ARPU';

  @override
  String get kpiLoadError => '无法加载';

  @override
  String get legendPeriod => '时间段';

  @override
  String get previousPeriod => '上一时间段';

  @override
  String get statSum => '合计';

  @override
  String statAverage(String unit) {
    return '每$unit平均';
  }

  @override
  String get statMax => '最大值';

  @override
  String get statMin => '最小值';

  @override
  String get statLast => '最新值';

  @override
  String get basisLabel => '口径';

  @override
  String get filterLabel => '筛选';

  @override
  String get compareLabel => '对比';

  @override
  String get filterAllProducts => '所有产品';

  @override
  String filterChipValue(String name, String value) {
    return '$name：$value';
  }

  @override
  String relMinutes(int n) {
    return '$n 分钟前';
  }

  @override
  String relHours(int n) {
    return '$n 小时前';
  }

  @override
  String relDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n 天前');
    return '$_temp0';
  }

  @override
  String get txFilterStatus => '状态';

  @override
  String get filterAllStatuses => '所有状态';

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
    return '$product，$amount，$status，$type，$store，国家 $country，$time';
  }

  @override
  String get tabAnalysis => '分析';

  @override
  String adTodayProvisional(String tz) {
    return '暂定 · 账户时间 $tz';
  }

  @override
  String get metricClicks => '点击次数';

  @override
  String get metricMatched => '匹配的请求';

  @override
  String get metricCpc => 'CPC';

  @override
  String get sectionByApp => '按应用';

  @override
  String get filterApp => '应用';

  @override
  String get filterPlatform => '平台';

  @override
  String get filterAll => '全部';

  @override
  String appShareSemantics(String app, String amount, String share) {
    return '$app：$amount，占收入 $share';
  }

  @override
  String get settingsDataSources => '数据源';

  @override
  String get settingsPresentation => '显示';

  @override
  String get settingsSecurity => '安全';

  @override
  String get settingsData => '数据';

  @override
  String get customersOpen => '客户';

  @override
  String get customersTitle => '客户';

  @override
  String get customerStateActive => '活跃';

  @override
  String get customerStateCancelled => '已取消 – 仍有效';

  @override
  String get customerStateBillingIssue => '付款问题';

  @override
  String get customerStatePaused => '已暂停';

  @override
  String get customerStateExpired => '已过期';

  @override
  String get customerStateOneTime => '仅一次性购买';

  @override
  String get customerTrial => '试用';

  @override
  String get customerWithAccess => '可访问';

  @override
  String get customerWithoutAccess => '无访问';

  @override
  String get customerEndingSoon => '7 天内结束';

  @override
  String get customerReasonVoluntary => '主动';

  @override
  String get customerReasonBillingError => '付款失败';

  @override
  String get customerReasonUnknown => '原因未知';

  @override
  String customerExpiredReason(String reason) {
    return '已过期 – $reason';
  }

  @override
  String customerUntil(String date) {
    return '至 $date';
  }

  @override
  String customersLoading(String done, String total) {
    return '正在加载客户：$done / $total';
  }

  @override
  String get customersLoadingHint => '检查完所有付费客户后将显示数字。';

  @override
  String get customersEmpty => '没有符合这些筛选条件的客户。';

  @override
  String get customerFilterState => '状态';

  @override
  String get customerFilterAllStates => '全部状态';

  @override
  String get customerSort => '排序';

  @override
  String get customerSortRevenue => '收入';

  @override
  String get customerSortActiveTime => '活跃时长';

  @override
  String get customerSortLastPurchase => '最近购买';

  @override
  String get customerSortEndsAt => '最近到期';

  @override
  String get customerSearchHint => '搜索客户 ID';

  @override
  String customersCount(String count) {
    return '$count 位客户';
  }

  @override
  String customerFilterReason(String reason) {
    return '已结束：$reason';
  }

  @override
  String customerFilterActive(String range) {
    return '活跃时长：$range';
  }

  @override
  String get customerFilterClear => '移除筛选';

  @override
  String customerDays(int count) {
    return '$count 天';
  }

  @override
  String customerMonths(int count) {
    return '$count 个月';
  }

  @override
  String get customersReasonsTitle => '订阅结束原因';

  @override
  String get customersActiveTitle => '客户活跃时长';

  @override
  String get customerBucketUnder1 => '< 1 个月';

  @override
  String get customerBucket1to3 => '1–3 个月';

  @override
  String get customerBucket3to12 => '3–12 个月';

  @override
  String get customerBucketOver12 => '> 12 个月';

  @override
  String get customerWindow30 => '30 天';

  @override
  String get customerWindow90 => '90 天';

  @override
  String get customerWindow12m => '12 个月';

  @override
  String get customerDetailTitle => '客户';

  @override
  String get customerIdLabel => '客户 ID';

  @override
  String get customerCopyId => '复制客户 ID';

  @override
  String get customerIdCopied => '已复制客户 ID';

  @override
  String get customerStatus => '状态';

  @override
  String get customerActiveTime => '活跃时长';

  @override
  String get customerRevenue => '收入';

  @override
  String get customerRenewals => '续订次数';

  @override
  String get customerSince => '成为客户时间';

  @override
  String get customerEndsAt => '结束';

  @override
  String get customerCancelledAt => '取消日期';

  @override
  String get customerTimeline => '时间线';

  @override
  String get customerSectionSubscription => '订阅';

  @override
  String get customerSectionUsage => '使用情况';

  @override
  String get customerLastOpened => '上次打开';

  @override
  String get customerLastSeenCountry => '上次出现的国家/地区';

  @override
  String get customerStoreCountry => '国家/地区（商店）';

  @override
  String get customerAppVersion => '应用版本';

  @override
  String get customerUsageAsOf => '更新时间';

  @override
  String get customerUsageLoading => '正在加载';

  @override
  String get customerUsageFailed => '无法加载使用情况';

  @override
  String timelineApp(String version) {
    return '应用 $version';
  }

  @override
  String customerTimelinePaymentSemantics(String date, String event, String product, String amount) {
    return '$date：$event，$product，$amount';
  }

  @override
  String timelineStarted(String product) {
    return '$product 开始';
  }

  @override
  String timelineEnded(String product) {
    return '$product 结束';
  }

  @override
  String timelineCancelled(String reason) {
    return '已取消（$reason）';
  }

  @override
  String get timelineUncancelled => '已撤销取消';

  @override
  String timelineExpired(String reason) {
    return '已过期（$reason）';
  }

  @override
  String get timelineBillingIssue => '付款问题';

  @override
  String timelineProductChange(String from, String to) {
    return '从 $from 切换到 $to';
  }

  @override
  String get timelinePaused => '已暂停';

  @override
  String get customerOpenDashboard => '在 RevenueCat 中打开';

  @override
  String get customerDashboardDemo => '演示模式下不可用';

  @override
  String get customerDashboardFailed => '无法打开浏览器';

  @override
  String get txShowCustomer => '查看客户';

  @override
  String customerRowSemantics(String id, String state, String product, String store, String time, String revenue) {
    return '$id，$state，$product，$store，活跃 $time，收入 $revenue';
  }

  @override
  String customerTileSemantics(String label, String count) {
    return '$label：$count 位客户';
  }

  @override
  String customerTimelineSemantics(String date, String event) {
    return '$date：$event';
  }

  @override
  String get rcAddProject => '添加项目';

  @override
  String get rcAddAnotherProject => '添加其他项目';

  @override
  String get rcReplaceKey => '替换密钥';

  @override
  String get rcEnterKey => '输入密钥';

  @override
  String get rcKeyDeveloper => '这是开发者密钥。RevenueWatch 需要每个项目各一个 API 密钥（v2）。';

  @override
  String get rcKeyOtherProject => '此密钥属于其他项目。未保存任何内容。';

  @override
  String get rcRemoveProject => '移除';

  @override
  String rcRemoveProjectTitle(String project) {
    return '移除 $project？';
  }

  @override
  String get rcRemoveProjectBody => '此项目的密钥、图标、指标、交易和客户将从此设备中删除。其他项目保持不变。';

  @override
  String rcProjectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 个项目');
    return '$_temp0';
  }

  @override
  String get filterAllProjects => '所有项目';

  @override
  String get perProject => '按项目';

  @override
  String withoutProjects(String projects) {
    return '不含项目 $projects';
  }

  @override
  String staleProjects(String projects) {
    return '已过时：$projects';
  }

  @override
  String txProjectsPending(String projects) {
    return '仍在检查：$projects';
  }

  @override
  String get filterNeedsProject => '商店、国家/地区和产品只能针对单个项目筛选。';

  @override
  String approxValue(String value) {
    return '约 $value';
  }

  @override
  String get deltaUnchanged => '无变化';

  @override
  String get cmpSameTime => '较上周同一时间';

  @override
  String deltaApproxSemantics(String change, String comparison) {
    return '$change，近似值，$comparison';
  }

  @override
  String get todayApproxHint => '今日的对比为近似值：对比对象是上周同一天截至所示数值时间的数据。';

  @override
  String get todayApproxAdHint => '由于 AdMob 不提供每小时数据，AdMob 对比值按当天已过时间的比例计算。';

  @override
  String get overviewBasis => '概览中的收入';

  @override
  String overviewBasisInfo(String basis) {
    return 'RevenueCat 部分：$basis';
  }

  @override
  String lastWeekUntil(String time) {
    return '上周截至 $time';
  }

  @override
  String get lastWeekFullDay => '上周全天';

  @override
  String get comparisonValue => '对比值';

  @override
  String get sectionFromIndex => '来自交易索引';

  @override
  String get indexIncompleteHint => '不完整 – 交易历史尚未完全检查';

  @override
  String get countNewPurchases => '新购买';

  @override
  String get countRenewals => '续订';

  @override
  String get countOneTime => '一次性购买';

  @override
  String get countOther => '其他购买';

  @override
  String get countRefunded => '已退款';

  @override
  String get sectionTopProducts => '收入最高的产品';

  @override
  String get sectionByProject => '按项目';

  @override
  String get sectionLatestPurchases => '今日最新购买';

  @override
  String get noPurchasesToday => '今天还没有购买';
}

/// The translations for Chinese, using the Han script (`zh_Hans`).
class AppLocalizationsZhHans extends AppLocalizationsZh {
  AppLocalizationsZhHans() : super('zh_Hans');

  @override
  String get appTitle => 'RevenueWatch';

  @override
  String get tabRevenueCat => 'RevenueCat';

  @override
  String get tabAdMob => 'AdMob';

  @override
  String get tabTransactions => '交易';

  @override
  String get tabSettings => '设置';

  @override
  String get demoBadge => '演示';

  @override
  String get demoBanner => '演示模式 – 合成数据';

  @override
  String notConnectedTitle(Object source) {
    return '未连接 $source';
  }

  @override
  String notConnectedBody(Object source) {
    return '连接 $source 后即可在此查看数据。';
  }

  @override
  String get connect => '连接';

  @override
  String get retry => '重试';

  @override
  String get cancel => '取消';

  @override
  String get save => '保存';

  @override
  String get delete => '删除';

  @override
  String get close => '关闭';

  @override
  String get next => '下一步';

  @override
  String get skip => '跳过';

  @override
  String get done => '完成';

  @override
  String asOf(Object time) {
    return '截至 $time';
  }

  @override
  String get staleHint => '更新失败 – 正在显示上次保存的数据';

  @override
  String get never => '从未';

  @override
  String get loading => '正在加载 …';

  @override
  String get notAvailable => '不可用';

  @override
  String get unknownValue => '未知';

  @override
  String get provisional => '暂定';

  @override
  String get incomplete => '不完整';

  @override
  String get noData => '该时段没有数据';

  @override
  String get periodLabel => '时段';

  @override
  String get resolutionLabel => '粒度';

  @override
  String get periodCurrentMonth => '本月（截至昨天）';

  @override
  String get periodLastMonth => '上个月';

  @override
  String get periodDays30 => '最近 30 天';

  @override
  String get periodDays90 => '最近 90 天';

  @override
  String periodMonths(int count) {
    return '最近 $count 个月';
  }

  @override
  String get resolutionDay => '日';

  @override
  String get resolutionWeek => '周';

  @override
  String get resolutionMonth => '月';

  @override
  String dateRange(Object end, Object start) {
    return '$start – $end';
  }

  @override
  String get metricGross => '总收入';

  @override
  String get metricNet => '净额（模型）';

  @override
  String get metricNewCustomers => '新客户';

  @override
  String get metricActiveCustomers => '活跃客户';

  @override
  String get metricMrr => '月度经常性收入（MRR）';

  @override
  String get metricArr => '年度经常性收入（ARR）';

  @override
  String get metricSubscriptions => '有效付费订阅';

  @override
  String get metricChurn => '流失率';

  @override
  String get metricArpu => '每用户收入';

  @override
  String get descGross => '扣除退款后的订阅和购买收入（报告货币），以 RevenueCat 报告为准。';

  @override
  String get descNet => '估算：总额 ÷ (1 + 增值税) × (1 − 商店佣金)，使用您保存的百分比。并非实际到账金额，也不构成税务建议。';

  @override
  String get descNewCustomers => '按同期群日期新记录的 RevenueCat 客户。不是安装量，也不仅限于付费用户。';

  @override
  String get descActiveCustomers => '每天有 RevenueCat SDK 活动的唯一客户，与是否购买无关。仅最近 28 个完整日的数据可靠。';

  @override
  String get descMrr => '每个时段末的订阅经常性收入，折算为一个月：年度订阅按十二分之一计算。不含一次性购买。为扣除增值税和商店佣金之前的总额。属于存量值 – 不会跨时段累加。';

  @override
  String get descArr => 'MRR × 12：将当前月度经常性收入折算为一年。仅为折算，并非预测。为扣除增值税和商店佣金之前的总额。属于存量值 – 不会跨时段累加。';

  @override
  String get descSubscriptions => '每个时段末的有效付费订阅。属于存量值；已取消的订阅在访问结束前仍计为有效。';

  @override
  String get descChurn => '付费订阅净流失 ÷ 时段开始时的有效订阅 × 100。RevenueCat 按日、周或月计算的原生比率 – 绝非日比率的平均值。';

  @override
  String get descArpu => '按新客户同期群计算的 30 天 ARPU：每位新客户第 0–30 天的收入。未成熟的同期群不计入。';

  @override
  String get metricAdRevenue => '广告收入';

  @override
  String get metricEcpm => 'eCPM';

  @override
  String get metricImpressions => '展示次数';

  @override
  String get metricRequests => '广告请求';

  @override
  String get metricMatchRate => '匹配率';

  @override
  String get metricShowRate => '展示率';

  @override
  String get metricCtr => '点击率';

  @override
  String get metricAndroidRevenue => 'Android 收入';

  @override
  String get metricIosRevenue => 'iOS 收入';

  @override
  String get descAdRevenue => '所选应用的 AdMob 预估收入。未扣除商店佣金或增值税。';

  @override
  String get descEcpm => '每千次展示收入，按时段总计计算（按展示次数加权）。';

  @override
  String get descImpressions => '实际投放的广告展示次数。';

  @override
  String get descRequests => '广告请求数量。';

  @override
  String get descMatchRate => '匹配的请求 ÷ 广告请求 × 100，按总计计算 – 绝非比率的平均值。';

  @override
  String get descShowRate => '展示次数 ÷ 匹配的请求 × 100。';

  @override
  String get descCtr => '点击次数 ÷ 展示次数 × 100。';

  @override
  String get descAndroidRevenue => '所选 Android 应用的 AdMob 预估收入。';

  @override
  String get descIosRevenue => '所选 iOS 应用的 AdMob 预估收入。';

  @override
  String get metricInfo => '关于此指标';

  @override
  String get window28 => '28 天窗口';

  @override
  String excludedPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '已排除 $count 个不完整时段');
    return '$_temp0';
  }

  @override
  String get chartError => '无法加载图表。';

  @override
  String chartSemantics(Object end, Object last, Object max, Object metric, Object min, Object start) {
    return '$metric，$start 至 $end。最小值 $min，最大值 $max，最新值 $last。';
  }

  @override
  String get exportCsv => '导出 CSV';

  @override
  String netModelLabel(Object fee, Object vat) {
    return '模型 · 增值税 $vat% · 商店佣金 $fee%';
  }

  @override
  String get netModelDisclaimer => '估算值 – 并非实际到账金额，也不构成税务建议。';

  @override
  String appsIncluded(Object selected, Object total) {
    return '$total 个应用中的 $selected 个';
  }

  @override
  String get admobDelay => 'AdMob 数据会延迟几个小时到达；最近几天的数据为暂定值。';

  @override
  String admobTimezone(Object tz) {
    return '报告日期按 $tz';
  }

  @override
  String backfillProgress(Object percent) {
    return '正在加载历史数据 … $percent%';
  }

  @override
  String lastCompleteDay(Object date) {
    return '最后完整日：$date';
  }

  @override
  String currencyMismatch(Object currency) {
    return 'AdMob 返回的金额为 $currency，而非报告货币。';
  }

  @override
  String get newAppsHint => '您 AdMob 账号中的新应用尚未包含在内。';

  @override
  String historyUnavailable(Object date) {
    return '$date 之前没有数据';
  }

  @override
  String get mixedBasisHint => '总计 = 已入账的订阅收入 + 预估广告收入。口径不同，并非实际到账金额。';

  @override
  String tzHint(Object tz) {
    return 'AdMob 日期按 $tz，RevenueCat 日期按 UTC';
  }

  @override
  String currencyDiffers(Object adCurrency, Object rcCurrency) {
    return 'AdMob 金额为 $adCurrency，订阅为 $rcCurrency – 不计算总计。';
  }

  @override
  String get basisGross => '总额';

  @override
  String get basisNet => '净额模型';

  @override
  String get firstLoad => '正在首次加载您的数据 …';

  @override
  String txCoverageComplete(Object time) {
    return '已全部核对 · $time';
  }

  @override
  String get txCoveragePartial => '历史记录尚未全部核对 – 正在后台补全';

  @override
  String txScanProgress(Object count) {
    return '正在后台补全历史记录 · 已核对 $count 位客户';
  }

  @override
  String txScanProgressPayers(Object count) {
    return '正在后台补全历史记录 · 已核对 $count 位付费客户';
  }

  @override
  String txPayersProgress(Object done, Object total) {
    return '正在更新付费客户 · $done/$total';
  }

  @override
  String get txTodayProgress => '正在加载今天的购买';

  @override
  String get syncRunning => '正在同步 …';

  @override
  String get filterToday => '今天';

  @override
  String get filter7 => '7 天';

  @override
  String get filter30 => '30 天';

  @override
  String get filterAllStores => '所有商店';

  @override
  String get filterAllTypes => '所有类型';

  @override
  String get filterAllCountries => '所有国家/地区';

  @override
  String get searchHint => '产品、客户或交易 ID';

  @override
  String dayHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 笔付款');
    return '$_temp0 · $sum';
  }

  @override
  String totalHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 笔付款');
    return '共 $_temp0 · $sum';
  }

  @override
  String otherCurrencyPlus(Object amount) {
    return '+ $amount';
  }

  @override
  String get noTransactions => '此筛选条件下没有交易';

  @override
  String get loadMore => '加载更多';

  @override
  String get eventRenewal => '续订';

  @override
  String get eventInitial => '首次购买';

  @override
  String get eventOneTime => '一次性购买';

  @override
  String get eventChange => '产品变更';

  @override
  String get eventRefund => '退款';

  @override
  String get eventUnknown => '未知';

  @override
  String get statusPaid => '已付款';

  @override
  String get statusRefunded => '已退款';

  @override
  String get statusUnknown => '状态未知';

  @override
  String get storeApple => 'App Store';

  @override
  String get storeGoogle => 'Google Play';

  @override
  String get storeOther => '其他商店';

  @override
  String get txDetailTitle => '交易';

  @override
  String get txIdentifiers => '标识符';

  @override
  String get txId => '交易 ID';

  @override
  String get txCustomer => '客户（已假名化）';

  @override
  String get txProduct => '产品';

  @override
  String get txSubscription => '订阅 ID';

  @override
  String get txPurchasedAt => '购买时间';

  @override
  String get txExpiresAt => '到期时间';

  @override
  String get txCountry => '国家/地区';

  @override
  String get txComponents => '提供方金额（原始货币）';

  @override
  String get txGross => '总额';

  @override
  String get txTax => '税费';

  @override
  String get txCommission => '佣金';

  @override
  String get txProceeds => '收益';

  @override
  String get txNetModel => '净额模型';

  @override
  String get txNetModelUnavailable => '仅适用于报告货币金额';

  @override
  String get txSubscriptionState => '订阅（当前状态）';

  @override
  String get txSubStatus => '状态';

  @override
  String get txAutoRenew => '自动续订';

  @override
  String get txAccess => '授予访问权限';

  @override
  String get yes => '是';

  @override
  String get no => '否';

  @override
  String txIndexAsOf(Object time) {
    return '索引截至 $time';
  }

  @override
  String get settingsAbout => '关于';

  @override
  String get rcConnectTitle => '连接 RevenueCat';

  @override
  String get rcKeyLabel => '密钥 API 密钥（v2）';

  @override
  String get rcGuide =>
      '在 RevenueCat 中打开 Project settings → API keys，创建一个新的密钥（API v2），并授予对 Charts & metrics、Customer information、Audiences 和 Project configuration 的只读访问权限。密钥仅保存在设备的安全存储中，且只发送到 api.revenuecat.com。每个密钥只属于一个项目：请为每个其他项目分别创建密钥。';

  @override
  String get rcKeyEmpty => '请输入密钥。';

  @override
  String get rcKeyPublic => '这是公开的 SDK 密钥。RevenueWatch 需要密钥 API 密钥（v2）。';

  @override
  String get rcKeyFormat => '这看起来不像密钥 API 密钥（v2）。';

  @override
  String get rcKeyInvalid => '密钥无效或没有权限';

  @override
  String get rcNoProjects => '此密钥无法访问任何项目。';

  @override
  String get rcChooseProject => '选择项目';

  @override
  String get rcAudienceHint => '此密钥缺少 Audiences 的读取权限。交易仍会补全，但拥有 Audiences 读取权限时会快得多。';

  @override
  String get txAudienceHint => '如果 RevenueCat 密钥拥有 Audiences 读取权限，历史记录的补全会快得多。';

  @override
  String get rcCheck => '检查密钥';

  @override
  String get rcDisconnect => '断开 RevenueCat';

  @override
  String get rcDisconnectBody => '所有项目的密钥都将被删除。是否将所有项目缓存的 RevenueCat 数据和交易索引保留为历史数据？';

  @override
  String get disconnectKeep => '保留数据';

  @override
  String get disconnectDelete => '删除数据';

  @override
  String get historicalBadge => '已断开 – 历史数据';

  @override
  String get rcReauth => '密钥无效 – 请重新连接';

  @override
  String get reconnect => '重新连接';

  @override
  String get project => '项目';

  @override
  String get apiKey => 'API 密钥';

  @override
  String get reportCurrency => '报告货币';

  @override
  String get admobConnectTitle => '连接 AdMob';

  @override
  String get admobConnectBody => '使用 Google 登录并允许以只读方式访问 AdMob 报告。无需在 RevenueWatch 中输入密码。';

  @override
  String get admobScopeDenied => '需要访问 AdMob 报告才能显示您的广告收入。';

  @override
  String get admobNoAccount => '未找到此 Google 账号对应的 AdMob 账号';

  @override
  String admobConfirm(Object currency, Object id, Object tz) {
    return '发布商 $id · $currency · $tz';
  }

  @override
  String get admobChooseApps => '要包含的应用';

  @override
  String get admobMinOneApp => '请至少选择一个应用';

  @override
  String get admobPermissionMissing => '缺少权限';

  @override
  String get admobReauth => 'AdMob 访问已过期 – 请重新连接';

  @override
  String admobAccountSwitch(Object id) {
    return '此 Google 账号属于另一个 AdMob 账号（$id）。是否替换现有 AdMob 数据？';
  }

  @override
  String get admobReplace => '替换数据';

  @override
  String get admobLocalDisconnect => '已在本地断开 – 未确认已在 Google 撤销授权';

  @override
  String get googlePermissions => '打开 Google 账号权限';

  @override
  String get admobDisconnect => '断开 AdMob';

  @override
  String get admobDisconnectBody => '将在 Google 撤销访问权限。是否将缓存的 AdMob 数据保留为历史数据？';

  @override
  String get publisherId => '发布商 ID';

  @override
  String get currency => '货币';

  @override
  String get timezone => '时区';

  @override
  String get lastFetch => '上次获取';

  @override
  String lastError(Object kind, Object time) {
    return '上次错误：$kind，$time';
  }

  @override
  String get statusConnected => '已连接';

  @override
  String get statusNotConnected => '未连接';

  @override
  String get errAuth => '授权';

  @override
  String get errForbidden => '权限';

  @override
  String get errRateLimit => '暂时请求过多';

  @override
  String get errNetwork => '网络';

  @override
  String get errServer => '服务器';

  @override
  String get errInvalid => '无效响应';

  @override
  String get errUnknown => '未知';

  @override
  String get netModelTitle => '净额模型';

  @override
  String get vatLabel => '增值税（%）';

  @override
  String get feeLabel => '商店佣金（%）';

  @override
  String get invalidPercent => '请输入 0 到 100 之间的值';

  @override
  String get language => '语言';

  @override
  String get systemLanguage => '系统语言';

  @override
  String get backgroundRefresh => '后台刷新';

  @override
  String get appLock => '应用锁';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get terms => '使用条款';

  @override
  String get deleteAll => '删除所有本地数据';

  @override
  String get deleteAllBody => '删除缓存数据、交易索引、同步状态和所有访问密钥。Premium 保持有效。';

  @override
  String get demoStart => '查看演示';

  @override
  String get demoEnd => '连接真实数据';

  @override
  String get demoActive => '演示模式已开启';

  @override
  String get premium => 'Premium';

  @override
  String get removeAds => '移除广告';

  @override
  String get rateApp => '评价应用';

  @override
  String get sendFeedback => '发送反馈';

  @override
  String get adPrivacyOptions => '广告隐私选项';

  @override
  String get welcomeTitle => '一眼掌握所有应用收入';

  @override
  String get welcomeBody => 'RevenueCat 订阅与 AdMob 广告收入合并展示，只读且可离线使用。';

  @override
  String get noBackend => '没有自建服务器 – 您的数据仅保存在设备上。';

  @override
  String get onboardingRcBody => '使用只读密钥连接您的 RevenueCat 项目。';

  @override
  String get onboardingAdBody => '通过 Google 登录连接您的 AdMob 账号。';

  @override
  String get onboardingNeedOne => '请至少连接一个数据源，或查看演示。';

  @override
  String get premiumTitle => 'RevenueWatch Premium';

  @override
  String get premiumBody => '一次购买，永久有效。移除所有广告并支持后续开发。所有功能仍然免费。';

  @override
  String buy(Object price) {
    return '以 $price 购买';
  }

  @override
  String get restorePurchases => '恢复购买';

  @override
  String get purchasePending => '购买处理中';

  @override
  String get purchaseThanks => '谢谢！Premium 已开启。';

  @override
  String get nothingToRestore => '未找到购买记录';

  @override
  String get purchaseError => '无法完成购买，请稍后重试。';

  @override
  String get premiumActive => 'Premium 已开启 – 谢谢！';

  @override
  String get priceUnavailable => '暂时无法获取价格';

  @override
  String get lockedTitle => 'RevenueWatch 已锁定';

  @override
  String get unlock => '解锁';

  @override
  String get unlockReason => '解锁以查看您的收入';

  @override
  String get feedbackSubject => 'RevenueWatch 反馈';

  @override
  String get networkError => '无法连接到服务器，请重试。';

  @override
  String get showKey => '显示密钥';

  @override
  String get hideKey => '隐藏密钥';

  @override
  String get paste => '粘贴';

  @override
  String rcConnectedTo(String project) {
    return '已连接到 $project';
  }

  @override
  String get confirm => '确认';

  @override
  String get admobSignIn => '使用 Google 登录';

  @override
  String get admobChooseAccount => 'AdMob 账号';

  @override
  String get admobNoApps => '此 AdMob 账号中还没有应用。';

  @override
  String get admobAuthFailed => 'Google 登录失败，请重试。';

  @override
  String get admobFirstReport => '正在加载第一份报告 …';

  @override
  String get admobPermissionMissingBody => 'Google 登录成功，但 AdMob 拒绝访问报告。请检查此 Google 账号是否有权访问该 AdMob 账号。';

  @override
  String get admobSettingsTitle => 'AdMob';

  @override
  String get rcSettingsTitle => 'RevenueCat';

  @override
  String get includedApps => '包含的应用';

  @override
  String get lastCompleteDayLabel => '最后完整日';

  @override
  String get newBadge => '新';

  @override
  String get disconnected => '已断开';

  @override
  String get googleNotConfigured => '此版本未配置 Google 登录（缺少客户端 ID）。';

  @override
  String get saved => '已保存';

  @override
  String get filterCurrentMonth => '本月';

  @override
  String get txNotFound => '此交易已不在索引中。';

  @override
  String get txStore => '商店';

  @override
  String get txType => '事件类型';

  @override
  String get txPaymentStatus => '付款状态';

  @override
  String get txAmount => '金额';

  @override
  String get txReportAmount => '报告货币金额';

  @override
  String get appearance => '外观';

  @override
  String get appearanceSystem => '跟随系统';

  @override
  String get appearanceLight => '浅色';

  @override
  String get appearanceDark => '深色';

  @override
  String deltaUp(String value) {
    return '增加 $value';
  }

  @override
  String deltaDown(String value) {
    return '减少 $value';
  }

  @override
  String deltaFlat(String value) {
    return '无变化（$value）';
  }

  @override
  String get deltaNoBase => '无对比值';

  @override
  String splitSemantics(String rc, String ad) {
    return 'RevenueCat $rc，AdMob $ad';
  }

  @override
  String get comparisonUnavailable => '无法对比';

  @override
  String get periodDays7 => '最近 7 天';

  @override
  String get tabOverview => '概览';

  @override
  String metaUpdated(String time) {
    return '$time 已更新';
  }

  @override
  String metaStale(String time) {
    return '已过时 · 截至 $time';
  }

  @override
  String metaOffline(String time) {
    return '离线 · 截至 $time';
  }

  @override
  String get metaUpdating => '正在更新 …';

  @override
  String get cardToday => '今天';

  @override
  String get cardYesterday => '昨天';

  @override
  String get cardThisMonth => '本月';

  @override
  String get cardThisYear => '今年';

  @override
  String get cardLastYear => '去年';

  @override
  String get cmpSameWeekday => '较上周同日';

  @override
  String get cmpPrev7 => '较前7天';

  @override
  String get cmpPrevMonthSame => '较上月同期';

  @override
  String get cmpPrevMonth => '较前一个月';

  @override
  String get cmpPrevYearSame => '较去年同期';

  @override
  String get cmpPrevYear => '较前一年';

  @override
  String get sectionPeriods => '时间段';

  @override
  String todayAsOf(String time) {
    return '截至 $time';
  }

  @override
  String otherCurrencyPurchases(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '+ 其他货币购买 $count 笔');
    return '$_temp0';
  }

  @override
  String get overviewInfoTitle => '关于这些数字';

  @override
  String todayTzShort(String tz) {
    return 'AdMob 日期：$tz';
  }

  @override
  String get kpiCurrent => '当前';

  @override
  String get kpiCurrentGross => '当前 · 总额';

  @override
  String kpiDataUntil(String date) {
    return '数据截至 $date';
  }

  @override
  String get windowLast28 => '最近 28 天';

  @override
  String get windowArpu30 => '30 天 ARPU';

  @override
  String get kpiLoadError => '无法加载';

  @override
  String get legendPeriod => '时间段';

  @override
  String get previousPeriod => '上一时间段';

  @override
  String get statSum => '合计';

  @override
  String statAverage(String unit) {
    return '每$unit平均';
  }

  @override
  String get statMax => '最大值';

  @override
  String get statMin => '最小值';

  @override
  String get statLast => '最新值';

  @override
  String get basisLabel => '口径';

  @override
  String get filterLabel => '筛选';

  @override
  String get compareLabel => '对比';

  @override
  String get filterAllProducts => '所有产品';

  @override
  String filterChipValue(String name, String value) {
    return '$name：$value';
  }

  @override
  String relMinutes(int n) {
    return '$n 分钟前';
  }

  @override
  String relHours(int n) {
    return '$n 小时前';
  }

  @override
  String relDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n 天前');
    return '$_temp0';
  }

  @override
  String get txFilterStatus => '状态';

  @override
  String get filterAllStatuses => '所有状态';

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
    return '$product，$amount，$status，$type，$store，国家 $country，$time';
  }

  @override
  String get tabAnalysis => '分析';

  @override
  String adTodayProvisional(String tz) {
    return '暂定 · 账户时间 $tz';
  }

  @override
  String get metricClicks => '点击次数';

  @override
  String get metricMatched => '匹配的请求';

  @override
  String get metricCpc => 'CPC';

  @override
  String get sectionByApp => '按应用';

  @override
  String get filterApp => '应用';

  @override
  String get filterPlatform => '平台';

  @override
  String get filterAll => '全部';

  @override
  String appShareSemantics(String app, String amount, String share) {
    return '$app：$amount，占收入 $share';
  }

  @override
  String get settingsDataSources => '数据源';

  @override
  String get settingsPresentation => '显示';

  @override
  String get settingsSecurity => '安全';

  @override
  String get settingsData => '数据';

  @override
  String get customersOpen => '客户';

  @override
  String get customersTitle => '客户';

  @override
  String get customerStateActive => '活跃';

  @override
  String get customerStateCancelled => '已取消 – 仍有效';

  @override
  String get customerStateBillingIssue => '付款问题';

  @override
  String get customerStatePaused => '已暂停';

  @override
  String get customerStateExpired => '已过期';

  @override
  String get customerStateOneTime => '仅一次性购买';

  @override
  String get customerTrial => '试用';

  @override
  String get customerWithAccess => '可访问';

  @override
  String get customerWithoutAccess => '无访问';

  @override
  String get customerEndingSoon => '7 天内结束';

  @override
  String get customerReasonVoluntary => '主动';

  @override
  String get customerReasonBillingError => '付款失败';

  @override
  String get customerReasonUnknown => '原因未知';

  @override
  String customerExpiredReason(String reason) {
    return '已过期 – $reason';
  }

  @override
  String customerUntil(String date) {
    return '至 $date';
  }

  @override
  String customersLoading(String done, String total) {
    return '正在加载客户：$done / $total';
  }

  @override
  String get customersLoadingHint => '检查完所有付费客户后将显示数字。';

  @override
  String get customersEmpty => '没有符合这些筛选条件的客户。';

  @override
  String get customerFilterState => '状态';

  @override
  String get customerFilterAllStates => '全部状态';

  @override
  String get customerSort => '排序';

  @override
  String get customerSortRevenue => '收入';

  @override
  String get customerSortActiveTime => '活跃时长';

  @override
  String get customerSortLastPurchase => '最近购买';

  @override
  String get customerSortEndsAt => '最近到期';

  @override
  String get customerSearchHint => '搜索客户 ID';

  @override
  String customersCount(String count) {
    return '$count 位客户';
  }

  @override
  String customerFilterReason(String reason) {
    return '已结束：$reason';
  }

  @override
  String customerFilterActive(String range) {
    return '活跃时长：$range';
  }

  @override
  String get customerFilterClear => '移除筛选';

  @override
  String customerDays(int count) {
    return '$count 天';
  }

  @override
  String customerMonths(int count) {
    return '$count 个月';
  }

  @override
  String get customersReasonsTitle => '订阅结束原因';

  @override
  String get customersActiveTitle => '客户活跃时长';

  @override
  String get customerBucketUnder1 => '< 1 个月';

  @override
  String get customerBucket1to3 => '1–3 个月';

  @override
  String get customerBucket3to12 => '3–12 个月';

  @override
  String get customerBucketOver12 => '> 12 个月';

  @override
  String get customerWindow30 => '30 天';

  @override
  String get customerWindow90 => '90 天';

  @override
  String get customerWindow12m => '12 个月';

  @override
  String get customerDetailTitle => '客户';

  @override
  String get customerIdLabel => '客户 ID';

  @override
  String get customerCopyId => '复制客户 ID';

  @override
  String get customerIdCopied => '已复制客户 ID';

  @override
  String get customerStatus => '状态';

  @override
  String get customerActiveTime => '活跃时长';

  @override
  String get customerRevenue => '收入';

  @override
  String get customerRenewals => '续订次数';

  @override
  String get customerSince => '成为客户时间';

  @override
  String get customerEndsAt => '结束';

  @override
  String get customerCancelledAt => '取消日期';

  @override
  String get customerTimeline => '时间线';

  @override
  String get customerSectionSubscription => '订阅';

  @override
  String get customerSectionUsage => '使用情况';

  @override
  String get customerLastOpened => '上次打开';

  @override
  String get customerLastSeenCountry => '上次出现的国家/地区';

  @override
  String get customerStoreCountry => '国家/地区（商店）';

  @override
  String get customerAppVersion => '应用版本';

  @override
  String get customerUsageAsOf => '更新时间';

  @override
  String get customerUsageLoading => '正在加载';

  @override
  String get customerUsageFailed => '无法加载使用情况';

  @override
  String timelineApp(String version) {
    return '应用 $version';
  }

  @override
  String customerTimelinePaymentSemantics(String date, String event, String product, String amount) {
    return '$date：$event，$product，$amount';
  }

  @override
  String timelineStarted(String product) {
    return '$product 开始';
  }

  @override
  String timelineEnded(String product) {
    return '$product 结束';
  }

  @override
  String timelineCancelled(String reason) {
    return '已取消（$reason）';
  }

  @override
  String get timelineUncancelled => '已撤销取消';

  @override
  String timelineExpired(String reason) {
    return '已过期（$reason）';
  }

  @override
  String get timelineBillingIssue => '付款问题';

  @override
  String timelineProductChange(String from, String to) {
    return '从 $from 切换到 $to';
  }

  @override
  String get timelinePaused => '已暂停';

  @override
  String get customerOpenDashboard => '在 RevenueCat 中打开';

  @override
  String get customerDashboardDemo => '演示模式下不可用';

  @override
  String get customerDashboardFailed => '无法打开浏览器';

  @override
  String get txShowCustomer => '查看客户';

  @override
  String customerRowSemantics(String id, String state, String product, String store, String time, String revenue) {
    return '$id，$state，$product，$store，活跃 $time，收入 $revenue';
  }

  @override
  String customerTileSemantics(String label, String count) {
    return '$label：$count 位客户';
  }

  @override
  String customerTimelineSemantics(String date, String event) {
    return '$date：$event';
  }

  @override
  String get rcAddProject => '添加项目';

  @override
  String get rcAddAnotherProject => '添加其他项目';

  @override
  String get rcReplaceKey => '替换密钥';

  @override
  String get rcEnterKey => '输入密钥';

  @override
  String get rcKeyDeveloper => '这是开发者密钥。RevenueWatch 需要每个项目各一个 API 密钥（v2）。';

  @override
  String get rcKeyOtherProject => '此密钥属于其他项目。未保存任何内容。';

  @override
  String get rcRemoveProject => '移除';

  @override
  String rcRemoveProjectTitle(String project) {
    return '移除 $project？';
  }

  @override
  String get rcRemoveProjectBody => '此项目的密钥、图标、指标、交易和客户将从此设备中删除。其他项目保持不变。';

  @override
  String rcProjectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 个项目');
    return '$_temp0';
  }

  @override
  String get filterAllProjects => '所有项目';

  @override
  String get perProject => '按项目';

  @override
  String withoutProjects(String projects) {
    return '不含项目 $projects';
  }

  @override
  String staleProjects(String projects) {
    return '已过时：$projects';
  }

  @override
  String txProjectsPending(String projects) {
    return '仍在检查：$projects';
  }

  @override
  String get filterNeedsProject => '商店、国家/地区和产品只能针对单个项目筛选。';

  @override
  String approxValue(String value) {
    return '约 $value';
  }

  @override
  String get deltaUnchanged => '无变化';

  @override
  String get cmpSameTime => '较上周同一时间';

  @override
  String deltaApproxSemantics(String change, String comparison) {
    return '$change，近似值，$comparison';
  }

  @override
  String get todayApproxHint => '今日的对比为近似值：对比对象是上周同一天截至所示数值时间的数据。';

  @override
  String get todayApproxAdHint => '由于 AdMob 不提供每小时数据，AdMob 对比值按当天已过时间的比例计算。';

  @override
  String get overviewBasis => '概览中的收入';

  @override
  String overviewBasisInfo(String basis) {
    return 'RevenueCat 部分：$basis';
  }

  @override
  String lastWeekUntil(String time) {
    return '上周截至 $time';
  }

  @override
  String get lastWeekFullDay => '上周全天';

  @override
  String get comparisonValue => '对比值';

  @override
  String get sectionFromIndex => '来自交易索引';

  @override
  String get indexIncompleteHint => '不完整 – 交易历史尚未完全检查';

  @override
  String get countNewPurchases => '新购买';

  @override
  String get countRenewals => '续订';

  @override
  String get countOneTime => '一次性购买';

  @override
  String get countOther => '其他购买';

  @override
  String get countRefunded => '已退款';

  @override
  String get sectionTopProducts => '收入最高的产品';

  @override
  String get sectionByProject => '按项目';

  @override
  String get sectionLatestPurchases => '今日最新购买';

  @override
  String get noPurchasesToday => '今天还没有购买';
}

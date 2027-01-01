// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'RevenueWatch';

  @override
  String get tabRevenueCat => 'RevenueCat';

  @override
  String get tabAdMob => 'AdMob';

  @override
  String get tabTransactions => '取引';

  @override
  String get tabSettings => '設定';

  @override
  String get demoBadge => 'デモ';

  @override
  String get demoBanner => 'デモモード – 合成データ';

  @override
  String notConnectedTitle(Object source) {
    return '$source 未接続';
  }

  @override
  String notConnectedBody(Object source) {
    return '$source を接続すると、ここに数値が表示されます。';
  }

  @override
  String get connect => '接続';

  @override
  String get retry => '再試行';

  @override
  String get cancel => 'キャンセル';

  @override
  String get save => '保存';

  @override
  String get delete => '削除';

  @override
  String get close => '閉じる';

  @override
  String get next => '次へ';

  @override
  String get skip => 'スキップ';

  @override
  String get done => '完了';

  @override
  String asOf(Object time) {
    return '$time 時点';
  }

  @override
  String get staleHint => '更新に失敗しました – 最後に保存したデータを表示しています';

  @override
  String get never => 'なし';

  @override
  String get loading => '読み込み中 …';

  @override
  String get notAvailable => '利用不可';

  @override
  String get unknownValue => '不明';

  @override
  String get provisional => '暫定';

  @override
  String get incomplete => '不完全';

  @override
  String get noData => 'この期間のデータはありません';

  @override
  String get periodLabel => '期間';

  @override
  String get resolutionLabel => '粒度';

  @override
  String get periodCurrentMonth => '今月（昨日まで）';

  @override
  String get periodLastMonth => '先月';

  @override
  String get periodDays30 => '過去 30 日';

  @override
  String get periodDays90 => '過去 90 日';

  @override
  String periodMonths(int count) {
    return '過去 $count か月';
  }

  @override
  String get resolutionDay => '日';

  @override
  String get resolutionWeek => '週';

  @override
  String get resolutionMonth => '月';

  @override
  String dateRange(Object end, Object start) {
    return '$start – $end';
  }

  @override
  String get metricGross => '総収益';

  @override
  String get metricNet => '純額（モデル）';

  @override
  String get metricNewCustomers => '新規顧客';

  @override
  String get metricActiveCustomers => 'アクティブ顧客';

  @override
  String get metricMrr => '月間経常収益（MRR）';

  @override
  String get metricArr => '年間経常収益（ARR）';

  @override
  String get metricSubscriptions => '有効な有料サブスクリプション';

  @override
  String get metricChurn => '解約率';

  @override
  String get metricArpu => 'ユーザーあたり収益';

  @override
  String get descGross => '返金後のサブスクリプションおよび購入による収益（レポート通貨、RevenueCat の報告値）。';

  @override
  String get descNet => '推定値：総額 ÷ (1 + 付加価値税) × (1 − ストア手数料)。保存した割合を使用します。支払額でも税務アドバイスでもありません。';

  @override
  String get descNewCustomers => 'コホート日付ごとに新たに記録された RevenueCat の顧客。インストール数でも有料ユーザーのみでもありません。';

  @override
  String get descActiveCustomers => '購入の有無に関係なく、1 日あたり RevenueCat SDK のアクティビティがあるユニーク顧客。確実に取得できるのは直近 28 日間（完了日）のみです。';

  @override
  String get descMrr =>
      '各期間末時点のサブスクリプションの経常収益を 1 か月あたりに換算した値。年間プランは 12 分の 1 として計算します。1 回限りの購入は含みません。付加価値税とストア手数料を差し引く前の総額です。ストック値のため、期間をまたいで合計しません。';

  @override
  String get descArr =>
      'MRR × 12：現在の月間経常収益を 1 年分に換算した値。単純な換算であり、予測ではありません。付加価値税とストア手数料を差し引く前の総額です。ストック値のため、期間をまたいで合計しません。';

  @override
  String get descSubscriptions => '各期間末時点の有効な有料サブスクリプション。ストック値です。解約済みでもアクセス終了までは有効として数えます。';

  @override
  String get descChurn => '有料サブスクリプションの純減 ÷ 期間開始時の有効サブスクリプション × 100。日・週・月ごとの RevenueCat 独自の率で、日次の率の平均ではありません。';

  @override
  String get descArpu => '新規顧客コホート別の 30 日 ARPU：新規顧客 1 人あたりの 0〜30 日目の収益。未成熟のコホートは除外されます。';

  @override
  String get metricAdRevenue => '広告収益';

  @override
  String get metricEcpm => 'eCPM';

  @override
  String get metricImpressions => '表示回数';

  @override
  String get metricRequests => '広告リクエスト';

  @override
  String get metricMatchRate => 'マッチ率';

  @override
  String get metricShowRate => '表示率';

  @override
  String get metricCtr => 'CTR';

  @override
  String get metricAndroidRevenue => 'Android の収益';

  @override
  String get metricIosRevenue => 'iOS の収益';

  @override
  String get descAdRevenue => '選択したアプリの AdMob 推定収益。ストア手数料や付加価値税は差し引かれていません。';

  @override
  String get descEcpm => '1,000 表示あたりの収益。期間の合計値から算出します（表示回数で加重）。';

  @override
  String get descImpressions => '実際に配信された広告の表示回数。';

  @override
  String get descRequests => '広告リクエストの数。';

  @override
  String get descMatchRate => 'マッチしたリクエスト ÷ 広告リクエスト × 100。合計値から算出し、率の平均ではありません。';

  @override
  String get descShowRate => '表示回数 ÷ マッチしたリクエスト × 100。';

  @override
  String get descCtr => 'クリック数 ÷ 表示回数 × 100。';

  @override
  String get descAndroidRevenue => '選択した Android アプリの AdMob 推定収益。';

  @override
  String get descIosRevenue => '選択した iOS アプリの AdMob 推定収益。';

  @override
  String get metricInfo => 'この指標について';

  @override
  String get window28 => '28 日間';

  @override
  String excludedPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '不完全な期間 $count 件を除外');
    return '$_temp0';
  }

  @override
  String get chartError => 'グラフを読み込めませんでした。';

  @override
  String chartSemantics(Object end, Object last, Object max, Object metric, Object min, Object start) {
    return '$metric、$start から $end。最小 $min、最大 $max、最新 $last。';
  }

  @override
  String get exportCsv => 'CSV を書き出す';

  @override
  String netModelLabel(Object fee, Object vat) {
    return 'モデル · 付加価値税 $vat % · ストア手数料 $fee %';
  }

  @override
  String get netModelDisclaimer => '推定値 – 支払額でも税務アドバイスでもありません。';

  @override
  String appsIncluded(Object selected, Object total) {
    return '$total 件中 $selected 件のアプリ';
  }

  @override
  String get admobDelay => 'AdMob のデータは数時間遅れて届きます。直近の日は暫定値です。';

  @override
  String admobTimezone(Object tz) {
    return 'レポート日は $tz';
  }

  @override
  String backfillProgress(Object percent) {
    return '履歴を読み込み中 … $percent %';
  }

  @override
  String lastCompleteDay(Object date) {
    return '最後の完了日：$date';
  }

  @override
  String currencyMismatch(Object currency) {
    return 'AdMob はレポート通貨ではなく $currency で金額を返しました。';
  }

  @override
  String get newAppsHint => 'AdMob アカウントの新しいアプリはまだ含まれていません。';

  @override
  String historyUnavailable(Object date) {
    return '$date より前のデータはありません';
  }

  @override
  String get mixedBasisHint => '合計 = 計上済みのサブスクリプション収益 + 推定広告収益。基準が混在しており、支払額ではありません。';

  @override
  String tzHint(Object tz) {
    return 'AdMob の日付は $tz、RevenueCat の日付は UTC';
  }

  @override
  String currencyDiffers(Object adCurrency, Object rcCurrency) {
    return 'AdMob の金額は $adCurrency、サブスクリプションは $rcCurrency のため、合計は算出しません。';
  }

  @override
  String get basisGross => '総額';

  @override
  String get basisNet => '純額モデル';

  @override
  String get firstLoad => 'データを初めて読み込んでいます …';

  @override
  String txCoverageComplete(Object time) {
    return '完全に確認済み · $time';
  }

  @override
  String get txCoveragePartial => '履歴はまだすべて確認されていません – バックグラウンドで補完中';

  @override
  String txScanProgress(Object count) {
    return 'バックグラウンドで履歴を補完中 · $count 人の顧客を確認済み';
  }

  @override
  String txScanProgressPayers(Object count) {
    return 'バックグラウンドで履歴を補完中 · 有料顧客 $count 人を確認済み';
  }

  @override
  String txPayersProgress(Object done, Object total) {
    return '有料顧客を更新中 · $total 人中 $done 人';
  }

  @override
  String get txTodayProgress => '今日の購入を読み込み中';

  @override
  String get syncRunning => '同期中 …';

  @override
  String get filterToday => '今日';

  @override
  String get filter7 => '7 日';

  @override
  String get filter30 => '30 日';

  @override
  String get filterAllStores => 'すべてのストア';

  @override
  String get filterAllTypes => 'すべての種類';

  @override
  String get filterAllCountries => 'すべての国';

  @override
  String get searchHint => '商品、顧客、または取引 ID';

  @override
  String dayHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 件の支払い');
    return '$_temp0 · $sum';
  }

  @override
  String totalHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 件の支払い');
    return '合計 $_temp0 · $sum';
  }

  @override
  String otherCurrencyPlus(Object amount) {
    return '+ $amount';
  }

  @override
  String get noTransactions => 'このフィルターに該当する取引はありません';

  @override
  String get loadMore => 'さらに読み込む';

  @override
  String get eventRenewal => '更新';

  @override
  String get eventInitial => '初回購入';

  @override
  String get eventOneTime => '単発購入';

  @override
  String get eventChange => '商品変更';

  @override
  String get eventRefund => '返金';

  @override
  String get eventUnknown => '不明';

  @override
  String get statusPaid => '支払済み';

  @override
  String get statusRefunded => '返金済み';

  @override
  String get statusUnknown => '状態不明';

  @override
  String get storeApple => 'App Store';

  @override
  String get storeGoogle => 'Google Play';

  @override
  String get storeOther => 'その他のストア';

  @override
  String get txDetailTitle => '取引';

  @override
  String get txIdentifiers => '識別子';

  @override
  String get txId => '取引 ID';

  @override
  String get txCustomer => '顧客（仮名化）';

  @override
  String get txProduct => '商品';

  @override
  String get txSubscription => 'サブスクリプション ID';

  @override
  String get txPurchasedAt => '購入日時';

  @override
  String get txExpiresAt => '有効期限';

  @override
  String get txCountry => '国';

  @override
  String get txComponents => '提供元の金額（元の通貨）';

  @override
  String get txGross => '総額';

  @override
  String get txTax => '税';

  @override
  String get txCommission => '手数料';

  @override
  String get txProceeds => '受取額';

  @override
  String get txNetModel => '純額モデル';

  @override
  String get txNetModelUnavailable => 'レポート通貨の金額のみ';

  @override
  String get txSubscriptionState => 'サブスクリプション（現在の状態）';

  @override
  String get txSubStatus => '状態';

  @override
  String get txAutoRenew => '自動更新';

  @override
  String get txAccess => 'アクセス権あり';

  @override
  String get yes => 'はい';

  @override
  String get no => 'いいえ';

  @override
  String txIndexAsOf(Object time) {
    return '$time 時点のインデックス';
  }

  @override
  String get settingsAbout => 'このアプリについて';

  @override
  String get rcConnectTitle => 'RevenueCat を接続';

  @override
  String get rcKeyLabel => 'シークレット API キー（v2）';

  @override
  String get rcGuide =>
      'RevenueCat で Project settings → API keys を開き、Charts & metrics、Customer information、Audiences、Project configuration に読み取り専用でアクセスできる新しいシークレットキー（API v2）を作成してください。キーは端末の安全な保存領域にのみ保存され、api.revenuecat.com にのみ送信されます。キーは 1 つのプロジェクトに属します。追加のプロジェクトごとに別のキーを作成してください。';

  @override
  String get rcKeyEmpty => 'キーを入力してください。';

  @override
  String get rcKeyPublic => 'これは公開 SDK キーです。RevenueWatch にはシークレット API キー（v2）が必要です。';

  @override
  String get rcKeyFormat => 'シークレット API キー（v2）ではないようです。';

  @override
  String get rcKeyInvalid => 'キーが無効か、権限がありません';

  @override
  String get rcNoProjects => 'このキーではどのプロジェクトにもアクセスできません。';

  @override
  String get rcChooseProject => 'プロジェクトを選択';

  @override
  String get rcAudienceHint => 'このキーには Audiences の読み取り権限がありません。取引はそのまま補完されますが、Audiences の読み取り権限があるとはるかに速くなります。';

  @override
  String get txAudienceHint => 'RevenueCat のキーに Audiences の読み取り権限があれば、履歴の補完がはるかに速くなります。';

  @override
  String get rcCheck => 'キーを確認';

  @override
  String get rcDisconnect => 'RevenueCat の接続を解除';

  @override
  String get rcDisconnectBody => 'すべてのプロジェクトのキーが削除されます。キャッシュされた RevenueCat のデータと取引インデックスを履歴データとして残しますか？';

  @override
  String get disconnectKeep => 'データを残す';

  @override
  String get disconnectDelete => 'データを削除';

  @override
  String get historicalBadge => '接続解除済み – 履歴データ';

  @override
  String get rcReauth => 'キーが無効です – 再接続してください';

  @override
  String get reconnect => '再接続';

  @override
  String get project => 'プロジェクト';

  @override
  String get apiKey => 'API キー';

  @override
  String get reportCurrency => 'レポート通貨';

  @override
  String get admobConnectTitle => 'AdMob を接続';

  @override
  String get admobConnectBody => 'Google でログインし、AdMob レポートへの読み取り専用アクセスを許可してください。RevenueWatch でパスワードを入力することはありません。';

  @override
  String get admobScopeDenied => '広告収益を表示するには AdMob レポートへのアクセスが必要です。';

  @override
  String get admobNoAccount => 'この Google アカウントに AdMob アカウントが見つかりません';

  @override
  String admobConfirm(Object currency, Object id, Object tz) {
    return 'パブリッシャー $id · $currency · $tz';
  }

  @override
  String get admobChooseApps => '含めるアプリ';

  @override
  String get admobMinOneApp => '少なくとも 1 つのアプリを選択してください';

  @override
  String get admobPermissionMissing => '権限がありません';

  @override
  String get admobReauth => 'AdMob のアクセスが期限切れです – 再接続してください';

  @override
  String admobAccountSwitch(Object id) {
    return 'この Google アカウントは別の AdMob アカウント（$id）に属しています。既存の AdMob データを置き換えますか？';
  }

  @override
  String get admobReplace => 'データを置き換える';

  @override
  String get admobLocalDisconnect => '端末上で接続を解除しました – Google での取り消しは確認できていません';

  @override
  String get googlePermissions => 'Google アカウントの権限を開く';

  @override
  String get admobDisconnect => 'AdMob の接続を解除';

  @override
  String get admobDisconnectBody => 'Google でアクセスが取り消されます。キャッシュされた AdMob のデータを履歴データとして残しますか？';

  @override
  String get publisherId => 'パブリッシャー ID';

  @override
  String get currency => '通貨';

  @override
  String get timezone => 'タイムゾーン';

  @override
  String get lastFetch => '最終取得';

  @override
  String lastError(Object kind, Object time) {
    return '最後のエラー：$kind、$time';
  }

  @override
  String get statusConnected => '接続済み';

  @override
  String get statusNotConnected => '未接続';

  @override
  String get errAuth => '認証';

  @override
  String get errForbidden => '権限';

  @override
  String get errRateLimit => '一時的にリクエストが多すぎます';

  @override
  String get errNetwork => 'ネットワーク';

  @override
  String get errServer => 'サーバー';

  @override
  String get errInvalid => '無効な応答';

  @override
  String get errUnknown => '不明';

  @override
  String get netModelTitle => '純額モデル';

  @override
  String get vatLabel => '付加価値税（%）';

  @override
  String get feeLabel => 'ストア手数料（%）';

  @override
  String get invalidPercent => '0〜100 の値を入力してください';

  @override
  String get language => '言語';

  @override
  String get systemLanguage => 'システムの言語';

  @override
  String get backgroundRefresh => 'バックグラウンド更新';

  @override
  String get appLock => 'アプリのロック';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get terms => '利用規約';

  @override
  String get deleteAll => 'ローカルデータをすべて削除';

  @override
  String get deleteAllBody => 'キャッシュデータ、取引インデックス、同期状態、すべてのアクセスキーを削除します。Premium は有効のままです。';

  @override
  String get demoStart => 'デモを見る';

  @override
  String get demoEnd => '実データを接続';

  @override
  String get demoActive => 'デモモードが有効です';

  @override
  String get premium => 'Premium';

  @override
  String get removeAds => '広告を削除';

  @override
  String get rateApp => 'アプリを評価';

  @override
  String get sendFeedback => 'フィードバックを送信';

  @override
  String get adPrivacyOptions => '広告のプライバシー設定';

  @override
  String get welcomeTitle => 'アプリの収益をひと目で';

  @override
  String get welcomeBody => 'RevenueCat のサブスクリプションと AdMob の広告収益をまとめて表示。読み取り専用でオフラインでも使えます。';

  @override
  String get noBackend => '独自のサーバーはありません – データは端末内に保存されます。';

  @override
  String get onboardingRcBody => '読み取り専用のシークレットキーで RevenueCat プロジェクトを接続します。';

  @override
  String get onboardingAdBody => 'Google ログインで AdMob アカウントを接続します。';

  @override
  String get onboardingNeedOne => '少なくとも 1 つのソースを接続するか、デモをご覧ください。';

  @override
  String get premiumTitle => 'RevenueWatch Premium';

  @override
  String get premiumBody => '買い切りで永久に有効。すべての広告を削除し、開発を支援できます。すべての機能は引き続き無料です。';

  @override
  String buy(Object price) {
    return '$price で購入';
  }

  @override
  String get restorePurchases => '購入を復元';

  @override
  String get purchasePending => '購入を処理中';

  @override
  String get purchaseThanks => 'ありがとうございます！Premium が有効になりました。';

  @override
  String get nothingToRestore => '購入が見つかりません';

  @override
  String get purchaseError => '購入を完了できませんでした。しばらくしてからもう一度お試しください。';

  @override
  String get premiumActive => 'Premium 有効 – ありがとうございます！';

  @override
  String get priceUnavailable => '現在価格を取得できません';

  @override
  String get lockedTitle => 'RevenueWatch はロックされています';

  @override
  String get unlock => 'ロック解除';

  @override
  String get unlockReason => 'ロックを解除して収益を表示';

  @override
  String get feedbackSubject => 'RevenueWatch へのフィードバック';

  @override
  String get networkError => 'サーバーに接続できません。もう一度お試しください。';

  @override
  String get showKey => 'キーを表示';

  @override
  String get hideKey => 'キーを隠す';

  @override
  String get paste => '貼り付け';

  @override
  String rcConnectedTo(String project) {
    return '$project に接続済み';
  }

  @override
  String get confirm => '確認';

  @override
  String get admobSignIn => 'Google でログイン';

  @override
  String get admobChooseAccount => 'AdMob アカウント';

  @override
  String get admobNoApps => 'この AdMob アカウントにはまだアプリがありません。';

  @override
  String get admobAuthFailed => 'Google ログインに失敗しました。もう一度お試しください。';

  @override
  String get admobFirstReport => '最初のレポートを読み込み中 …';

  @override
  String get admobPermissionMissingBody =>
      'Google ログインは成功しましたが、AdMob がレポートへのアクセスを拒否しました。この Google アカウントが AdMob アカウントにアクセスできるか確認してください。';

  @override
  String get admobSettingsTitle => 'AdMob';

  @override
  String get rcSettingsTitle => 'RevenueCat';

  @override
  String get includedApps => '含めるアプリ';

  @override
  String get lastCompleteDayLabel => '最後の完了日';

  @override
  String get newBadge => '新規';

  @override
  String get disconnected => '接続解除済み';

  @override
  String get googleNotConfigured => 'このビルドでは Google ログインが設定されていません（クライアント ID がありません）。';

  @override
  String get saved => '保存しました';

  @override
  String get filterCurrentMonth => '今月';

  @override
  String get txNotFound => 'この取引はインデックスにありません。';

  @override
  String get txStore => 'ストア';

  @override
  String get txType => 'イベントの種類';

  @override
  String get txPaymentStatus => '支払い状況';

  @override
  String get txAmount => '金額';

  @override
  String get txReportAmount => 'レポート通貨での金額';

  @override
  String get appearance => '外観';

  @override
  String get appearanceSystem => 'システム';

  @override
  String get appearanceLight => 'ライト';

  @override
  String get appearanceDark => 'ダーク';

  @override
  String deltaUp(String value) {
    return '$value 増加';
  }

  @override
  String deltaDown(String value) {
    return '$value 減少';
  }

  @override
  String deltaFlat(String value) {
    return '変化なし（$value）';
  }

  @override
  String get deltaNoBase => '比較値なし';

  @override
  String splitSemantics(String rc, String ad) {
    return 'RevenueCat $rc、AdMob $ad';
  }

  @override
  String get comparisonUnavailable => '比較できません';

  @override
  String get periodDays7 => '過去7日間';

  @override
  String get tabOverview => '概要';

  @override
  String metaUpdated(String time) {
    return '$time に更新';
  }

  @override
  String metaStale(String time) {
    return '古いデータ · $time 時点';
  }

  @override
  String metaOffline(String time) {
    return 'オフライン · $time 時点';
  }

  @override
  String get metaUpdating => '更新中 …';

  @override
  String get cardToday => '今日';

  @override
  String get cardYesterday => '昨日';

  @override
  String get cardThisMonth => '今月';

  @override
  String get cardThisYear => '今年';

  @override
  String get cardLastYear => '昨年';

  @override
  String get cmpSameWeekday => '先週の同じ曜日比';

  @override
  String get cmpPrev7 => '前の7日間比';

  @override
  String get cmpPrevMonthSame => '前月同期間比';

  @override
  String get cmpPrevMonth => '前々月比';

  @override
  String get cmpPrevYearSame => '前年同期間比';

  @override
  String get cmpPrevYear => '前々年比';

  @override
  String get sectionPeriods => '期間';

  @override
  String todayAsOf(String time) {
    return '$time時点';
  }

  @override
  String otherCurrencyPurchases(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '+ 他通貨の購入 $count 件');
    return '$_temp0';
  }

  @override
  String get overviewInfoTitle => 'この数値について';

  @override
  String todayTzShort(String tz) {
    return 'AdMobの日付: $tz';
  }

  @override
  String get kpiCurrent => '現在';

  @override
  String get kpiCurrentGross => '現在 · 総額';

  @override
  String kpiDataUntil(String date) {
    return '$date までのデータ';
  }

  @override
  String get windowLast28 => '過去28日間';

  @override
  String get windowArpu30 => '30日間ARPU';

  @override
  String get kpiLoadError => '読み込めませんでした';

  @override
  String get legendPeriod => '期間';

  @override
  String get previousPeriod => '前期間';

  @override
  String get statSum => '合計';

  @override
  String statAverage(String unit) {
    return '$unitあたり平均';
  }

  @override
  String get statMax => '最大';

  @override
  String get statMin => '最小';

  @override
  String get statLast => '最新値';

  @override
  String get basisLabel => '基準';

  @override
  String get filterLabel => 'フィルター';

  @override
  String get compareLabel => '比較';

  @override
  String get filterAllProducts => 'すべての商品';

  @override
  String filterChipValue(String name, String value) {
    return '$name: $value';
  }

  @override
  String relMinutes(int n) {
    return '$n分前';
  }

  @override
  String relHours(int n) {
    return '$n時間前';
  }

  @override
  String relDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n日前');
    return '$_temp0';
  }

  @override
  String get txFilterStatus => 'ステータス';

  @override
  String get filterAllStatuses => 'すべてのステータス';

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
    return '$product、$amount、$status、$type、$store、国 $country、$time';
  }

  @override
  String get tabAnalysis => '分析';

  @override
  String adTodayProvisional(String tz) {
    return '暫定 · アカウント時間 $tz';
  }

  @override
  String get metricClicks => 'クリック数';

  @override
  String get metricMatched => '一致したリクエスト';

  @override
  String get metricCpc => 'CPC';

  @override
  String get sectionByApp => 'アプリ別';

  @override
  String get filterApp => 'アプリ';

  @override
  String get filterPlatform => 'プラットフォーム';

  @override
  String get filterAll => 'すべて';

  @override
  String appShareSemantics(String app, String amount, String share) {
    return '$app: $amount、収益の $share';
  }

  @override
  String get settingsDataSources => 'データソース';

  @override
  String get settingsPresentation => '表示';

  @override
  String get settingsSecurity => 'セキュリティ';

  @override
  String get settingsData => 'データ';

  @override
  String get customersOpen => '顧客';

  @override
  String get customersTitle => '顧客';

  @override
  String get customerStateActive => '有効';

  @override
  String get customerStateCancelled => '解約済み – 期間中';

  @override
  String get customerStateBillingIssue => '支払いの問題';

  @override
  String get customerStatePaused => '一時停止中';

  @override
  String get customerStateExpired => '期限切れ';

  @override
  String get customerStateOneTime => '買い切りのみ';

  @override
  String get customerTrial => 'トライアル';

  @override
  String get customerWithAccess => 'アクセスあり';

  @override
  String get customerWithoutAccess => 'アクセスなし';

  @override
  String get customerEndingSoon => '7日以内に終了';

  @override
  String get customerReasonVoluntary => '自発的';

  @override
  String get customerReasonBillingError => '支払いエラー';

  @override
  String get customerReasonUnknown => '理由不明';

  @override
  String customerExpiredReason(String reason) {
    return '期限切れ – $reason';
  }

  @override
  String customerUntil(String date) {
    return '$dateまで';
  }

  @override
  String customersLoading(String done, String total) {
    return '顧客を読み込み中：$total 件中 $done 件';
  }

  @override
  String get customersLoadingHint => 'すべての有料顧客を確認すると数値が表示されます。';

  @override
  String get customersEmpty => '条件に一致する顧客はいません。';

  @override
  String get customerFilterState => '状態';

  @override
  String get customerFilterAllStates => 'すべての状態';

  @override
  String get customerSort => '並べ替え';

  @override
  String get customerSortRevenue => '売上';

  @override
  String get customerSortActiveTime => '有効期間';

  @override
  String get customerSortLastPurchase => '最終購入';

  @override
  String get customerSortEndsAt => '終了日が近い順';

  @override
  String get customerSearchHint => '顧客 ID を検索';

  @override
  String customersCount(String count) {
    return '$count 人の顧客';
  }

  @override
  String customerFilterReason(String reason) {
    return '終了：$reason';
  }

  @override
  String customerFilterActive(String range) {
    return '有効期間：$range';
  }

  @override
  String get customerFilterClear => 'フィルタを解除';

  @override
  String customerDays(int count) {
    return '$count 日';
  }

  @override
  String customerMonths(int count) {
    return '$count か月';
  }

  @override
  String get customersReasonsTitle => 'サブスクリプションの終了理由';

  @override
  String get customersActiveTitle => '顧客の有効期間';

  @override
  String get customerBucketUnder1 => '1か月未満';

  @override
  String get customerBucket1to3 => '1〜3か月';

  @override
  String get customerBucket3to12 => '3〜12か月';

  @override
  String get customerBucketOver12 => '12か月超';

  @override
  String get customerWindow30 => '30日';

  @override
  String get customerWindow90 => '90日';

  @override
  String get customerWindow12m => '12か月';

  @override
  String get customerDetailTitle => '顧客';

  @override
  String get customerIdLabel => '顧客 ID';

  @override
  String get customerCopyId => '顧客 ID をコピー';

  @override
  String get customerIdCopied => '顧客 ID をコピーしました';

  @override
  String get customerStatus => '状態';

  @override
  String get customerActiveTime => '有効期間';

  @override
  String get customerRevenue => '売上';

  @override
  String get customerRenewals => '更新回数';

  @override
  String get customerSince => '顧客になった日';

  @override
  String get customerEndsAt => '終了';

  @override
  String get customerCancelledAt => '解約日';

  @override
  String get customerTimeline => 'タイムライン';

  @override
  String get customerSectionSubscription => 'サブスクリプション';

  @override
  String get customerSectionUsage => '利用状況';

  @override
  String get customerLastOpened => '最終起動';

  @override
  String get customerLastSeenCountry => '最後に確認された国';

  @override
  String get customerStoreCountry => '国（ストア）';

  @override
  String get customerAppVersion => 'アプリのバージョン';

  @override
  String get customerUsageAsOf => '更新日時';

  @override
  String get customerUsageLoading => '読み込み中';

  @override
  String get customerUsageFailed => '利用状況を読み込めませんでした';

  @override
  String timelineApp(String version) {
    return 'アプリ $version';
  }

  @override
  String customerTimelinePaymentSemantics(String date, String event, String product, String amount) {
    return '$date：$event、$product、$amount';
  }

  @override
  String timelineStarted(String product) {
    return '$product 開始';
  }

  @override
  String timelineEnded(String product) {
    return '$product 終了';
  }

  @override
  String timelineCancelled(String reason) {
    return '解約（$reason）';
  }

  @override
  String get timelineUncancelled => '解約を取り消し';

  @override
  String timelineExpired(String reason) {
    return '期限切れ（$reason）';
  }

  @override
  String get timelineBillingIssue => '支払いの問題';

  @override
  String timelineProductChange(String from, String to) {
    return '$from から $to に変更';
  }

  @override
  String get timelinePaused => '一時停止';

  @override
  String get customerOpenDashboard => 'RevenueCat で開く';

  @override
  String get customerDashboardDemo => 'デモモードでは利用できません';

  @override
  String get customerDashboardFailed => 'ブラウザを開けませんでした';

  @override
  String get txShowCustomer => '顧客を表示';

  @override
  String customerRowSemantics(String id, String state, String product, String store, String time, String revenue) {
    return '$id、$state、$product、$store、有効期間 $time、売上 $revenue';
  }

  @override
  String customerTileSemantics(String label, String count) {
    return '$label：$count 人';
  }

  @override
  String customerTimelineSemantics(String date, String event) {
    return '$date：$event';
  }

  @override
  String get rcAddProject => 'プロジェクトを追加';

  @override
  String get rcAddAnotherProject => '別のプロジェクトを追加';

  @override
  String get rcReplaceKey => 'キーを置き換える';

  @override
  String get rcEnterKey => 'キーを入力';

  @override
  String get rcKeyDeveloper => 'これはデベロッパーキーです。RevenueWatch にはプロジェクトごとにシークレット API キー（v2）が必要です。';

  @override
  String get rcKeyOtherProject => 'このキーは別のプロジェクトのものです。何も保存されていません。';

  @override
  String get rcRemoveProject => '削除';

  @override
  String rcRemoveProjectTitle(String project) {
    return '$project を削除しますか？';
  }

  @override
  String get rcRemoveProjectBody => 'このプロジェクトのキー、アイコン、指標、取引、顧客がこの端末から削除されます。他のプロジェクトは変わりません。';

  @override
  String rcProjectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count 件のプロジェクト');
    return '$_temp0';
  }

  @override
  String get filterAllProjects => 'すべてのプロジェクト';

  @override
  String get perProject => 'プロジェクト別';

  @override
  String withoutProjects(String projects) {
    return 'プロジェクト $projects を除く';
  }

  @override
  String staleProjects(String projects) {
    return '古いデータ：$projects';
  }

  @override
  String txProjectsPending(String projects) {
    return '確認中：$projects';
  }

  @override
  String get filterNeedsProject => 'ストア、国、商品は単一のプロジェクトを選択した場合のみ絞り込めます。';

  @override
  String approxValue(String value) {
    return '約 $value';
  }

  @override
  String get deltaUnchanged => '変化なし';

  @override
  String get cmpSameTime => '先週の同時刻比';

  @override
  String deltaApproxSemantics(String change, String comparison) {
    return '$change、概算、$comparison';
  }

  @override
  String get todayApproxHint => '今日の比較は概算です。先週の同じ曜日の、表示中の値の時刻までを対象としています。';

  @override
  String get todayApproxAdHint => 'AdMob は時間別の値を提供しないため、AdMob の比較値は時刻に応じた按分で計算しています。';

  @override
  String get overviewBasis => '概要の収益';

  @override
  String overviewBasisInfo(String basis) {
    return 'RevenueCat 分: $basis';
  }

  @override
  String lastWeekUntil(String time) {
    return '先週 $time まで';
  }

  @override
  String get lastWeekFullDay => '先週、終日';

  @override
  String get comparisonValue => '比較値';

  @override
  String get sectionFromIndex => '取引インデックスより';

  @override
  String get indexIncompleteHint => '不完全 – 取引履歴の確認がまだ完了していません';

  @override
  String get countNewPurchases => '新規購入';

  @override
  String get countRenewals => '更新';

  @override
  String get countOneTime => '買い切り購入';

  @override
  String get countOther => 'その他の購入';

  @override
  String get countRefunded => '返金済み';

  @override
  String get sectionTopProducts => '収益上位の商品';

  @override
  String get sectionByProject => 'プロジェクト別';

  @override
  String get sectionLatestPurchases => '今日の最新の購入';

  @override
  String get noPurchasesToday => '今日はまだ購入がありません';
}

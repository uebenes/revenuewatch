// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'RevenueWatch';

  @override
  String get tabRevenueCat => 'RevenueCat';

  @override
  String get tabAdMob => 'AdMob';

  @override
  String get tabTransactions => 'İşlemler';

  @override
  String get tabSettings => 'Ayarlar';

  @override
  String get demoBadge => 'DEMO';

  @override
  String get demoBanner => 'Demo modu – sentetik veriler';

  @override
  String notConnectedTitle(Object source) {
    return '$source bağlı değil';
  }

  @override
  String notConnectedBody(Object source) {
    return 'Rakamlarınızı burada görmek için $source bağlayın.';
  }

  @override
  String get connect => 'Bağla';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get cancel => 'İptal';

  @override
  String get save => 'Kaydet';

  @override
  String get delete => 'Sil';

  @override
  String get close => 'Kapat';

  @override
  String get next => 'İleri';

  @override
  String get skip => 'Atla';

  @override
  String get done => 'Bitti';

  @override
  String asOf(Object time) {
    return 'Durum: $time';
  }

  @override
  String get staleHint => 'Güncelleme başarısız – son kaydedilen veriler gösteriliyor';

  @override
  String get never => 'hiçbir zaman';

  @override
  String get loading => 'Yükleniyor …';

  @override
  String get notAvailable => 'mevcut değil';

  @override
  String get unknownValue => 'bilinmiyor';

  @override
  String get provisional => 'geçici';

  @override
  String get incomplete => 'eksik';

  @override
  String get noData => 'Bu dönem için veri yok';

  @override
  String get periodLabel => 'Dönem';

  @override
  String get resolutionLabel => 'Çözünürlük';

  @override
  String get periodCurrentMonth => 'Bu ay, düne kadar';

  @override
  String get periodLastMonth => 'Geçen ay';

  @override
  String get periodDays30 => 'Son 30 gün';

  @override
  String get periodDays90 => 'Son 90 gün';

  @override
  String periodMonths(int count) {
    return 'Son $count ay';
  }

  @override
  String get resolutionDay => 'Gün';

  @override
  String get resolutionWeek => 'Hafta';

  @override
  String get resolutionMonth => 'Ay';

  @override
  String dateRange(Object end, Object start) {
    return '$start – $end';
  }

  @override
  String get metricGross => 'Brüt gelir';

  @override
  String get metricNet => 'Net (model)';

  @override
  String get metricNewCustomers => 'Yeni müşteriler';

  @override
  String get metricActiveCustomers => 'Aktif müşteriler';

  @override
  String get metricMrr => 'Aylık yinelenen gelir (MRR)';

  @override
  String get metricArr => 'Yıllık yinelenen gelir (ARR)';

  @override
  String get metricSubscriptions => 'Aktif ücretli abonelikler';

  @override
  String get metricChurn => 'Kayıp oranı';

  @override
  String get metricArpu => 'Kullanıcı başına gelir';

  @override
  String get descGross =>
      'İadeler sonrası abonelik ve satın alma gelirleri, rapor para biriminde, RevenueCat\'in bildirdiği şekliyle.';

  @override
  String get descNet =>
      'Tahmin: brüt ÷ (1 + KDV) × (1 − mağaza komisyonu), kayıtlı yüzdelerinizle. Ödeme değildir ve vergi tavsiyesi değildir.';

  @override
  String get descNewCustomers =>
      'Kohort tarihine göre yeni kaydedilen RevenueCat müşterileri. Yükleme sayısı değildir ve yalnızca ödeme yapan kullanıcılar değildir.';

  @override
  String get descActiveCustomers =>
      'Satın almadan bağımsız olarak günlük RevenueCat SDK etkinliği olan benzersiz müşteriler. Yalnızca son 28 tam gün güvenilir şekilde mevcuttur.';

  @override
  String get descMrr =>
      'Her dönemin sonundaki yinelenen abonelik geliri, bir aya göre hesaplanır: yıllık abonelik on ikide bir olarak sayılır. Tek seferlik satın almalar dahil değildir. Brüt, KDV ve mağaza komisyonu düşülmeden önce. Stok değeridir – dönemler boyunca asla toplanmaz.';

  @override
  String get descArr =>
      'MRR × 12: güncel aylık yinelenen geliri bir yıla uyarlar. Bir uyarlamadır, tahmin değildir. Brüt, KDV ve mağaza komisyonu düşülmeden önce. Stok değeridir – dönemler boyunca asla toplanmaz.';

  @override
  String get descSubscriptions =>
      'Her dönemin sonundaki aktif ücretli abonelikler. Stok değeridir; iptal edilen abonelikler erişim bitene kadar aktif kalır.';

  @override
  String get descChurn =>
      'Ücretli aboneliklerdeki net kayıp ÷ dönem başındaki aktif abonelikler × 100. RevenueCat\'in gün, hafta veya ay için kendi oranı – asla günlük oranların ortalaması değildir.';

  @override
  String get descArpu =>
      'Yeni müşteri kohortuna göre 30 günlük ARPU: yeni müşteri başına 0–30. günlerdeki gelir. Olgunlaşmamış kohortlar hariç tutulur.';

  @override
  String get metricAdRevenue => 'Reklam geliri';

  @override
  String get metricEcpm => 'eCPM';

  @override
  String get metricImpressions => 'Gösterimler';

  @override
  String get metricRequests => 'Reklam istekleri';

  @override
  String get metricMatchRate => 'Eşleşme oranı';

  @override
  String get metricShowRate => 'Gösterim oranı';

  @override
  String get metricCtr => 'TO';

  @override
  String get metricAndroidRevenue => 'Android geliri';

  @override
  String get metricIosRevenue => 'iOS geliri';

  @override
  String get descAdRevenue => 'Seçili uygulamaların tahmini AdMob kazançları. Mağaza komisyonu veya KDV düşülmez.';

  @override
  String get descEcpm => 'Dönem toplamlarından hesaplanan 1.000 gösterim başına kazanç (gösterimlere göre ağırlıklı).';

  @override
  String get descImpressions => 'Gerçekten sunulan reklam gösterimleri.';

  @override
  String get descRequests => 'Reklam isteği sayısı.';

  @override
  String get descMatchRate =>
      'Eşleşen istekler ÷ reklam istekleri × 100, toplamlardan hesaplanır – asla oranların ortalaması değildir.';

  @override
  String get descShowRate => 'Gösterimler ÷ eşleşen istekler × 100.';

  @override
  String get descCtr => 'Tıklamalar ÷ gösterimler × 100.';

  @override
  String get descAndroidRevenue => 'Seçili Android uygulamalarının tahmini AdMob kazançları.';

  @override
  String get descIosRevenue => 'Seçili iOS uygulamalarının tahmini AdMob kazançları.';

  @override
  String get metricInfo => 'Bu metrik hakkında';

  @override
  String get window28 => '28 günlük pencere';

  @override
  String excludedPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eksik dönem hariç tutuldu',
      one: '1 eksik dönem hariç tutuldu',
    );
    return '$_temp0';
  }

  @override
  String get chartError => 'Grafik yüklenemedi.';

  @override
  String chartSemantics(Object end, Object last, Object max, Object metric, Object min, Object start) {
    return '$metric, $start – $end. Minimum $min, maksimum $max, son $last.';
  }

  @override
  String get exportCsv => 'CSV dışa aktar';

  @override
  String netModelLabel(Object fee, Object vat) {
    return 'Model · KDV %$vat · mağaza komisyonu %$fee';
  }

  @override
  String get netModelDisclaimer => 'Tahmin – ödeme değildir ve vergi tavsiyesi değildir.';

  @override
  String appsIncluded(Object selected, Object total) {
    return '$total uygulamadan $selected tanesi';
  }

  @override
  String get admobDelay => 'AdMob verileri birkaç saat gecikmeyle gelir; son günler geçicidir.';

  @override
  String admobTimezone(Object tz) {
    return 'Rapor günleri $tz saat diliminde';
  }

  @override
  String backfillProgress(Object percent) {
    return 'Geçmiş yükleniyor … %$percent';
  }

  @override
  String lastCompleteDay(Object date) {
    return 'Son tam gün: $date';
  }

  @override
  String currencyMismatch(Object currency) {
    return 'AdMob tutarları rapor para birimi yerine $currency olarak iletti.';
  }

  @override
  String get newAppsHint => 'AdMob hesabınızdaki yeni uygulamalar henüz dahil değil.';

  @override
  String historyUnavailable(Object date) {
    return '$date öncesi için veri yok';
  }

  @override
  String get mixedBasisHint =>
      'Toplam = kaydedilen abonelik geliri + tahmini reklam geliri. Karma temel, ödeme değildir.';

  @override
  String tzHint(Object tz) {
    return 'AdMob günleri $tz, RevenueCat günleri UTC';
  }

  @override
  String currencyDiffers(Object adCurrency, Object rcCurrency) {
    return 'AdMob tutarları $adCurrency, abonelikler $rcCurrency – toplam oluşturulmaz.';
  }

  @override
  String get basisGross => 'Brüt';

  @override
  String get basisNet => 'Net model';

  @override
  String get firstLoad => 'Verileriniz ilk kez yükleniyor …';

  @override
  String txCoverageComplete(Object time) {
    return 'Tamamen kontrol edildi · $time';
  }

  @override
  String get txCoveragePartial => 'Geçmiş henüz tamamen kontrol edilmedi – arka planda tamamlanıyor';

  @override
  String txScanProgress(Object count) {
    return 'Geçmiş arka planda tamamlanıyor · $count müşteri kontrol edildi';
  }

  @override
  String txScanProgressPayers(Object count) {
    return 'Geçmiş arka planda tamamlanıyor · $count ödeme yapan müşteri kontrol edildi';
  }

  @override
  String txPayersProgress(Object done, Object total) {
    return 'Ödeme yapan müşteriler güncelleniyor · $done/$total';
  }

  @override
  String get txTodayProgress => 'Bugünkü satın almalar yükleniyor';

  @override
  String get syncRunning => 'Senkronize ediliyor …';

  @override
  String get filterToday => 'Bugün';

  @override
  String get filter7 => '7 gün';

  @override
  String get filter30 => '30 gün';

  @override
  String get filterAllStores => 'Tüm mağazalar';

  @override
  String get filterAllTypes => 'Tüm türler';

  @override
  String get filterAllCountries => 'Tüm ülkeler';

  @override
  String get searchHint => 'Ürün, müşteri veya işlem kimliği';

  @override
  String dayHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count ödeme', one: '1 ödeme');
    return '$_temp0 · $sum';
  }

  @override
  String totalHeader(int count, String sum) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count ödeme', one: '1 ödeme');
    return 'Toplam $_temp0 · $sum';
  }

  @override
  String otherCurrencyPlus(Object amount) {
    return '+ $amount';
  }

  @override
  String get noTransactions => 'Bu filtre için işlem yok';

  @override
  String get loadMore => 'Daha fazla yükle';

  @override
  String get eventRenewal => 'Yenileme';

  @override
  String get eventInitial => 'İlk satın alma';

  @override
  String get eventOneTime => 'Tek seferlik satın alma';

  @override
  String get eventChange => 'Ürün değişikliği';

  @override
  String get eventRefund => 'İade';

  @override
  String get eventUnknown => 'Bilinmiyor';

  @override
  String get statusPaid => 'Ödendi';

  @override
  String get statusRefunded => 'İade edildi';

  @override
  String get statusUnknown => 'Durum bilinmiyor';

  @override
  String get storeApple => 'App Store';

  @override
  String get storeGoogle => 'Google Play';

  @override
  String get storeOther => 'Diğer mağaza';

  @override
  String get txDetailTitle => 'İşlem';

  @override
  String get txIdentifiers => 'Kimlikler';

  @override
  String get txId => 'İşlem kimliği';

  @override
  String get txCustomer => 'Müşteri (takma adlı)';

  @override
  String get txProduct => 'Ürün';

  @override
  String get txSubscription => 'Abonelik kimliği';

  @override
  String get txPurchasedAt => 'Satın alındı';

  @override
  String get txExpiresAt => 'Sona eriyor';

  @override
  String get txCountry => 'Ülke';

  @override
  String get txComponents => 'Sağlayıcı tutarları (orijinal para birimi)';

  @override
  String get txGross => 'Brüt';

  @override
  String get txTax => 'Vergi';

  @override
  String get txCommission => 'Komisyon';

  @override
  String get txProceeds => 'Hasılat';

  @override
  String get txNetModel => 'Net model';

  @override
  String get txNetModelUnavailable => 'Yalnızca rapor para birimindeki tutarlar için';

  @override
  String get txSubscriptionState => 'Abonelik (güncel durum)';

  @override
  String get txSubStatus => 'Durum';

  @override
  String get txAutoRenew => 'Otomatik yenileme';

  @override
  String get txAccess => 'Erişim sağlar';

  @override
  String get yes => 'Evet';

  @override
  String get no => 'Hayır';

  @override
  String txIndexAsOf(Object time) {
    return 'Dizin durumu: $time';
  }

  @override
  String get settingsAbout => 'Hakkında';

  @override
  String get rcConnectTitle => 'RevenueCat\'i bağla';

  @override
  String get rcKeyLabel => 'Gizli API anahtarı (v2)';

  @override
  String get rcGuide =>
      'RevenueCat\'te Project settings → API keys bölümünü açın ve Charts & metrics, Customer information, Audiences ve Project configuration için salt okunur erişime sahip yeni bir gizli anahtar (API v2) oluşturun. Anahtar yalnızca cihazınızın güvenli depolamasında saklanır ve yalnızca api.revenuecat.com adresine gönderilir. Bir anahtar tek bir projeye aittir: her ek proje için ayrı bir anahtar oluşturun.';

  @override
  String get rcKeyEmpty => 'Lütfen bir anahtar girin.';

  @override
  String get rcKeyPublic =>
      'Bu, herkese açık bir SDK anahtarı. RevenueWatch gizli bir API anahtarına (v2) ihtiyaç duyar.';

  @override
  String get rcKeyFormat => 'Bu, gizli bir API anahtarına (v2) benzemiyor.';

  @override
  String get rcKeyInvalid => 'Anahtar geçersiz veya yetkisiz';

  @override
  String get rcNoProjects => 'Bu anahtar hiçbir projeye erişemiyor.';

  @override
  String get rcChooseProject => 'Proje seçin';

  @override
  String get rcAudienceHint =>
      'Bu anahtarın Audiences okuma izni yok. İşlemler yine de tamamlanır, ancak Audiences okuma izniyle çok daha hızlı olur.';

  @override
  String get txAudienceHint =>
      'RevenueCat anahtarında Audiences okuma izni olsaydı geçmişin tamamlanması çok daha hızlı olurdu.';

  @override
  String get rcCheck => 'Anahtarı kontrol et';

  @override
  String get rcDisconnect => 'RevenueCat bağlantısını kes';

  @override
  String get rcDisconnectBody =>
      'Tüm projelerin anahtarları kaldırılacak. Tüm projelerin önbellekteki RevenueCat verileri ve işlem dizini geçmiş veri olarak saklansın mı?';

  @override
  String get disconnectKeep => 'Verileri sakla';

  @override
  String get disconnectDelete => 'Verileri sil';

  @override
  String get historicalBadge => 'Bağlantı kesildi – geçmiş veriler';

  @override
  String get rcReauth => 'Anahtar geçersiz – yeniden bağlayın';

  @override
  String get reconnect => 'Yeniden bağla';

  @override
  String get project => 'Proje';

  @override
  String get apiKey => 'API anahtarı';

  @override
  String get reportCurrency => 'Rapor para birimi';

  @override
  String get admobConnectTitle => 'AdMob\'u bağla';

  @override
  String get admobConnectBody =>
      'Google ile oturum açın ve AdMob raporlarına salt okunur erişime izin verin. RevenueWatch\'a şifre girilmez.';

  @override
  String get admobScopeDenied => 'Reklam gelirinizi göstermek için AdMob raporlarına erişim gerekir.';

  @override
  String get admobNoAccount => 'Bu Google hesabı için AdMob hesabı bulunamadı';

  @override
  String admobConfirm(Object currency, Object id, Object tz) {
    return 'Yayıncı $id · $currency · $tz';
  }

  @override
  String get admobChooseApps => 'Dahil edilecek uygulamalar';

  @override
  String get admobMinOneApp => 'En az bir uygulama seçin';

  @override
  String get admobPermissionMissing => 'İzin eksik';

  @override
  String get admobReauth => 'AdMob erişiminin süresi doldu – yeniden bağlayın';

  @override
  String admobAccountSwitch(Object id) {
    return 'Bu Google hesabı başka bir AdMob hesabına ($id) ait. Mevcut AdMob verileri değiştirilsin mi?';
  }

  @override
  String get admobReplace => 'Verileri değiştir';

  @override
  String get admobLocalDisconnect => 'Yerel olarak bağlantı kesildi – Google\'da iptal onaylanmadı';

  @override
  String get googlePermissions => 'Google hesabı izinlerini aç';

  @override
  String get admobDisconnect => 'AdMob bağlantısını kes';

  @override
  String get admobDisconnectBody =>
      'Erişim Google\'da iptal edilecek. Önbellekteki AdMob verileri geçmiş veri olarak saklansın mı?';

  @override
  String get publisherId => 'Yayıncı kimliği';

  @override
  String get currency => 'Para birimi';

  @override
  String get timezone => 'Saat dilimi';

  @override
  String get lastFetch => 'Son alım';

  @override
  String lastError(Object kind, Object time) {
    return 'Son hata: $kind, $time';
  }

  @override
  String get statusConnected => 'Bağlı';

  @override
  String get statusNotConnected => 'Bağlı değil';

  @override
  String get errAuth => 'Yetkilendirme';

  @override
  String get errForbidden => 'İzin';

  @override
  String get errRateLimit => 'Geçici olarak çok fazla istek';

  @override
  String get errNetwork => 'Ağ';

  @override
  String get errServer => 'Sunucu';

  @override
  String get errInvalid => 'Geçersiz yanıt';

  @override
  String get errUnknown => 'Bilinmiyor';

  @override
  String get netModelTitle => 'Net model';

  @override
  String get vatLabel => 'KDV (%)';

  @override
  String get feeLabel => 'Mağaza komisyonu (%)';

  @override
  String get invalidPercent => '0 ile 100 arasında bir değer girin';

  @override
  String get language => 'Dil';

  @override
  String get systemLanguage => 'Sistem dili';

  @override
  String get backgroundRefresh => 'Arka planda yenileme';

  @override
  String get appLock => 'Uygulama kilidi';

  @override
  String get privacyPolicy => 'Gizlilik politikası';

  @override
  String get terms => 'Kullanım koşulları';

  @override
  String get deleteAll => 'Tüm yerel verileri sil';

  @override
  String get deleteAllBody =>
      'Önbellekteki verileri, işlem dizinini, senkronizasyon durumlarını ve tüm erişim anahtarlarını kaldırır. Premium etkin kalır.';

  @override
  String get demoStart => 'Demoyu gör';

  @override
  String get demoEnd => 'Gerçek verileri bağla';

  @override
  String get demoActive => 'Demo modu etkin';

  @override
  String get premium => 'Premium';

  @override
  String get removeAds => 'Reklamları kaldır';

  @override
  String get rateApp => 'Uygulamayı değerlendir';

  @override
  String get sendFeedback => 'Geri bildirim gönder';

  @override
  String get adPrivacyOptions => 'Reklam gizlilik seçenekleri';

  @override
  String get welcomeTitle => 'Tüm uygulama gelirleriniz bir bakışta';

  @override
  String get welcomeBody =>
      'RevenueCat abonelikleri ve AdMob reklam gelirleri – birleşik, salt okunur ve çevrimdışı kullanılabilir.';

  @override
  String get noBackend => 'Kendi sunucumuz yok – verileriniz cihazınızda kalır.';

  @override
  String get onboardingRcBody => 'RevenueCat projenizi salt okunur gizli bir anahtarla bağlayın.';

  @override
  String get onboardingAdBody => 'AdMob hesabınızı Google ile oturum açarak bağlayın.';

  @override
  String get onboardingNeedOne => 'En az bir kaynak bağlayın veya demoyu görün.';

  @override
  String get premiumTitle => 'RevenueWatch Premium';

  @override
  String get premiumBody =>
      'Tek seferlik satın alma, süresiz geçerli. Tüm reklamları kaldırır ve geliştirmeyi destekler. Tüm özellikler ücretsiz kalır.';

  @override
  String buy(Object price) {
    return '$price karşılığında satın al';
  }

  @override
  String get restorePurchases => 'Satın alımları geri yükle';

  @override
  String get purchasePending => 'Satın alma beklemede';

  @override
  String get purchaseThanks => 'Teşekkürler! Premium etkin.';

  @override
  String get nothingToRestore => 'Satın alma bulunamadı';

  @override
  String get purchaseError => 'Satın alma tamamlanamadı. Lütfen daha sonra tekrar deneyin.';

  @override
  String get premiumActive => 'Premium etkin – teşekkürler!';

  @override
  String get priceUnavailable => 'Fiyat şu anda kullanılamıyor';

  @override
  String get lockedTitle => 'RevenueWatch kilitli';

  @override
  String get unlock => 'Kilidi aç';

  @override
  String get unlockReason => 'Gelirlerinizi görmek için kilidi açın';

  @override
  String get feedbackSubject => 'RevenueWatch geri bildirimi';

  @override
  String get networkError => 'Sunucuya bağlantı yok. Lütfen tekrar deneyin.';

  @override
  String get showKey => 'Anahtarı göster';

  @override
  String get hideKey => 'Anahtarı gizle';

  @override
  String get paste => 'Yapıştır';

  @override
  String rcConnectedTo(String project) {
    return '$project projesine bağlı';
  }

  @override
  String get confirm => 'Onayla';

  @override
  String get admobSignIn => 'Google ile oturum aç';

  @override
  String get admobChooseAccount => 'AdMob hesabı';

  @override
  String get admobNoApps => 'Bu AdMob hesabında henüz uygulama yok.';

  @override
  String get admobAuthFailed => 'Google ile oturum açma başarısız. Lütfen tekrar deneyin.';

  @override
  String get admobFirstReport => 'İlk rapor yükleniyor …';

  @override
  String get admobPermissionMissingBody =>
      'Google ile oturum açma başarılı oldu ancak AdMob raporlara erişimi reddetti. Bu Google hesabının AdMob hesabına erişimi olduğunu kontrol edin.';

  @override
  String get admobSettingsTitle => 'AdMob';

  @override
  String get rcSettingsTitle => 'RevenueCat';

  @override
  String get includedApps => 'Dahil edilen uygulamalar';

  @override
  String get lastCompleteDayLabel => 'Son tam gün';

  @override
  String get newBadge => 'Yeni';

  @override
  String get disconnected => 'Bağlantı kesildi';

  @override
  String get googleNotConfigured => 'Bu sürümde Google ile oturum açma yapılandırılmamış (istemci kimliği eksik).';

  @override
  String get saved => 'Kaydedildi';

  @override
  String get filterCurrentMonth => 'Bu ay';

  @override
  String get txNotFound => 'Bu işlem artık dizinde değil.';

  @override
  String get txStore => 'Mağaza';

  @override
  String get txType => 'Olay türü';

  @override
  String get txPaymentStatus => 'Ödeme durumu';

  @override
  String get txAmount => 'Tutar';

  @override
  String get txReportAmount => 'Rapor para birimindeki tutar';

  @override
  String get appearance => 'Görünüm';

  @override
  String get appearanceSystem => 'Sistem';

  @override
  String get appearanceLight => 'Açık';

  @override
  String get appearanceDark => 'Koyu';

  @override
  String deltaUp(String value) {
    return '$value artış';
  }

  @override
  String deltaDown(String value) {
    return '$value düşüş';
  }

  @override
  String deltaFlat(String value) {
    return 'Değişmedi ($value)';
  }

  @override
  String get deltaNoBase => 'Karşılaştırma değeri yok';

  @override
  String splitSemantics(String rc, String ad) {
    return 'RevenueCat $rc, AdMob $ad';
  }

  @override
  String get comparisonUnavailable => 'Karşılaştırma yok';

  @override
  String get periodDays7 => 'Son 7 gün';

  @override
  String get tabOverview => 'Genel bakış';

  @override
  String metaUpdated(String time) {
    return 'Güncellendi $time';
  }

  @override
  String metaStale(String time) {
    return 'Güncel değil · $time itibarıyla';
  }

  @override
  String metaOffline(String time) {
    return 'Çevrimdışı · $time itibarıyla';
  }

  @override
  String get metaUpdating => 'Güncelleniyor …';

  @override
  String get cardToday => 'Bugün';

  @override
  String get cardYesterday => 'Dün';

  @override
  String get cardThisMonth => 'Bu ay';

  @override
  String get cardThisYear => 'Bu yıl';

  @override
  String get cardLastYear => 'Geçen yıl';

  @override
  String get cmpSameWeekday => 'geçen haftanın aynı gününe göre';

  @override
  String get cmpPrev7 => 'önceki 7 güne göre';

  @override
  String get cmpPrevMonthSame => 'geçen ayın aynı dönemine göre';

  @override
  String get cmpPrevMonth => 'önceki aya göre';

  @override
  String get cmpPrevYearSame => 'geçen yılın aynı dönemine göre';

  @override
  String get cmpPrevYear => 'önceki yıla göre';

  @override
  String get sectionPeriods => 'Dönemler';

  @override
  String todayAsOf(String time) {
    return '$time itibarıyla';
  }

  @override
  String otherCurrencyPurchases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count başka para biriminde satın alma',
      one: '+ 1 başka para biriminde satın alma',
    );
    return '$_temp0';
  }

  @override
  String get overviewInfoTitle => 'Bu rakamlar hakkında';

  @override
  String todayTzShort(String tz) {
    return 'AdMob günü: $tz';
  }

  @override
  String get kpiCurrent => 'Güncel';

  @override
  String get kpiCurrentGross => 'Güncel · brüt';

  @override
  String kpiDataUntil(String date) {
    return 'Veriler: $date tarihine kadar';
  }

  @override
  String get windowLast28 => 'Son 28 gün';

  @override
  String get windowArpu30 => '30 günlük ARPU';

  @override
  String get kpiLoadError => 'Yüklenemedi';

  @override
  String get legendPeriod => 'Dönem';

  @override
  String get previousPeriod => 'Önceki dönem';

  @override
  String get statSum => 'Toplam';

  @override
  String statAverage(String unit) {
    return '$unit başına ort.';
  }

  @override
  String get statMax => 'En yüksek';

  @override
  String get statMin => 'En düşük';

  @override
  String get statLast => 'Son değer';

  @override
  String get basisLabel => 'Temel';

  @override
  String get filterLabel => 'Filtre';

  @override
  String get compareLabel => 'Karşılaştırma';

  @override
  String get filterAllProducts => 'Tüm ürünler';

  @override
  String filterChipValue(String name, String value) {
    return '$name: $value';
  }

  @override
  String relMinutes(int n) {
    return '$n dk önce';
  }

  @override
  String relHours(int n) {
    return '$n sa önce';
  }

  @override
  String relDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n gün önce', one: '1 gün önce');
    return '$_temp0';
  }

  @override
  String get txFilterStatus => 'Durum';

  @override
  String get filterAllStatuses => 'Tüm durumlar';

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
    return '$product, $amount, $status, $type, $store, ülke $country, $time';
  }

  @override
  String get tabAnalysis => 'Analiz';

  @override
  String adTodayProvisional(String tz) {
    return 'Geçici · hesap saati $tz';
  }

  @override
  String get metricClicks => 'Tıklamalar';

  @override
  String get metricMatched => 'Eşleşen istekler';

  @override
  String get metricCpc => 'TBM';

  @override
  String get sectionByApp => 'Uygulamaya göre';

  @override
  String get filterApp => 'Uygulama';

  @override
  String get filterPlatform => 'Platform';

  @override
  String get filterAll => 'Tümü';

  @override
  String appShareSemantics(String app, String amount, String share) {
    return '$app: $amount, gelirin $share kadarı';
  }

  @override
  String get settingsDataSources => 'Veri kaynakları';

  @override
  String get settingsPresentation => 'Görünüm';

  @override
  String get settingsSecurity => 'Güvenlik';

  @override
  String get settingsData => 'Veriler';

  @override
  String get customersOpen => 'Müşteriler';

  @override
  String get customersTitle => 'Müşteriler';

  @override
  String get customerStateActive => 'Aktif';

  @override
  String get customerStateCancelled => 'İptal edildi – hâlâ aktif';

  @override
  String get customerStateBillingIssue => 'Ödeme sorunu';

  @override
  String get customerStatePaused => 'Duraklatıldı';

  @override
  String get customerStateExpired => 'Süresi doldu';

  @override
  String get customerStateOneTime => 'Yalnızca tek seferlik satın alma';

  @override
  String get customerTrial => 'Deneme';

  @override
  String get customerWithAccess => 'erişimli';

  @override
  String get customerWithoutAccess => 'erişimsiz';

  @override
  String get customerEndingSoon => '7 gün içinde bitiyor';

  @override
  String get customerReasonVoluntary => 'gönüllü';

  @override
  String get customerReasonBillingError => 'ödeme hatası';

  @override
  String get customerReasonUnknown => 'neden bilinmiyor';

  @override
  String customerExpiredReason(String reason) {
    return 'Süresi doldu – $reason';
  }

  @override
  String customerUntil(String date) {
    return '$date tarihine kadar';
  }

  @override
  String customersLoading(String done, String total) {
    return 'Müşteriler yükleniyor: $done / $total';
  }

  @override
  String get customersLoadingHint => 'Rakamlar, tüm ödeme yapan müşteriler kontrol edildiğinde görünür.';

  @override
  String get customersEmpty => 'Bu filtrelere uyan müşteri yok.';

  @override
  String get customerFilterState => 'Durum';

  @override
  String get customerFilterAllStates => 'Tüm durumlar';

  @override
  String get customerSort => 'Sıralama';

  @override
  String get customerSortRevenue => 'Gelir';

  @override
  String get customerSortActiveTime => 'Aktif süre';

  @override
  String get customerSortLastPurchase => 'Son satın alma';

  @override
  String get customerSortEndsAt => 'En yakın bitiş';

  @override
  String get customerSearchHint => 'Müşteri kimliği ara';

  @override
  String customersCount(String count) {
    return '$count müşteri';
  }

  @override
  String customerFilterReason(String reason) {
    return 'Sona erdi: $reason';
  }

  @override
  String customerFilterActive(String range) {
    return 'Aktif süre: $range';
  }

  @override
  String get customerFilterClear => 'Filtreyi kaldır';

  @override
  String customerDays(int count) {
    return '$count gün';
  }

  @override
  String customerMonths(int count) {
    return '$count ay';
  }

  @override
  String get customersReasonsTitle => 'Abonelikler neden sona erdi';

  @override
  String get customersActiveTitle => 'Müşterilerin aktif süresi';

  @override
  String get customerBucketUnder1 => '< 1 ay';

  @override
  String get customerBucket1to3 => '1–3 ay';

  @override
  String get customerBucket3to12 => '3–12 ay';

  @override
  String get customerBucketOver12 => '> 12 ay';

  @override
  String get customerWindow30 => '30 gün';

  @override
  String get customerWindow90 => '90 gün';

  @override
  String get customerWindow12m => '12 ay';

  @override
  String get customerDetailTitle => 'Müşteri';

  @override
  String get customerIdLabel => 'Müşteri kimliği';

  @override
  String get customerCopyId => 'Müşteri kimliğini kopyala';

  @override
  String get customerIdCopied => 'Müşteri kimliği kopyalandı';

  @override
  String get customerStatus => 'Durum';

  @override
  String get customerActiveTime => 'Aktif süre';

  @override
  String get customerRevenue => 'Gelir';

  @override
  String get customerRenewals => 'Yenilemeler';

  @override
  String get customerSince => 'Müşteri olma tarihi';

  @override
  String get customerEndsAt => 'Bitiş';

  @override
  String get customerCancelledAt => 'İptal tarihi';

  @override
  String get customerTimeline => 'Zaman çizelgesi';

  @override
  String get customerSectionSubscription => 'Abonelik';

  @override
  String get customerSectionUsage => 'Kullanım';

  @override
  String get customerLastOpened => 'Son açılış';

  @override
  String get customerLastSeenCountry => 'Son görüldüğü ülke';

  @override
  String get customerStoreCountry => 'Ülke (mağaza)';

  @override
  String get customerAppVersion => 'Uygulama sürümü';

  @override
  String get customerUsageAsOf => 'Güncellendi';

  @override
  String get customerUsageLoading => 'Yükleniyor';

  @override
  String get customerUsageFailed => 'Kullanım verileri yüklenemedi';

  @override
  String timelineApp(String version) {
    return 'Uygulama $version';
  }

  @override
  String customerTimelinePaymentSemantics(String date, String event, String product, String amount) {
    return '$date: $event, $product, $amount';
  }

  @override
  String timelineStarted(String product) {
    return '$product başladı';
  }

  @override
  String timelineEnded(String product) {
    return '$product sona erdi';
  }

  @override
  String timelineCancelled(String reason) {
    return 'İptal edildi ($reason)';
  }

  @override
  String get timelineUncancelled => 'İptal geri alındı';

  @override
  String timelineExpired(String reason) {
    return 'Süresi doldu ($reason)';
  }

  @override
  String get timelineBillingIssue => 'Ödeme sorunu';

  @override
  String timelineProductChange(String from, String to) {
    return '$from ürününden $to ürününe geçildi';
  }

  @override
  String get timelinePaused => 'Duraklatıldı';

  @override
  String get customerOpenDashboard => 'RevenueCat\'te aç';

  @override
  String get customerDashboardDemo => 'Demo modunda kullanılamaz';

  @override
  String get customerDashboardFailed => 'Tarayıcı açılamadı';

  @override
  String get txShowCustomer => 'Müşteriyi göster';

  @override
  String customerRowSemantics(String id, String state, String product, String store, String time, String revenue) {
    return '$id, $state, $product, $store, $time aktif, gelir $revenue';
  }

  @override
  String customerTileSemantics(String label, String count) {
    return '$label: $count müşteri';
  }

  @override
  String customerTimelineSemantics(String date, String event) {
    return '$date: $event';
  }

  @override
  String get rcAddProject => 'Proje ekle';

  @override
  String get rcAddAnotherProject => 'Başka bir proje ekle';

  @override
  String get rcReplaceKey => 'Anahtarı değiştir';

  @override
  String get rcEnterKey => 'Anahtar gir';

  @override
  String get rcKeyDeveloper =>
      'Bu bir geliştirici anahtarı. RevenueWatch her proje için bir gizli API anahtarı (v2) gerektirir.';

  @override
  String get rcKeyOtherProject => 'Bu anahtar başka bir projeye ait. Hiçbir şey kaydedilmedi.';

  @override
  String get rcRemoveProject => 'Kaldır';

  @override
  String rcRemoveProjectTitle(String project) {
    return '$project kaldırılsın mı?';
  }

  @override
  String get rcRemoveProjectBody =>
      'Bu projenin anahtarı, simgesi, metrikleri, işlemleri ve müşterileri bu cihazdan silinecek. Diğer projeler değişmez.';

  @override
  String rcProjectCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count proje');
    return '$_temp0';
  }

  @override
  String get filterAllProjects => 'Tüm projeler';

  @override
  String get perProject => 'proje bazında';

  @override
  String withoutProjects(String projects) {
    return '$projects projesi hariç';
  }

  @override
  String staleProjects(String projects) {
    return 'Güncel değil: $projects';
  }

  @override
  String txProjectsPending(String projects) {
    return 'Hâlâ kontrol ediliyor: $projects';
  }

  @override
  String get filterNeedsProject => 'Mağaza, ülke ve ürün yalnızca tek bir proje için filtrelenebilir.';

  @override
  String approxValue(String value) {
    return 'yakl. $value';
  }

  @override
  String get deltaUnchanged => 'değişmedi';

  @override
  String get cmpSameTime => 'geçen haftanın aynı saatine göre';

  @override
  String deltaApproxSemantics(String change, String comparison) {
    return '$change, yaklaşık, $comparison';
  }

  @override
  String get todayApproxHint =>
      'Bugünün karşılaştırması yaklaşıktır: geçen haftanın aynı gününü, gösterilen değerin saatine kadar kapsar.';

  @override
  String get todayApproxAdHint =>
      'AdMob saatlik değer sunmadığından AdMob karşılaştırma değeri günün geçen kısmıyla orantılı hesaplanır.';

  @override
  String get overviewBasis => 'Genel bakıştaki gelir';

  @override
  String overviewBasisInfo(String basis) {
    return 'RevenueCat payı: $basis';
  }

  @override
  String lastWeekUntil(String time) {
    return 'Geçen hafta, saat $time itibarıyla';
  }

  @override
  String get lastWeekFullDay => 'Geçen hafta, tüm gün';

  @override
  String get comparisonValue => 'Karşılaştırma değeri';

  @override
  String get sectionFromIndex => 'İşlem dizinine göre';

  @override
  String get indexIncompleteHint => 'eksik – işlem geçmişi henüz tamamen kontrol edilmedi';

  @override
  String get countNewPurchases => 'Yeni satın almalar';

  @override
  String get countRenewals => 'Yenilemeler';

  @override
  String get countOneTime => 'Tek seferlik satın almalar';

  @override
  String get countOther => 'Diğer satın almalar';

  @override
  String get countRefunded => 'İade edilenler';

  @override
  String get sectionTopProducts => 'En çok gelir getiren ürünler';

  @override
  String get sectionByProject => 'Projeye göre';

  @override
  String get sectionLatestPurchases => 'Bugünkü son satın almalar';

  @override
  String get noPurchasesToday => 'Bugün henüz satın alma yok';
}

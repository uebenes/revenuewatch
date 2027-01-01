---
title: "Gizlilik politikası"
description: "RevenueWatch ve bu web sitesi verileri nasıl işler – kendi arka ucu yok, gelir verileri cihazınızda kalır, reklamlar yalnızca ücretsiz sürümde."
---

## 1. Veri sorumlusu

SmartDeer GmbH\
Liesel-Bach-Str. 30\
71034 Böblingen\
Almanya\
E-posta: [info@smartdeer.org](mailto:info@smartdeer.org)

Bu gizlilik politikası, iOS ve Android için RevenueWatch uygulaması ("uygulama") ile revenuewatch.smartdeer.de ve revenuewatch.smartdeer.org web siteleri ("web sitesi") için geçerlidir.

## 2. Özet

- RevenueWatch'un **kendi arka ucu yoktur**. RevenueCat ve AdMob'dan gelen gelir verileriniz doğrudan cihazınız ile ilgili sağlayıcı arasında aktarılır ve yalnızca cihazınızda saklanır. Biz bu verileri almayız.
- Erişim bilgileriniz (RevenueCat gizli anahtarı, Google oturumu) yalnızca cihazınızın güvenli depolama alanında tutulur.
- **Ücretsiz sürüm**, Google AdMob üzerinden reklam gösterir. Kişiselleştirilmiş reklamlar ve izleme yalnızca onayınızla gerçekleşir. **Premium** ile uygulama hiçbir reklam SDK'sı yüklemez.
- Premium satın alımını anonim bir tanımlayıcıyla RevenueCat üzerinden yönetiriz.
- Web sitesi çerez ve izleme kullanmaz.

## 3. Uygulamada veri işleme

### 3.1 RevenueCat bağlantısı

Bir RevenueCat projesi bağladığınızda gizli bir anahtar (salt okunur) ve proje kimliğini girersiniz. Uygulama bunları, projenizin metriklerini ve işlemlerini doğrudan RevenueCat API'si üzerinden almak için kullanır. Veriler yalnızca RevenueCat, Inc.'e aktarılır. Bu işleme için sözleşme tarafınız RevenueCat'tir; RevenueCat hesabınızın koşulları geçerlidir. Müşteri görünümü için uygulama ayrıca ücretli müşterilerinizin aboneliklerini ve abonelik olaylarını (ör. iptal, sona erme, ödeme sorunu) alır. Bu sırada uygulamanızın RevenueCat'te atadığı müşteri kimliğini (`app_user_id`) işler; e-posta adresleri ve abone öznitelikleri saklanmaz. Uygulamada bir müşteriyi açtığınızda uygulama ayrıca bu müşterinin uygulamanızı en son ne zaman, hangi ülkede, hangi uygulama sürümüyle ve hangi platformda (sistem sürümüyle birlikte) açtığını alır. Ülkeden daha kesin bir konum alınmaz.

Her biri kendi gizli anahtarıyla olmak üzere birden fazla RevenueCat projesi bağlayabilirsiniz. Her anahtar yalnızca kendi projesinin sorguları için kullanılır. Bir projeyi kaldırdığınızda uygulama, projenin anahtarını, simgesini ve verilerini cihazınızdan siler.

Uygulama, bir projenin simgesini RevenueCat'in bildirdiği internet adresinden, olası yönlendirmeler dahil (ör. Apple'a ait bir sunucuya), yükler ve cihazınızda saklar. Teknik nedenlerle bu sunucuların işletmecileri IP adresinizi alır. Bu sırada gizli anahtarlar, gelir verileri veya müşteri verileri aktarılmaz.

### 3.2 AdMob bağlantısı

Bir AdMob hesabı bağladığınızda Google ile oturum açar ve uygulamaya salt okunur erişim (`admob.readonly`) verirsiniz. Uygulama bunu, AdMob hesabınızın raporlarını doğrudan AdMob API'si üzerinden almak için kullanır. Oturum açma ve tüm istekler yalnızca cihazınız ile Google arasında gerçekleşir. Hesabı istediğiniz zaman uygulamada ayırabilir veya Google hesabınızda erişimi iptal edebilirsiniz.

### 3.3 Yerel depolama

Uygulama metrikleri, raporları, işlemleri ve ayarları çevrimdışı da kullanılabilmeleri için cihazınızdaki bir veritabanında saklar. Buna, ücretli müşterilerinizin müşteri kimliğini (`app_user_id`), aboneliklerini ve abonelik olaylarını içeren bir müşteri listesi de dahildir. Ayrıntısını açtığınız müşteriler için liste, uygulamanızın son açılışının zamanını, ülkesini, uygulama sürümünü ve platformunu (sistem sürümüyle birlikte) da içerir. Liste cihazdan çıkmaz; yalnızca müşteri ayrıntısında "RevenueCat'te aç" seçeneğini seçtiğinizde tarayıcınız, adresinde müşteri kimliği bulunan RevenueCat panosunu açar. Müşteri listesi, RevenueCat bağlantısını kestiğinizde, "Tüm yerel verileri sil" ile veya uygulamayı kaldırdığınızda silinir. Erişim bilgileri iOS Anahtar Zinciri'nde veya Android Keystore'da tutulur ve cihaz yedeklerinin dışında bırakılır. Ayarlardaki "Tüm yerel verileri sil" seçeneği veya uygulamanın kaldırılması bu verilerin tümünü siler. İsteğe bağlı uygulama kilidi, cihazınızın biyometrisini veya şifresini kullanır; bu sırada hiçbir veri almayız.

Bu işlevlerin sunulmasının hukuki dayanağı kullanım sözleşmesinin ifasıdır (GVKT md. 6 f. 1 b). Veriler cihazınızdan yalnızca ilgili sağlayıcıya doğru çıktığından, SmartDeer GmbH gelir verilerinizin veya erişim bilgilerinizin hiçbirini işlemez.

### 3.4 Ücretsiz sürümde reklam (Google AdMob)

Ücretsiz sürüm bir reklam bandı gösterir. Bunun için Google Ireland Limited, Gordon House, Barrow Street, Dublin 4, İrlanda ("Google") tarafından sunulan Google Mobile Ads SDK'sını kullanırız.

- **Onay:** İlk reklamdan önce uygulama, Google'ın User Messaging Platform'u (UMP) aracılığıyla onayınızı ister (AEA, Birleşik Krallık ve İsviçre'de). iOS'ta uygulama ayrıca App Tracking Transparency (ATT) aracılığıyla reklam kimliğinin (IDFA) kullanılıp kullanılamayacağını sorar. Seçiminizi istediğiniz zaman ayarlarda "Reklam gizlilik seçenekleri" altından veya iOS ayarlarından değiştirebilirsiniz.
- **İşlenen veriler:** IP adresi (ve buradan türetilen yaklaşık konum), cihaz ve uygulama bilgileri, reklamlarla etkileşimler, SDK'nın tanılama verileri ve – yalnızca onayınızla – cihazınızın reklam kimliği (IDFA veya Google reklam kimliği).
- **Amaçlar:** reklamların sunulması ve ölçülmesi, onayla kişiselleştirilmiş reklam, dolandırıcılık ve kötüye kullanımın önlenmesi.
- **Hukuki dayanaklar:** cihazınızdaki bilgilere erişim ve kişiselleştirilmiş reklam için onayınız (TDDDG § 25 f. 1, GVKT md. 6 f. 1 a). Onay olmadan Google kişiselleştirilmemiş veya sınırlı reklamlar gösterebilir; bunun için teknik olarak gerekli işleme, ücretsiz sürümü reklamla finanse etmeye yönelik meşru menfaatimize dayanır (GVKT md. 6 f. 1 f).
- Gelir verileriniz, erişim bilgileriniz veya kendi RevenueCat ve AdMob hesaplarınızın tanımlayıcıları reklam sistemine **aktarılmaz**.

Google verilerin bir kısmını kendi sorumluluğunda işler. Daha fazla bilgi: [policies.google.com/privacy](https://policies.google.com/privacy) ve [policies.google.com/technologies/partner-sites](https://policies.google.com/technologies/partner-sites).

### 3.5 Premium satın alma (RevenueCat)

Premium, App Store veya Google Play üzerinden tek seferlik bir satın almadır. Satın alımı yönetmek için RevenueCat, Inc., 1032 E Brandon Blvd #3003, Brandon, FL 33511, ABD'yi, sizin RevenueCat projenizden bağımsız, bize ait ayrı bir projede kullanırız. Bu sırada rastgele, anonim bir uygulama kullanıcı kimliği, mağazanın satın alma makbuzları ve uygulama sürümü, işletim sistemi ve mağaza ülkesi gibi teknik bilgiler işlenir. Adınızı veya e-posta adresinizi almayız. Ödemenin kendisi Apple veya Google tarafından yürütülür. Hukuki dayanak sözleşmenin ifasıdır (GVKT md. 6 f. 1 b). RevenueCat bizim adımıza veri işleyen olarak hareket eder.

### 3.6 Geri bildirim

Uygulamada "Geri bildirim gönder" seçeneğini seçerseniz e-posta uygulamanız, uygulama sürümü, platform ve dil bilgilerini içeren hazır bir mesajla açılır. Yalnızca gerçekten gönderdiğiniz içeriği alır ve talebinizi işlemek için kullanırız (GVKT md. 6 f. 1 f). Saklama yükümlülüğü yoksa e-postaları işlem tamamlandığında sileriz.

## 4. Web sitesi

Web sitesi IONOS SE, Elgendorfer Str. 57, 56410 Montabaur, Almanya tarafından barındırılır. Her sayfa çağrısında web sunucusu bağlantı verilerini otomatik olarak işler: IP adresi, tarih ve saat, çağrılan adres, aktarılan veri miktarı, durum kodu, yönlendiren adres ve tarayıcı kimliği. Bu, web sitesini sunmak ve güvenliğini sağlamak için gereklidir (GVKT md. 6 f. 1 f). IONOS bu kayıtları kısa süre sonra otomatik olarak siler veya anonimleştirir. IONOS bizim adımıza veri işleyen olarak hareket eder.

Web sitesi çerez kullanmaz, analiz veya izleme hizmetleri kullanmaz ve üçüncü taraflardan içerik yüklemez. Yazı tipleri kendi sunucumuzdan sunulur.

## 5. Üçüncü ülkelere aktarım

Google ve RevenueCat verileri ABD'ye aktarabilir. Dayanak, ilgili sağlayıcı sertifikalıysa EU-U.S. Data Privacy Framework, aksi hâlde Avrupa Komisyonu'nun standart sözleşme maddeleridir (GVKT md. 46 f. 2 c).

## 6. Saklama süresi

- Uygulamadaki veriler: bağlantıyı ayırana, verileri ayarlardan silene veya uygulamayı kaldırana kadar.
- Premium satın alma: satın alma geçerli olduğu ve yasal saklama yükümlülükleri bulunduğu sürece.
- Reklam: Google'ın sürelerine göre; onayınızı istediğiniz zaman geri alabilirsiniz.
- Web sitesinin sunucu kayıtları: IONOS'ta birkaç gün.

## 7. Haklarınız

Erişim (GVKT md. 15), düzeltme (GVKT md. 16), silme (GVKT md. 17), işlemenin kısıtlanması (GVKT md. 18) ve veri taşınabilirliği (GVKT md. 20) haklarına sahipsiniz. Verdiğiniz onayı istediğiniz zaman ileriye dönük olarak geri alabilirsiniz (GVKT md. 7 f. 3); uygulamada "Reklam gizlilik seçenekleri" üzerinden.

Verileri meşru menfaatlere dayanarak işlediğimiz durumlarda (GVKT md. 6 f. 1 f), özel durumunuzdan kaynaklanan nedenlerle istediğiniz zaman itiraz edebilirsiniz (GVKT md. 21).

Haklarınızı kullanmak için [info@smartdeer.org](mailto:info@smartdeer.org) adresine bir e-posta göndermeniz yeterlidir. Uygulama verilerinizi almadığımız için bunlar hakkında bilgi veremeyiz; bunları istediğiniz zaman uygulamada kendiniz görüntüleyebilir ve silebilirsiniz.

Ayrıca bir veri koruma denetim makamına, örneğin Baden-Württemberg Eyaleti Veri Koruma ve Bilgi Edinme Özgürlüğü Görevlisi'ne şikâyette bulunma hakkına sahipsiniz.

GVKT md. 22 anlamında otomatik karar verme yapılmaz. Uygulama 16 yaşından küçük çocuklara yönelik değildir.

"GVKT", AB Genel Veri Koruma Tüzüğü'nü (GDPR) ifade eder.

## 8. Değişiklikler

Uygulama, web sitesi veya hukuki durum değiştiğinde bu gizlilik politikasını güncelleriz. Burada yayımlanan sürüm geçerlidir.

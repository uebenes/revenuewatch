---
title: "Polityka prywatności"
description: "Jak RevenueWatch i ta strona przetwarzają dane – bez własnego backendu, dane o przychodach zostają na Twoim urządzeniu, reklamy tylko w wersji bezpłatnej."
---

## 1. Administrator

SmartDeer GmbH\
Liesel-Bach-Str. 30\
71034 Böblingen\
Niemcy\
E-mail: [info@smartdeer.org](mailto:info@smartdeer.org)

Niniejsza polityka prywatności dotyczy aplikacji RevenueWatch na iOS i Androida („aplikacja”) oraz stron revenuewatch.smartdeer.de i revenuewatch.smartdeer.org („strona”).

## 2. Najważniejsze w skrócie

- RevenueWatch **nie ma własnego backendu**. Twoje dane o przychodach z RevenueCat i AdMob są przesyłane bezpośrednio między Twoim urządzeniem a danym dostawcą i przechowywane wyłącznie na Twoim urządzeniu. My ich nie otrzymujemy.
- Twoje dane dostępowe (klucz tajny RevenueCat, logowanie Google) są przechowywane wyłącznie w bezpiecznym magazynie Twojego urządzenia.
- **Wersja bezpłatna** wyświetla reklamy za pośrednictwem Google AdMob. Reklamy spersonalizowane i śledzenie odbywają się wyłącznie za Twoją zgodą. W wersji **Premium** aplikacja nie ładuje żadnego SDK reklamowego.
- Zakupem Premium zarządzamy przez RevenueCat przy użyciu anonimowego identyfikatora.
- Strona nie używa plików cookie ani śledzenia.

## 3. Przetwarzanie danych w aplikacji

### 3.1 Połączenie z RevenueCat

Łącząc projekt RevenueCat, wpisujesz klucz tajny (tylko do odczytu) i identyfikator projektu. Aplikacja używa ich do pobierania wskaźników i transakcji Twojego projektu bezpośrednio przez API RevenueCat. Dane są przesyłane wyłącznie do RevenueCat, Inc. W zakresie tego przetwarzania RevenueCat jest Twoim kontrahentem; obowiązują warunki Twojego konta RevenueCat. Na potrzeby widoku klientów aplikacja pobiera także subskrypcje i zdarzenia subskrypcji (np. anulowanie, wygaśnięcie, problem z płatnością) Twoich płacących klientów. Przetwarza przy tym identyfikator klienta (`app_user_id`), który Twoja aplikacja nadaje w RevenueCat; adresy e-mail i atrybuty subskrybentów nie są zapisywane. Gdy otwierasz klienta w aplikacji, pobiera ona dodatkowo informację, kiedy ten klient ostatnio otworzył Twoją aplikację, w jakim kraju, w jakiej wersji aplikacji i na jakiej platformie (wraz z wersją systemu). Lokalizacja dokładniejsza niż kraj nie jest pobierana.

Możesz połączyć kilka projektów RevenueCat, każdy z własnym kluczem tajnym. Każdy klucz jest używany wyłącznie do zapytań dotyczących jego projektu. Jeśli usuniesz projekt, aplikacja skasuje z Twojego urządzenia jego klucz, ikonę i dane.

Aplikacja pobiera ikonę projektu z adresu internetowego podanego przez RevenueCat, w tym przez ewentualne przekierowania (np. na serwer Apple), i zapisuje ją na Twoim urządzeniu. Ze względów technicznych operatorzy tych serwerów otrzymują Twój adres IP. Klucze tajne, dane o przychodach ani dane klientów nie są przy tym przesyłane.

### 3.2 Połączenie z AdMob

Łącząc konto AdMob, logujesz się przez Google i udzielasz aplikacji dostępu tylko do odczytu (`admob.readonly`). Aplikacja używa go do pobierania raportów Twojego konta AdMob bezpośrednio przez API AdMob. Logowanie i wszystkie zapytania odbywają się wyłącznie między Twoim urządzeniem a Google. W każdej chwili możesz rozłączyć konto w aplikacji lub cofnąć dostęp na swoim koncie Google.

### 3.3 Przechowywanie lokalne

Aplikacja zapisuje wskaźniki, raporty, transakcje i ustawienia w bazie danych na Twoim urządzeniu, aby były dostępne także offline. Obejmuje to listę klientów z identyfikatorem klienta (`app_user_id`), subskrypcjami i zdarzeniami subskrypcji Twoich płacących klientów. W przypadku klientów, których szczegóły zostały przez Ciebie otwarte, zawiera ona także czas, kraj, wersję aplikacji i platformę (wraz z wersją systemu) ostatniego otwarcia Twojej aplikacji. Lista nie opuszcza urządzenia; tylko gdy w szczegółach klienta wybierzesz „Otwórz w RevenueCat”, przeglądarka otworzy panel RevenueCat z identyfikatorem klienta w adresie. Lista klientów jest usuwana po odłączeniu RevenueCat, opcją „Usuń wszystkie dane lokalne” lub przez odinstalowanie aplikacji. Dane dostępowe są przechowywane w pęku kluczy iOS lub Android Keystore i wyłączone z kopii zapasowych urządzenia. Opcja „Usuń wszystkie dane lokalne” w ustawieniach lub odinstalowanie aplikacji usuwa wszystkie te dane. Opcjonalna blokada aplikacji korzysta z biometrii lub kodu Twojego urządzenia; nie otrzymujemy przy tym żadnych danych.

Podstawą prawną udostępniania tych funkcji jest wykonanie umowy o korzystanie (art. 6 ust. 1 lit. b RODO). Ponieważ dane opuszczają Twoje urządzenie wyłącznie w kierunku danego dostawcy, SmartDeer GmbH nie przetwarza żadnych Twoich danych o przychodach ani danych dostępowych.

### 3.4 Reklamy w wersji bezpłatnej (Google AdMob)

Wersja bezpłatna wyświetla baner reklamowy. Korzystamy w tym celu z Google Mobile Ads SDK firmy Google Ireland Limited, Gordon House, Barrow Street, Dublin 4, Irlandia („Google”).

- **Zgoda:** przed pierwszą reklamą aplikacja prosi o Twoją zgodę za pomocą User Messaging Platform (UMP) Google (w EOG, Wielkiej Brytanii i Szwajcarii). Na iOS aplikacja dodatkowo pyta za pomocą App Tracking Transparency (ATT), czy może używać identyfikatora reklamowego (IDFA). Swój wybór możesz w każdej chwili zmienić w ustawieniach w sekcji „Opcje prywatności reklam” lub w ustawieniach iOS.
- **Przetwarzane dane:** adres IP (i ustalona na jego podstawie przybliżona lokalizacja), informacje o urządzeniu i aplikacji, interakcje z reklamami, dane diagnostyczne SDK oraz – wyłącznie za Twoją zgodą – identyfikator reklamowy Twojego urządzenia (IDFA lub identyfikator reklamowy Google).
- **Cele:** wyświetlanie i pomiar reklam, reklamy spersonalizowane za zgodą, zapobieganie oszustwom i nadużyciom.
- **Podstawy prawne:** Twoja zgoda na dostęp do informacji na urządzeniu i na reklamy spersonalizowane (§ 25 ust. 1 TDDDG, art. 6 ust. 1 lit. a RODO). Bez zgody Google może wyświetlać reklamy niespersonalizowane lub ograniczone; technicznie niezbędne do tego przetwarzanie opiera się na naszym prawnie uzasadnionym interesie w finansowaniu wersji bezpłatnej z reklam (art. 6 ust. 1 lit. f RODO).
- Twoje dane o przychodach, dane dostępowe ani identyfikatory Twoich własnych kont RevenueCat i AdMob **nie** są przekazywane do systemu reklamowego.

Część danych Google przetwarza na własną odpowiedzialność. Więcej informacji: [policies.google.com/privacy](https://policies.google.com/privacy) oraz [policies.google.com/technologies/partner-sites](https://policies.google.com/technologies/partner-sites).

### 3.5 Zakup Premium (RevenueCat)

Premium to jednorazowy zakup przez App Store lub Google Play. Do zarządzania zakupem używamy RevenueCat, Inc., 1032 E Brandon Blvd #3003, Brandon, FL 33511, USA, w ramach własnego projektu, niezależnego od Twojego projektu RevenueCat. Przetwarzane są losowy, anonimowy identyfikator użytkownika aplikacji, potwierdzenia zakupu ze sklepu oraz dane techniczne, takie jak wersja aplikacji, system operacyjny i kraj sklepu. Nie otrzymujemy Twojego imienia i nazwiska ani adresu e-mail. Samą płatność obsługuje Apple lub Google. Podstawą prawną jest wykonanie umowy (art. 6 ust. 1 lit. b RODO). RevenueCat działa jako nasz podmiot przetwarzający.

### 3.6 Opinie

Jeśli w aplikacji wybierzesz „Wyślij opinię”, otworzy się Twoja aplikacja pocztowa z przygotowaną wiadomością zawierającą wersję aplikacji, platformę i język. Otrzymujemy tylko to, co faktycznie wyślesz, i wykorzystujemy to do obsługi Twojego zgłoszenia (art. 6 ust. 1 lit. f RODO). Wiadomości usuwamy po ich załatwieniu, o ile nie obowiązują nas obowiązki przechowywania.

## 4. Strona internetowa

Strona jest hostowana przez IONOS SE, Elgendorfer Str. 57, 56410 Montabaur, Niemcy. Przy każdym wywołaniu strony serwer automatycznie przetwarza dane połączenia: adres IP, datę i godzinę, wywołany adres, ilość przesłanych danych, kod statusu, adres odsyłający i identyfikator przeglądarki. Jest to niezbędne do udostępnienia strony i zapewnienia jej bezpieczeństwa (art. 6 ust. 1 lit. f RODO). IONOS automatycznie usuwa lub anonimizuje te logi po krótkim czasie. IONOS działa jako nasz podmiot przetwarzający.

Strona nie używa plików cookie ani usług analitycznych czy śledzących i nie ładuje treści stron trzecich. Czcionki są dostarczane z naszego własnego serwera.

## 5. Przekazywanie do państw trzecich

Google i RevenueCat mogą przekazywać dane do USA. Podstawą jest EU-U.S. Data Privacy Framework, o ile dany dostawca posiada certyfikację, a w pozostałych przypadkach standardowe klauzule umowne Komisji Europejskiej (art. 46 ust. 2 lit. c RODO).

## 6. Okres przechowywania

- Dane w aplikacji: do momentu rozłączenia źródła, usunięcia danych w ustawieniach lub odinstalowania aplikacji.
- Zakup Premium: dopóki zakup jest ważny i obowiązują ustawowe obowiązki przechowywania.
- Reklamy: zgodnie z okresami Google; zgodę możesz w każdej chwili wycofać.
- Logi serwera strony: kilka dni w IONOS.

## 7. Twoje prawa

Przysługuje Ci prawo dostępu (art. 15 RODO), sprostowania (art. 16 RODO), usunięcia (art. 17 RODO), ograniczenia przetwarzania (art. 18 RODO) i przenoszenia danych (art. 20 RODO). Udzieloną zgodę możesz w każdej chwili wycofać ze skutkiem na przyszłość (art. 7 ust. 3 RODO); w aplikacji za pomocą „Opcji prywatności reklam”.

Jeżeli przetwarzamy dane na podstawie prawnie uzasadnionych interesów (art. 6 ust. 1 lit. f RODO), możesz w każdej chwili wnieść sprzeciw z przyczyn związanych z Twoją szczególną sytuacją (art. 21 RODO).

Aby skorzystać ze swoich praw, wystarczy wysłać e-mail na adres [info@smartdeer.org](mailto:info@smartdeer.org). Ponieważ nie otrzymujemy danych z Twojej aplikacji, nie możemy udzielić o nich informacji; możesz je w każdej chwili przejrzeć i usunąć samodzielnie w aplikacji.

Masz także prawo wniesienia skargi do organu nadzorczego ds. ochrony danych, na przykład do Pełnomocnika ds. Ochrony Danych i Wolności Informacji Badenii-Wirtembergii.

Nie podejmujemy zautomatyzowanych decyzji w rozumieniu art. 22 RODO. Aplikacja nie jest przeznaczona dla dzieci poniżej 16 roku życia.

## 8. Zmiany

Aktualizujemy niniejszą politykę prywatności, gdy zmienia się aplikacja, strona lub stan prawny. Obowiązuje wersja opublikowana tutaj.

---
title: "Privacy policy"
description: "How RevenueWatch and this website handle data – no backend of our own, revenue data stays on your device, ads only in the free version."
---

## 1. Controller

SmartDeer GmbH\
Liesel-Bach-Str. 30\
71034 Böblingen\
Germany\
Email: [info@smartdeer.org](mailto:info@smartdeer.org)

This privacy policy applies to the RevenueWatch app for iOS and Android ("app") and to the websites revenuewatch.smartdeer.de and revenuewatch.smartdeer.org ("website").

## 2. Summary

- RevenueWatch has **no backend of its own**. Your revenue data from RevenueCat and AdMob is transferred directly between your device and the respective provider and stored only on your device. We do not receive it.
- Your credentials (RevenueCat secret key, Google sign-in) are kept only in your device's secure storage.
- The **free version** shows ads via Google AdMob. Personalised ads and tracking only happen with your consent. With **Premium**, the app does not load any ad SDK.
- We manage the Premium purchase through RevenueCat using an anonymous identifier.
- The website sets no cookies and uses no tracking.

## 3. Data processing in the app

### 3.1 Connection to RevenueCat

When you connect a RevenueCat project, you enter a secret key (read-only) and the project ID. The app uses them to fetch metrics and transactions of your project directly from the RevenueCat API. The data is transferred exclusively to RevenueCat, Inc. For this processing, RevenueCat is your contractual partner; the terms of your RevenueCat account apply. For the customer view, the app also fetches the subscriptions and subscription events (e.g. cancellation, expiration, billing issue) of your paying customers. In doing so it processes the customer ID (`app_user_id`) that your app assigns in RevenueCat; email addresses and subscriber attributes are not stored. When you open a customer in the app, it also fetches when that customer last opened your app, in which country, with which app version and on which platform (including system version). No location more precise than the country is fetched.

You can connect several RevenueCat projects, each with its own secret key. Each key is only used for requests to its own project. If you remove a project, the app deletes its key, icon and data from your device.

The app loads a project's icon from the internet address that RevenueCat provides for it, including any redirects (e.g. to a server operated by Apple), and stores it on your device. For technical reasons, the operators of these servers receive your IP address. Secret keys, revenue data or customer data are not transmitted in the process.

### 3.2 Connection to AdMob

When you connect an AdMob account, you sign in with Google and grant the app read-only access (`admob.readonly`). The app uses it to fetch the reports of your AdMob account directly from the AdMob API. Sign-in and all requests take place exclusively between your device and Google. You can disconnect the account in the app or revoke access in your Google account at any time.

### 3.3 Local storage

The app stores metrics, reports, transactions and settings in a database on your device so they are available offline. This includes a customer list with the customer ID (`app_user_id`), subscriptions and subscription events of your paying customers. For customers whose detail view you have opened, it also contains the time, country, app version and platform (including system version) of the last time they opened your app. It does not leave the device; only when you choose "Open in RevenueCat" in the customer detail does your browser open the RevenueCat dashboard with the customer ID in the address. The customer list is deleted when you disconnect RevenueCat, with "Delete all local data", or by uninstalling the app. Credentials are kept in the iOS Keychain or Android Keystore and are excluded from device backups. "Delete all local data" in the settings, or uninstalling the app, removes all of this data. The optional app lock uses your device's biometrics or passcode; we receive no data from it.

The legal basis for providing these functions is the performance of the user agreement (Art. 6(1)(b) GDPR). Since the data only leaves your device towards the respective provider, SmartDeer GmbH does not process any of your revenue data or credentials.

### 3.4 Ads in the free version (Google AdMob)

The free version shows a banner ad. For this we use the Google Mobile Ads SDK of Google Ireland Limited, Gordon House, Barrow Street, Dublin 4, Ireland ("Google").

- **Consent:** Before the first ad, the app asks for your consent via Google's User Messaging Platform (UMP) (in the EEA, the UK and Switzerland). On iOS, the app additionally asks via App Tracking Transparency (ATT) whether the advertising identifier (IDFA) may be used. You can change your choice at any time in the settings under "Ad privacy options" or in the iOS settings.
- **Data processed:** IP address (and an approximate location derived from it), device and app information, interactions with ads, diagnostic data of the SDK and – only with your consent – your device's advertising ID (IDFA or Google advertising ID).
- **Purposes:** delivering and measuring ads, personalised ads with consent, preventing fraud and abuse.
- **Legal bases:** your consent for accessing information on your device and for personalised ads (Section 25(1) TDDDG, Art. 6(1)(a) GDPR). Without consent, Google can serve non-personalised or limited ads; the processing technically required for this is based on our legitimate interest in financing the free version through advertising (Art. 6(1)(f) GDPR).
- Your revenue data, credentials or identifiers of your own RevenueCat and AdMob accounts are **not** passed to the ad system.

Google processes some of the data under its own responsibility. More information: [policies.google.com/privacy](https://policies.google.com/privacy) and [policies.google.com/technologies/partner-sites](https://policies.google.com/technologies/partner-sites).

### 3.5 Premium purchase (RevenueCat)

Premium is a one-time purchase via the App Store or Google Play. To manage the purchase we use RevenueCat, Inc., 1032 E Brandon Blvd #3003, Brandon, FL 33511, USA, in a separate project of our own that is independent of your RevenueCat project. This involves a random, anonymous app user ID, the store's purchase receipts and technical details such as app version, operating system and store country. We do not receive your name or email address. Payment itself is handled by Apple or Google. The legal basis is the performance of the contract (Art. 6(1)(b) GDPR). RevenueCat acts as our processor.

### 3.6 Feedback

If you choose "Send feedback" in the app, your email app opens with a prepared message containing the app version, platform and language. We only receive what you actually send and use it to handle your request (Art. 6(1)(f) GDPR). We delete emails once they have been dealt with, unless retention obligations apply.

## 4. Website

The website is hosted by IONOS SE, Elgendorfer Str. 57, 56410 Montabaur, Germany. Whenever a page is requested, the web server automatically processes connection data: IP address, date and time, requested address, amount of data transferred, status code, referrer and browser identifier. This is necessary to deliver the website and keep it secure (Art. 6(1)(f) GDPR). IONOS automatically deletes or anonymises these logs after a short time. IONOS acts as our processor.

The website sets no cookies, uses no analytics or tracking services and loads no content from third parties. Fonts are served from our own server.

## 5. Transfers to third countries

Google and RevenueCat may transfer data to the USA. The basis is the EU-U.S. Data Privacy Framework where the respective provider is certified, and otherwise the European Commission's standard contractual clauses (Art. 46(2)(c) GDPR).

## 6. Retention

- Data in the app: until you disconnect, delete the data in the settings or uninstall the app.
- Premium purchase: as long as the purchase is valid and statutory retention obligations apply.
- Ads: according to Google's retention periods; you can withdraw your consent at any time.
- Website server logs: a few days at IONOS.

## 7. Your rights

You have the right of access (Art. 15 GDPR), rectification (Art. 16 GDPR), erasure (Art. 17 GDPR), restriction of processing (Art. 18 GDPR) and data portability (Art. 20 GDPR). You can withdraw consent at any time with effect for the future (Art. 7(3) GDPR); in the app via "Ad privacy options".

Where we process data on the basis of legitimate interests (Art. 6(1)(f) GDPR), you can object at any time on grounds relating to your particular situation (Art. 21 GDPR).

To exercise your rights, simply send an email to [info@smartdeer.org](mailto:info@smartdeer.org). As we do not receive your app data, we cannot provide information about it; you can view and delete it yourself in the app at any time.

You also have the right to lodge a complaint with a data protection supervisory authority, for example the State Commissioner for Data Protection and Freedom of Information of Baden-Württemberg.

No automated decision-making within the meaning of Art. 22 GDPR takes place. The app is not directed at children under 16.

## 8. Changes

We update this privacy policy when the app, the website or the legal situation changes. The version published here applies.

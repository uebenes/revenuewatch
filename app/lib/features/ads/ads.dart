/// Werbung und Einwilligung (ads-consent, design D12): UMP-Einwilligung vor
/// der ersten Werbeanfrage, lazy Initialisierung nur für Free-Nutzer,
/// fester Standardbanner (320×50) im Shell-Slot. „Werbung entfernen“ gibt es
/// nur in den Einstellungen, nicht am Banner (keine Fehlklicks auf die Anzeige).
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../app/connectivity.dart';
import '../../app/providers.dart';
import '../../core/log.dart';
import '../../core/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../onboarding/onboarding.dart';
import '../premium/premium.dart';

/// Banner-Ad-Units per `--dart-define`; Debug-Builds nutzen Googles Test-Units.
const _bannerAndroid = String.fromEnvironment('ADMOB_BANNER_ANDROID');
const _bannerIos = String.fromEnvironment('ADMOB_BANNER_IOS');
const _testBannerAndroid = 'ca-app-pub-3940256099942544/9214589741';
const _testBannerIos = 'ca-app-pub-3940256099942544/2435281174';

/// UMP-Debug: EWR simulieren (`--dart-define=UMP_DEBUG_EEA=true`) und Gerät
/// als Testgerät markieren (`UMP_TEST_DEVICE=<Hash aus dem Log>`).
const _umpDebugEea = bool.fromEnvironment('UMP_DEBUG_EEA');
const _umpTestDevice = String.fromEnvironment('UMP_TEST_DEVICE');

String bannerUnitId({bool? debug, bool? ios}) {
  final isIos = ios ?? Platform.isIOS;
  final configured = isIos ? _bannerIos : _bannerAndroid;
  if ((debug ?? kDebugMode) || configured.isEmpty) {
    return (debug ?? kDebugMode) ? (isIos ? _testBannerIos : _testBannerAndroid) : '';
  }
  return configured;
}

/// Ein geladener Banner (Widget mit fester Größe) plus Freigabe.
class LoadedBanner {
  LoadedBanner({required this.widget, required this.height, required this.dispose});
  final Widget widget;
  final double height;
  final VoidCallback dispose;
}

/// Plattformzugriff (in Tests ersetzt).
abstract class AdsPlatform {
  /// Banner-Unit für diesen Build vorhanden; sonst keine Werbung, keine
  /// Einwilligungsabfrage und kein SDK-Start.
  bool get configured;

  /// Einwilligung einholen (zeigt das UMP-Formular nur, wenn nötig) und
  /// melden, ob Werbung angefragt werden darf.
  Future<bool> gatherConsent();

  /// Ads-SDK initialisieren (nur nach Einwilligung, nur für Free-Nutzer).
  Future<void> initialize();

  Future<bool> privacyOptionsRequired();
  Future<void> showPrivacyOptions();

  /// Lädt einen Banner für die Breite oder null (kein Ad, Fehler).
  Future<LoadedBanner?> loadBanner(int width);
}

class GoogleAdsPlatform implements AdsPlatform {
  @override
  bool get configured => bannerUnitId().isNotEmpty;

  @override
  Future<bool> gatherConsent() async {
    final done = Completer<void>();
    final params = ConsentRequestParameters(
      consentDebugSettings: _umpDebugEea || _umpTestDevice.isNotEmpty
          ? ConsentDebugSettings(
              debugGeography: _umpDebugEea ? DebugGeography.debugGeographyEea : null,
              testIdentifiers: _umpTestDevice.isEmpty ? null : [_umpTestDevice],
            )
          : null,
    );
    ConsentInformation.instance.requestConsentInfoUpdate(
      params,
      () => ConsentForm.loadAndShowConsentFormIfRequired((err) {
        if (err != null) AppLog.error('UMP-Formular', err.errorCode);
        if (!done.isCompleted) done.complete();
      }),
      (err) {
        AppLog.error('UMP-Aktualisierung', err.errorCode);
        if (!done.isCompleted) done.complete();
      },
    );
    await done.future;
    // Auch bei Fehlern gilt die zuletzt gespeicherte Einwilligung.
    return ConsentInformation.instance.canRequestAds();
  }

  @override
  Future<void> initialize() => MobileAds.instance.initialize();

  @override
  Future<bool> privacyOptionsRequired() async =>
      await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
      PrivacyOptionsRequirementStatus.required;

  @override
  Future<void> showPrivacyOptions() => ConsentForm.showPrivacyOptionsForm((err) {
    if (err != null) AppLog.error('Datenschutzoptionen', err.errorCode);
  });

  @override
  Future<LoadedBanner?> loadBanner(int width) async {
    final unit = bannerUnitId();
    if (unit.isEmpty) return null;
    // Festes Standardformat (320×50): kleinster Werbeplatz. Die adaptiven
    // Varianten sind höher, die kleine adaptive ist in google_mobile_ads veraltet.
    const size = AdSize.banner;
    if (width < size.width) return null;
    final loaded = Completer<bool>();
    final ad = BannerAd(
      adUnitId: unit,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => loaded.complete(true),
        onAdFailedToLoad: (ad, err) {
          AppLog.error('Banner', err.code);
          ad.dispose();
          loaded.complete(false);
        },
      ),
    );
    await ad.load();
    if (!await loaded.future) return null;
    return LoadedBanner(
      widget: SizedBox(
        width: size.width.toDouble(),
        height: size.height.toDouble(),
        child: AdWidget(ad: ad),
      ),
      height: size.height.toDouble(),
      dispose: ad.dispose,
    );
  }
}

/// null: keine Werbung in diesem Build/Test. main.dart setzt die echte Plattform.
final adsPlatformProvider = Provider<AdsPlatform?>((ref) => null);

/// Verlangt UMP einen Eintrag „Datenschutzoptionen“? Erst nach der
/// Einwilligungsabfrage bekannt.
class AdPrivacyRequired extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool v) => state = v;
}

final adPrivacyRequiredProvider = NotifierProvider<AdPrivacyRequired, bool>(AdPrivacyRequired.new);

/// Einwilligung und SDK-Initialisierung genau einmal je Sitzung, und nur,
/// wenn sie tatsächlich gebraucht werden (lazy).
class AdsController {
  AdsController(this._ref, this._platform);
  final Ref _ref;
  final AdsPlatform _platform;
  Future<bool>? _ready;
  bool initialized = false;

  Future<bool> ensureReady() => _ready ??= () async {
    try {
      final consent = await _platform.gatherConsent();
      try {
        _ref.read(adPrivacyRequiredProvider.notifier).set(await _platform.privacyOptionsRequired());
      } catch (_) {}
      if (!consent) return false;
      await _platform.initialize();
      initialized = true;
      return true;
    } catch (e) {
      AppLog.error('Ads starten', e.runtimeType);
      _ready = null; // beim nächsten Mal erneut versuchen
      return false;
    }
  }();
}

final adsControllerProvider = Provider<AdsController?>((ref) {
  final p = ref.watch(adsPlatformProvider);
  return p == null ? null : AdsController(ref, p);
});

/// Werbung nur für Free-Nutzer nach dem Onboarding, online und wenn konfiguriert.
final adsAllowedProvider = Provider<bool>((ref) {
  final platform = ref.watch(adsPlatformProvider);
  if (platform == null || !platform.configured) return false;
  if (ref.watch(premiumProvider)) return false;
  if (needsOnboarding(ref.watch(settingsProvider))) return false;
  // Erst mit bekanntem Netzstatus: offline weder Anfrage noch Platz.
  return ref.watch(onlineProvider).value ?? false;
});

/// Slot-Inhalt für die Shell (über `bannerSlotProvider`).
Widget? adBannerSlot(Ref ref) => ref.watch(adsAllowedProvider) ? const AdBannerSlot() : null;

/// Abstände für erneute Versuche, wenn kein Banner geladen wurde (z. B. „No
/// fill“, häufig ohne ATT-Zustimmung). Der letzte Wert gilt danach dauerhaft.
const adRetryDelays = [
  Duration(seconds: 60),
  Duration(seconds: 120),
  Duration(seconds: 240),
  Duration(seconds: 300),
];

/// Lädt den Banner erst, wenn er angezeigt werden darf; Höhe 0 ohne Ad.
/// Ohne Anzeige wird mit wachsendem Abstand erneut geladen, und sofort, wenn
/// die App wieder in den Vordergrund kommt.
class AdBannerSlot extends ConsumerStatefulWidget {
  const AdBannerSlot({super.key, this.retryDelays = adRetryDelays});

  final List<Duration> retryDelays;

  @override
  ConsumerState<AdBannerSlot> createState() => _AdBannerSlotState();
}

class _AdBannerSlotState extends ConsumerState<AdBannerSlot> {
  LoadedBanner? _banner;
  int? _width;
  bool _loading = false;
  int _failures = 0;
  Timer? _retry;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
  }

  void _onResume() {
    final w = _width;
    if (_banner != null || w == null || _loading) return;
    _retry?.cancel();
    _failures = 0;
    unawaited(_load(w));
  }

  Future<void> _load(int width) async {
    _width = width;
    if (_loading) return;
    _retry?.cancel();
    final ads = ref.read(adsControllerProvider);
    final platform = ref.read(adsPlatformProvider);
    if (ads == null || platform == null) return;
    _loading = true;
    try {
      // Ohne Einwilligung keine Anfrage und kein erneuter Versuch.
      if (!await ads.ensureReady() || !mounted) return;
      final b = await platform.loadBanner(width);
      if (!mounted) {
        b?.dispose();
        return;
      }
      if (b == null) {
        _scheduleRetry(width);
        return;
      }
      _failures = 0;
      setState(() {
        _banner?.dispose();
        _banner = b;
      });
    } finally {
      _loading = false;
    }
  }

  void _scheduleRetry(int width) {
    // Zu schmal für den Standardbanner: ein neuer Versuch ändert nichts.
    if (width < AdSize.banner.width || widget.retryDelays.isEmpty) return;
    final delays = widget.retryDelays;
    final delay = delays[_failures < delays.length ? _failures : delays.length - 1];
    _failures++;
    _retry = Timer(delay, () {
      if (mounted && _banner == null) unawaited(_load(_width ?? width));
    });
  }

  @override
  void dispose() {
    _retry?.cancel();
    _lifecycle.dispose();
    _banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth.truncate();
        if (w > 0 && w != _width) unawaited(Future.microtask(() => _load(w)));
        final b = _banner;
        if (b == null) return const SizedBox.shrink(key: ValueKey('ad-slot-empty'));
        // Schlank: nur die Anzeige, bündig über der Navigation.
        return SafeArea(
          top: false,
          bottom: false,
          child: ColoredBox(
            key: const ValueKey('ad-banner'),
            color: context.rw.banner,
            child: Center(child: b.widget),
          ),
        );
      },
    );
  }
}

/// „Datenschutzoptionen für Werbung“ – nur wenn UMP sie verlangt (z. B. EWR).
class AdPrivacyTile extends ConsumerWidget {
  const AdPrivacyTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final platform = ref.watch(adsPlatformProvider);
    if (platform == null || !platform.configured || !ref.watch(adPrivacyRequiredProvider)) {
      return const SizedBox.shrink();
    }
    return ListTile(
      key: const ValueKey('settings-ad-privacy'),
      leading: const Icon(Icons.privacy_tip_outlined),
      title: Text(AppLocalizations.of(context).adPrivacyOptions),
      onTap: platform.showPrivacyOptions,
    );
  }
}

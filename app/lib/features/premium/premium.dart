/// Premium (premium-purchase, design D13): Einmalkauf über das
/// RevenueWatch-eigene RevenueCat-Projekt – getrennt von der Nutzerverbindung.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../app/providers.dart';
import '../../core/log.dart';

/// Öffentliche SDK-Keys (`appl_…`/`goog_…`) per `--dart-define`; fehlen sie,
/// bleibt der Kauf deaktiviert und die App bleibt voll nutzbar.
const rcSdkKeyIos = String.fromEnvironment('RC_SDK_KEY_IOS');
const rcSdkKeyAndroid = String.fromEnvironment('RC_SDK_KEY_ANDROID');
const premiumEntitlement = 'premium';
const premiumProductId = 'revenuewatch_premium';

enum PurchaseOutcome { purchased, cancelled, pending, nothingToRestore, failed }

class PremiumProduct {
  const PremiumProduct({required this.priceString});
  final String priceString;
}

/// Schnittstelle zum Kauf-SDK (in Tests ersetzt).
abstract class PurchasesGateway {
  bool get available;
  Future<void> configure();

  /// Aktueller Status laut SDK; wirft, wenn er nicht ermittelbar ist (offline
  /// ohne SDK-Cache).
  Future<bool> fetchPremium();

  /// Änderungen (Kauf, Wiederherstellung, Erstattung).
  Stream<bool> get changes;
  Future<PremiumProduct?> product();
  Future<PurchaseOutcome> buy();
  Future<PurchaseOutcome> restore();
}

/// Ergebnis der Premium-Ermittlung: Ohne SDK-Antwort gilt der zuletzt
/// bekannte Status (offline, Kaltstart).
bool resolvePremium({required bool cached, bool? fromSdk}) => fromSdk ?? cached;

class RevenueCatPurchases implements PurchasesGateway {
  RevenueCatPurchases();
  final _changes = StreamController<bool>.broadcast();
  StoreProduct? _product;
  bool _configured = false;

  String get _key => Platform.isIOS ? rcSdkKeyIos : (Platform.isAndroid ? rcSdkKeyAndroid : '');

  @override
  bool get available => _key.isNotEmpty;

  static bool _active(CustomerInfo i) => i.entitlements.active.containsKey(premiumEntitlement);

  @override
  Future<void> configure() async {
    if (!available || _configured) return;
    // Anonyme App-User-ID: keine eigene Kennung übergeben.
    await Purchases.configure(PurchasesConfiguration(_key));
    Purchases.addCustomerInfoUpdateListener((i) => _changes.add(_active(i)));
    _configured = true;
  }

  @override
  Future<bool> fetchPremium() async => _active(await Purchases.getCustomerInfo());

  @override
  Stream<bool> get changes => _changes.stream;

  @override
  Future<PremiumProduct?> product() async {
    try {
      final list = await Purchases.getProducts([premiumProductId], productCategory: ProductCategory.nonSubscription);
      _product = list.isEmpty ? null : list.first;
      return _product == null ? null : PremiumProduct(priceString: _product!.priceString);
    } catch (e) {
      AppLog.error('Premium-Produkt', e.runtimeType);
      return null;
    }
  }

  @override
  Future<PurchaseOutcome> buy() async {
    final p = _product;
    if (p == null) return PurchaseOutcome.failed;
    try {
      final r = await Purchases.purchase(PurchaseParams.storeProduct(p));
      return _active(r.customerInfo) ? PurchaseOutcome.purchased : PurchaseOutcome.pending;
    } on PlatformException catch (e) {
      return switch (PurchasesErrorHelper.getErrorCode(e)) {
        PurchasesErrorCode.purchaseCancelledError => PurchaseOutcome.cancelled,
        PurchasesErrorCode.paymentPendingError => PurchaseOutcome.pending,
        PurchasesErrorCode.productAlreadyPurchasedError => await restore(),
        final code => () {
          AppLog.error('Premium-Kauf', code);
          return PurchaseOutcome.failed;
        }(),
      };
    }
  }

  @override
  Future<PurchaseOutcome> restore() async {
    try {
      final i = await Purchases.restorePurchases();
      return _active(i) ? PurchaseOutcome.purchased : PurchaseOutcome.nothingToRestore;
    } on PlatformException catch (e) {
      AppLog.error('Wiederherstellen', PurchasesErrorHelper.getErrorCode(e));
      return PurchaseOutcome.failed;
    }
  }
}

final purchasesGatewayProvider = Provider<PurchasesGateway>((ref) => RevenueCatPurchases());

/// Premium-Status für die App: synchron aus dem lokalen Cache, damit die
/// Werbeentscheidung beim Kaltstart sofort fällt.
final premiumProvider = Provider<bool>((ref) => ref.watch(settingsProvider.select((s) => s.premiumCached)));

/// Hält Cache und SDK zusammen.
class PremiumService {
  PremiumService(this._ref);
  final Ref _ref;
  StreamSubscription<bool>? _sub;

  PurchasesGateway get _gw => _ref.read(purchasesGatewayProvider);

  Future<void> _store(bool premium) async {
    if (_ref.read(settingsProvider).premiumCached == premium) return;
    await _ref.read(settingsProvider.notifier).update((s) => s.copyWith(premiumCached: premium));
  }

  /// Beim Start: SDK konfigurieren, Listener anmelden, Status abgleichen.
  /// Offline bleibt der zuletzt bekannte Status.
  Future<void> start() async {
    if (!_gw.available) return;
    try {
      await _gw.configure();
      _sub ??= _gw.changes.listen(_store);
      bool? fromSdk;
      try {
        fromSdk = await _gw.fetchPremium();
      } catch (_) {
        fromSdk = null;
      }
      await _store(resolvePremium(cached: _ref.read(settingsProvider).premiumCached, fromSdk: fromSdk));
    } catch (e) {
      AppLog.error('Premium starten', e.runtimeType);
    }
  }

  Future<PurchaseOutcome> buy() async {
    final r = await _gw.buy();
    if (r == PurchaseOutcome.purchased) await _store(true);
    return r;
  }

  Future<PurchaseOutcome> restore() async {
    final r = await _gw.restore();
    if (r == PurchaseOutcome.purchased) await _store(true);
    return r;
  }

  void dispose() => _sub?.cancel();
}

final premiumServiceProvider = Provider<PremiumService>((ref) {
  final s = PremiumService(ref);
  ref.onDispose(s.dispose);
  return s;
});

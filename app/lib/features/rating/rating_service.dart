/// Bewertung (store-rating): nativer Dialog nach positiven Momenten, Zähler
/// in der lokalen DB, „App bewerten“ und „Feedback senden“.
library;

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/providers.dart';
import '../../core/log.dart';
import '../../domain/rating.dart';

/// App-Store-ID (nur iOS nötig) und Support-Adresse per `--dart-define`.
const appStoreId = String.fromEnvironment('APP_STORE_ID');
const supportEmail = String.fromEnvironment('SUPPORT_EMAIL');

const _ratingKey = 'rating_state';

abstract class ReviewClient {
  Future<bool> isAvailable();
  Future<void> requestReview();
  Future<void> openStoreListing();
}

class InAppReviewClient implements ReviewClient {
  final _review = InAppReview.instance;

  @override
  Future<bool> isAvailable() async {
    try {
      return await _review.isAvailable();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> requestReview() => _review.requestReview();

  @override
  Future<void> openStoreListing() => _review.openStoreListing(appStoreId: appStoreId.isEmpty ? null : appStoreId);
}

final reviewClientProvider = Provider<ReviewClient>((ref) => InAppReviewClient());

/// Lebt für die ganze Sitzung (merkt sich Fehler der aktuellen Sitzung).
class RatingService {
  RatingService(this._ref);
  final Ref _ref;
  bool _sessionError = false;

  Future<RatingState> _load() async => RatingState.fromJson(await _ref.read(databaseProvider).getSetting(_ratingKey));

  Future<void> _save(RatingState s) => _ref.read(databaseProvider).setSetting(_ratingKey, s.toJson());

  DateTime get _now => _ref.read(clockProvider).now();

  /// App-Start oder Rückkehr in den Vordergrund.
  Future<void> sessionStarted() async {
    _sessionError = false;
    await _save((await _load()).withSession(_now));
  }

  /// Ein Abruf ist fehlgeschlagen oder ein Sync wurde abgebrochen.
  void sessionError() => _sessionError = true;

  /// Erfolgreicher Abruf echter Daten (nie im Demo-Modus aufrufen).
  Future<void> realFetchSucceeded() async {
    if (_ref.read(demoModeProvider)) return;
    final s = await _load();
    if (!s.realFetchOk) await _save(s.copyWith(realFetchOk: true));
  }

  /// Nach einem positiven Moment: fragt den nativen Dialog an, wenn alle
  /// Bedingungen erfüllt sind. Kein eigenes Vorab-Fragen (kein Review-Gating).
  Future<bool> positiveMoment() async {
    final s = await _load();
    final ok = canRequestReview(s, now: _now, demoMode: _ref.read(demoModeProvider), sessionHadError: _sessionError);
    if (!ok) return false;
    final client = _ref.read(reviewClientProvider);
    if (!await client.isAvailable()) return false;
    try {
      await client.requestReview();
    } catch (e) {
      AppLog.error('Bewertungsdialog', e.runtimeType);
      return false;
    }
    // Das System kann den Dialog still unterdrücken: die Anfrage zählt trotzdem.
    await _save(s.withRequest(_now));
    return true;
  }
}

final ratingServiceProvider = Provider<RatingService>(RatingService.new);

/// Feedback-Mail: nur App-Version, Plattform und Sprache – keine Finanzdaten,
/// Keys oder Kennungen.
Uri feedbackMailUri({
  required String to,
  required String subject,
  required String appVersion,
  required String platform,
  required String language,
}) => Uri(
  scheme: 'mailto',
  path: to,
  query: _encodeQuery({'subject': subject, 'body': '\n\n---\nRevenueWatch $appVersion\n$platform\n$language'}),
);

String _encodeQuery(Map<String, String> p) =>
    p.entries.map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}').join('&');

String platformDescription() {
  try {
    return '${Platform.operatingSystem} ${Platform.operatingSystemVersion}';
  } catch (_) {
    return 'unknown';
  }
}

Future<void> sendFeedback({required String subject, required String appVersion, required String language}) => launchUrl(
  feedbackMailUri(
    to: supportEmail,
    subject: subject,
    appVersion: appVersion,
    platform: platformDescription(),
    language: language,
  ),
);

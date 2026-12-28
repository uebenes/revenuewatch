/// Lesender RevenueCat-v2-Client (design.md D6), portiert aus
/// `poc/moneta/providers/revenuecat.py` und `poc/moneta/sync.py`.
///
/// - nur HTTPS an api.revenuecat.com, keine Weiterleitungen
/// - Pfade nur unter /projects bzw. /projects/{gewähltes Projekt}/
/// - je Projekt ein prozessweiter Limiter für /charts/ und /metrics/ (25/min)
///   und ein eigener für /audiences/ (60/min)
/// - Retry für 429/5xx mit Retry-After, höchstens drei Wiederholungen
/// - Fehler als [SourceException] ohne Antworttexte
library;

import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';

import '../../core/errors.dart';
import '../../core/rate_limiter.dart';

const revenueCatHost = 'api.revenuecat.com';
const _base = 'https://$revenueCatHost/v2';

/// Prüft einen Pfad oder Paginierungslink und liefert den Pfad relativ zu /v2.
/// Wirft [SourceException] mit [ErrorKind.unsafeRequest].
String safeRevenueCatPath(String value, {String? projectId}) {
  SourceException unsafe() => const SourceException(ErrorKind.unsafeRequest, source: DataSource.revenueCat);
  final Uri u;
  try {
    u = Uri.parse(value);
  } on FormatException {
    throw unsafe();
  }
  if (u.hasScheme || u.hasAuthority) {
    if (u.scheme != 'https' || u.host != revenueCatHost || u.userInfo.isNotEmpty || u.hasPort && u.port != 443) {
      throw unsafe();
    }
  }
  if (u.hasFragment || value.startsWith('//')) throw unsafe();
  var path = u.path;
  if (path.startsWith('/v2/')) path = path.substring(3);
  if (path.contains('..') || path.contains(r'\') || !path.startsWith('/projects')) throw unsafe();
  if (path != '/projects' && !path.startsWith('/projects/')) throw unsafe();
  if (projectId != null && path != '/projects' && !path.startsWith('/projects/$projectId/')) throw unsafe();
  return path + (u.hasQuery ? '?${u.query}' : '');
}

class RcProject {
  const RcProject(this.id, this.name, {this.iconUrl, this.iconUrlLarge});
  final String id;
  final String name;

  /// Icon-Adressen; null, wenn RevenueCat kein Icon kennt.
  final String? iconUrl;
  final String? iconUrlLarge;
}

typedef Json = Map<String, Object?>;

class RevenueCatClient {
  RevenueCatClient({
    required String apiKey,
    this.projectId,
    Dio? dio,
    RateLimiter? chartLimiter,
    RateLimiter? audienceLimiter,
    RateLimiter? customerUsage,
    Clock? clock,
    this.maxRetries = 3,
  }) : _apiKey = apiKey, // ignore: prefer_initializing_formals

       _clock = clock ?? const SystemClock(),
       _limiter = chartLimiter ?? chartLimiterFor(projectId),
       _audienceLimiter = audienceLimiter ?? audienceLimiterFor(projectId),
       _customerUsage =
           customerUsage ??
           (clock == null
               ? _customerUsages.putIfAbsent(projectId, () => RateLimiter(maxPerWindow: customerRequestsPerMinute))
               : RateLimiter(maxPerWindow: customerRequestsPerMinute, clock: clock)),
       _dio = dio ?? createRevenueCatDio();

  static final Map<String?, RateLimiter> _chartLimiters = {};
  static final Map<String?, RateLimiter> _audienceLimiters = {};
  static final Map<String?, RateLimiter> _customerUsages = {};

  /// Dokumentiertes Limit für Kunden, Abos, Käufe, Events und Transaktionen.
  static const customerRequestsPerMinute = 480;

  /// Ein Limiter je Projekt für alle Aufrufer im Prozess; ein wartendes
  /// Projekt hält die anderen nicht auf.
  static RateLimiter chartLimiterFor(String? projectId) => _chartLimiters.putIfAbsent(projectId, RateLimiter.new);

  /// Eigener Limiter für /audiences/ (60 Anfragen pro Minute je Projekt, ohne
  /// Mindestabstand), unabhängig von Charts und Metrics.
  static RateLimiter audienceLimiterFor(String? projectId) =>
      _audienceLimiters.putIfAbsent(projectId, () => RateLimiter(maxPerWindow: 60));

  final String _apiKey;
  final String? projectId;
  final Dio _dio;
  final RateLimiter _limiter;
  final RateLimiter _audienceLimiter;

  /// Zählt die Anfragen an die Kunden-Endpunkte mit, ohne sie anzuhalten.
  final RateLimiter _customerUsage;
  final Clock _clock;
  final int maxRetries;
  int calls = 0;

  /// Kurzer, nicht umkehrbarer Fingerprint des Keys, um eine Key-Änderung zu
  /// erkennen (audience-based-payer-sync D5). Enthält kein Key-Material.
  late final String keyFingerprint = sha256.convert(utf8.encode('rc-key\u0000$_apiKey')).toString().substring(0, 16);

  static Dio createRevenueCatDio() => Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 45),
      followRedirects: false,
      maxRedirects: 0,
      responseType: ResponseType.json,
      validateStatus: (_) => true,
    ),
  );

  /// GET auf einen geprüften Pfad; liefert das JSON-Objekt.
  /// [onQueued] meldet, sobald die Anfrage im Limiter eingereiht ist.
  Future<Json> get(String pathOrUrl, {Map<String, Object?>? query, CancelToken? cancel, void Function()? onQueued}) =>
      _send('GET', pathOrUrl, query: query, cancel: cancel, onQueued: onQueued);

  /// POST mit JSON-Body auf einen geprüften Pfad; liefert das JSON-Objekt.
  /// Nur für lesende Abfragen wie `/audiences/actions/preview`.
  Future<Json> post(String pathOrUrl, Json body, {CancelToken? cancel}) =>
      _send('POST', pathOrUrl, body: body, cancel: cancel);

  /// Haben im Minutenkontingent der Kunden-Endpunkte noch [requests] Anfragen
  /// Platz? Steuert, ob [TxSync] mehr Kunden gleichzeitig abfragt.
  bool customerRoom(int requests) => _customerUsage.hasRoom(requests);

  RateLimiter? _limiterFor(String path) {
    if (path.contains('/charts/') || path.contains('/metrics/')) return _limiter;
    if (path.contains('/audiences/')) return _audienceLimiter;
    return null;
  }

  Future<Json> _send(
    String method,
    String pathOrUrl, {
    Map<String, Object?>? query,
    Json? body,
    CancelToken? cancel,
    void Function()? onQueued,
  }) async {
    final path = safeRevenueCatPath(pathOrUrl, projectId: projectId);
    final limiter = _limiterFor(path);
    for (var attempt = 0; ; attempt++) {
      final slot = limiter?.acquire();
      if (attempt == 0) onQueued?.call();
      await slot;
      calls++;
      if (limiter == null) _customerUsage.book();
      final Response<Object?> response;
      try {
        response = await _dio.request<Object?>(
          '$_base$path',
          data: body,
          queryParameters: query,
          cancelToken: cancel,
          options: Options(
            method: method,
            headers: {
              'Authorization': 'Bearer $_apiKey',
              'Accept': 'application/json',
              if (body != null) 'Content-Type': 'application/json',
            },
            followRedirects: false,
            validateStatus: (_) => true,
          ),
        );
      } on DioException catch (e) {
        if (e.type == DioExceptionType.cancel) {
          throw const SourceException(ErrorKind.cancelled, source: DataSource.revenueCat);
        }
        if (attempt < maxRetries) {
          await _clock.sleep(Duration(seconds: 1 << attempt));
          continue;
        }
        throw const SourceException(ErrorKind.network, source: DataSource.revenueCat);
      }
      final status = response.statusCode ?? 0;
      if (status == 200) {
        final data = response.data is String ? jsonDecode(response.data! as String) : response.data;
        if (data is Map) return data.cast<String, Object?>();
        throw const SourceException(ErrorKind.invalidResponse, source: DataSource.revenueCat, status: 200);
      }
      final retryable = status == 429 || status == 500 || status == 502 || status == 503 || status == 504;
      if (retryable && attempt < maxRetries) {
        final delay = _retryAfter(response.headers.value('retry-after'), attempt);
        if (status == 429) (limiter ?? _customerUsage).blockFor(delay);
        await _clock.sleep(delay);
        continue;
      }
      throw SourceException(
        errorKindForStatus(status),
        source: DataSource.revenueCat,
        status: status,
        retryAfter: status == 429 ? _retryAfter(response.headers.value('retry-after'), attempt) : null,
      );
    }
  }

  static Duration _retryAfter(String? header, int attempt) {
    final fallback = Duration(seconds: 1 << attempt);
    final seconds = double.tryParse(header ?? '');
    if (seconds == null) return fallback;
    return Duration(milliseconds: (seconds.clamp(1, 60) * 1000).round());
  }

  /// Folgt next_page-Links; bricht bei fremden Hosts/Projekten und Schleifen ab.
  Future<List<Json>> pages(String path, {int? maxPages, CancelToken? cancel}) async {
    final seen = <String>{};
    final items = <Json>[];
    String? next = path;
    var count = 0;
    while (next != null) {
      final safe = safeRevenueCatPath(next, projectId: projectId);
      if (!seen.add(safe)) {
        throw const SourceException(ErrorKind.invalidResponse, source: DataSource.revenueCat);
      }
      final page = await get(safe, cancel: cancel);
      items.addAll(
        ((page['items'] as List?) ?? const []).whereType<Map<Object?, Object?>>().map((e) => e.cast<String, Object?>()),
      );
      next = page['next_page'] as String?;
      if (maxPages != null && ++count >= maxPages) break;
    }
    return items;
  }

  Future<List<RcProject>> listProjects() async {
    final items = await pages('/projects');
    return [
      for (final p in items)
        if (p['id'] is String)
          RcProject(
            p['id']! as String,
            (p['name'] as String?) ?? p['id']! as String,
            iconUrl: p['icon_url'] is String ? p['icon_url']! as String : null,
            iconUrlLarge: p['icon_url_large'] is String ? p['icon_url_large']! as String : null,
          ),
    ];
  }

  String projectPath(String suffix) {
    final id = projectId;
    if (id == null) throw StateError('Kein Projekt gewählt');
    return '/projects/$id$suffix';
  }

  Future<Json> overview({required String currency, void Function()? onQueued}) =>
      get(projectPath('/metrics/overview'), query: {'currency': currency}, onQueued: onQueued);

  /// Lädt eine Chart in nativer Auflösung (0 Tag, 1 Woche, 2 Monat).
  ///
  /// `realtime` wird immer ausdrücklich gesetzt (redesign-v2 1.1):
  /// `realtime=false` liefert ein anderes Antwortformat ohne `incomplete`.
  /// [filters]: `[{name, values}]` mit IDs aus [options].
  Future<Json> chart(
    String name, {
    required String start,
    required String end,
    required int resolution,
    required String currency,
    Map<String, Object?>? selectors,
    List<Map<String, Object?>>? filters,
    bool realtime = true,
    void Function()? onQueued,
  }) => get(
    projectPath('/charts/$name'),
    query: {
      'start_date': start,
      'end_date': end,
      'resolution': resolution,
      'currency': currency,
      'expand_periods': 'false',
      'realtime': realtime ? 'true' : 'false',
      if (selectors != null) 'selectors': jsonEncode(selectors),
      if (filters != null && filters.isNotEmpty) 'filters': jsonEncode(filters),
    },
    onQueued: onQueued,
  );

  /// Angebotene Filter und Auflösungen einer Chart (`/charts/{name}/options`).
  Future<Json> options(String name) => get(projectPath('/charts/$name/options'));
}

/// Formatprüfung des Keys vor dem Netzwerkabruf.
enum KeyFormatProblem { empty, publicSdkKey, developerKey, notSecret }

KeyFormatProblem? checkRevenueCatKeyFormat(String raw) {
  final key = raw.trim();
  if (key.isEmpty) return KeyFormatProblem.empty;
  const publicPrefixes = ['appl_', 'goog_', 'amzn_', 'strp_', 'rcb_', 'test_', 'pdl_'];
  if (publicPrefixes.any(key.startsWith)) return KeyFormatProblem.publicSdkKey;
  if (key.startsWith('dk_')) return KeyFormatProblem.developerKey;
  if (!key.startsWith('sk_') && !key.startsWith('atk_')) return KeyFormatProblem.notSecret;
  if (key.contains(RegExp(r'\s')) || key.length < 12) return KeyFormatProblem.notSecret;
  return null;
}

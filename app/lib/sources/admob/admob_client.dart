/// Lesender AdMob-API-v1-Client (design.md D8).
///
/// Endpunkte (gegen die aktuelle Referenz geprüft):
/// - GET  /v1/accounts → `{account: [PublisherAccount], nextPageToken}`
/// - GET  /v1/accounts/pub-…/apps → `{apps: [App], nextPageToken}`
///   (App: appId, platform „ANDROID“/„IOS“, manualAppInfo.displayName,
///   linkedAppInfo.displayName, appApprovalState)
/// - POST /v1/{accounts/pub-…}/networkReport:generate → Stream aus
///   `{header}`, `{row}`…, `{footer}`; DATE als „YYYYMMDD“,
///   ESTIMATED_EARNINGS als `microsValue`.
///
/// Scope ausschließlich `admob.readonly`: laut Referenz nötig für
/// `accounts.apps.list` und zugleich ausreichend für Konten und Berichte
/// (keine Zahlungs- oder Kampagnendaten).
library;

import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../../core/errors.dart';
import '../../core/rate_limiter.dart';
import '../../domain/periods.dart';

const adMobHost = 'admob.googleapis.com';
const adMobScope = 'https://www.googleapis.com/auth/admob.readonly';

class PublisherAccount {
  const PublisherAccount({required this.publisherId, required this.currencyCode, required this.reportingTimeZone});
  final String publisherId;
  final String currencyCode;
  final String reportingTimeZone;
}

/// App aus `accounts.apps.list`.
class AdMobAppInfo {
  const AdMobAppInfo({required this.appId, required this.name, required this.platform, this.approvalState});
  final String appId;
  final String name;

  /// „Android“ bzw. „iOS“ (wie die PLATFORM-Dimension der Berichte).
  final String platform;
  final String? approvalState;
}

class ReportRow {
  const ReportRow({
    required this.date,
    required this.appId,
    required this.appName,
    required this.platform,
    required this.earningsMicros,
    required this.impressions,
    required this.requests,
    required this.matched,
    required this.clicks,
  });

  final DateTime date;
  final String appId;
  final String appName;
  final String platform; // ANDROID | IOS | …
  final int? earningsMicros;
  final int? impressions;
  final int? requests;
  final int? matched;
  final int? clicks;
}

class NetworkReport {
  const NetworkReport({required this.rows, required this.currency, required this.requestedCurrency, this.timeZone});
  final List<ReportRow> rows;

  /// Tatsächliche Antwortwährung laut Header (oder angefragte, falls fehlend).
  final String currency;
  final String requestedCurrency;
  final String? timeZone;

  bool get currencyMismatch => currency.toUpperCase() != requestedCurrency.toUpperCase();
}

/// Liefert ein gültiges Access-Token oder wirft [SourceException] (auth).
typedef TokenProvider = Future<String> Function();

/// Meldet ein vom Server abgelehntes Token, damit das nächste [TokenProvider]-
/// Ergebnis ein frisches ist.
typedef TokenRejected = Future<void> Function(String token);

class AdMobClient {
  AdMobClient({required this.token, this.onTokenRejected, Dio? dio, Clock? clock, this.maxRetries = 3})
    : _dio = dio ?? _createDio(),
      _clock = clock ?? const SystemClock();

  final TokenProvider token;
  final TokenRejected? onTokenRejected;
  final Dio _dio;
  final Clock _clock;
  final int maxRetries;

  static Dio _createDio() => Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 90),
      followRedirects: false,
      maxRedirects: 0,
      validateStatus: (_) => true,
    ),
  );

  Future<Response<T>> _send<T>(
    String method,
    String path, {
    Object? body,
    ResponseType? type,
    CancelToken? cancel,
  }) async {
    var renewed = false;
    for (var attempt = 0; ; attempt++) {
      final access = await token();
      Response<T> r;
      try {
        r = await _dio.request<T>(
          'https://$adMobHost$path',
          data: body,
          cancelToken: cancel,
          options: Options(
            method: method,
            responseType: type ?? ResponseType.json,
            followRedirects: false,
            validateStatus: (_) => true,
            headers: {'Authorization': 'Bearer $access', 'Accept': 'application/json'},
            contentType: body == null ? null : 'application/json',
          ),
        );
      } on DioException catch (e) {
        if (e.type == DioExceptionType.cancel) {
          throw const SourceException(ErrorKind.cancelled, source: DataSource.adMob);
        }
        if (attempt < maxRetries) {
          await _clock.sleep(Duration(seconds: 1 << attempt));
          continue;
        }
        throw const SourceException(ErrorKind.network, source: DataSource.adMob);
      }
      final status = r.statusCode ?? 0;
      if (status == 200) return r;
      // Abgelaufenes Access-Token: einmal verwerfen, still erneuern, wiederholen.
      if (status == 401 && !renewed && onTokenRejected != null) {
        renewed = true;
        if (r.data is ResponseBody) await (r.data! as ResponseBody).stream.drain<void>();
        await onTokenRejected!(access);
        continue;
      }
      final retryable = status == 429 || status >= 500;
      final retryAfter = _retryAfter(r.headers.value('retry-after'), attempt);
      if (retryable && attempt < maxRetries) {
        if (r.data is ResponseBody) await (r.data! as ResponseBody).stream.drain<void>();
        await _clock.sleep(retryAfter);
        continue;
      }
      throw SourceException(
        errorKindForStatus(status),
        source: DataSource.adMob,
        status: status,
        retryAfter: status == 429 ? retryAfter : null,
      );
    }
  }

  static Duration _retryAfter(String? header, int attempt) {
    final s = double.tryParse(header ?? '');
    final base = Duration(seconds: 2 << attempt);
    if (s == null) return base;
    return Duration(milliseconds: (s.clamp(1, 120) * 1000).round());
  }

  Future<List<PublisherAccount>> listAccounts() async {
    final accounts = <PublisherAccount>[];
    String? pageToken;
    do {
      final r = await _send<Object?>(
        'GET',
        '/v1/accounts${pageToken == null ? '' : '?pageToken=${Uri.encodeQueryComponent(pageToken)}'}',
      );
      final data = r.data is String ? jsonDecode(r.data! as String) : r.data;
      if (data is! Map) throw const SourceException(ErrorKind.invalidResponse, source: DataSource.adMob);
      for (final a in (data['account'] as List?) ?? const []) {
        if (a is! Map) continue;
        final id = a['publisherId'];
        if (id is! String || !RegExp(r'^pub-\d+$').hasMatch(id)) continue;
        accounts.add(
          PublisherAccount(
            publisherId: id,
            currencyCode: (a['currencyCode'] as String?) ?? 'USD',
            reportingTimeZone: (a['reportingTimeZone'] as String?) ?? 'America/Los_Angeles',
          ),
        );
      }
      pageToken = data['nextPageToken'] as String?;
      if (pageToken != null && pageToken.isEmpty) pageToken = null;
    } while (pageToken != null);
    return accounts;
  }

  /// Alle Apps des Kontos (Name, Plattform, App-ID).
  Future<List<AdMobAppInfo>> listApps(String publisherId) async {
    if (!RegExp(r'^pub-\d+$').hasMatch(publisherId)) {
      throw const SourceException(ErrorKind.unsafeRequest, source: DataSource.adMob);
    }
    final apps = <AdMobAppInfo>[];
    final seenTokens = <String>{};
    String? pageToken;
    do {
      final r = await _send<Object?>(
        'GET',
        '/v1/accounts/$publisherId/apps?pageSize=20000'
            '${pageToken == null ? '' : '&pageToken=${Uri.encodeQueryComponent(pageToken)}'}',
      );
      final data = r.data is String ? jsonDecode(r.data! as String) : r.data;
      if (data is! Map) throw const SourceException(ErrorKind.invalidResponse, source: DataSource.adMob);
      for (final a in (data['apps'] as List?) ?? const []) {
        if (a is! Map) continue;
        final id = a['appId'];
        if (id is! String || id.isEmpty) continue;
        String? nameOf(Object? info) {
          final n = info is Map ? info['displayName'] : null;
          return n is String && n.trim().isNotEmpty ? n.trim() : null;
        }

        apps.add(
          AdMobAppInfo(
            appId: id,
            name: nameOf(a['linkedAppInfo']) ?? nameOf(a['manualAppInfo']) ?? id,
            platform: switch (a['platform']) {
              'IOS' => 'iOS',
              'ANDROID' => 'Android',
              final Object? p => '$p',
            },
            approvalState: a['appApprovalState'] as String?,
          ),
        );
      }
      pageToken = data['nextPageToken'] as String?;
      if (pageToken != null && (pageToken.isEmpty || !seenTokens.add(pageToken))) pageToken = null;
    } while (pageToken != null);
    return apps;
  }

  /// Netzwerkbericht je Tag, App und Plattform.
  Future<NetworkReport> networkReport({
    required String publisherId,
    required DateRange range,
    required String currency,
    CancelToken? cancel,
  }) async {
    if (!RegExp(r'^pub-\d+$').hasMatch(publisherId)) {
      throw const SourceException(ErrorKind.unsafeRequest, source: DataSource.adMob);
    }
    Map<String, int> d(DateTime t) => {'year': t.year, 'month': t.month, 'day': t.day};
    final body = {
      'reportSpec': {
        'dateRange': {'startDate': d(range.start), 'endDate': d(range.end)},
        'dimensions': ['DATE', 'APP', 'PLATFORM'],
        'metrics': ['ESTIMATED_EARNINGS', 'IMPRESSIONS', 'AD_REQUESTS', 'MATCHED_REQUESTS', 'CLICKS'],
        'localizationSettings': {'currencyCode': currency},
      },
    };
    final r = await _send<ResponseBody>(
      'POST',
      '/v1/accounts/$publisherId/networkReport:generate',
      body: body,
      type: ResponseType.stream,
      cancel: cancel,
    );
    return parseNetworkReportStream(r.data!.stream.cast<List<int>>(), requestedCurrency: currency);
  }
}

/// Parst die Berichtsantwort inkrementell (JSON-Array aus Objekten).
Future<NetworkReport> parseNetworkReportStream(Stream<List<int>> bytes, {required String requestedCurrency}) async {
  String? currency;
  String? timeZone;
  final rows = <ReportRow>[];
  var sawFooter = false;
  await for (final obj in splitJsonArrayObjects(bytes.transform(utf8.decoder))) {
    final json = jsonDecode(obj);
    if (json is! Map) continue;
    final header = json['header'];
    final row = json['row'];
    if (header is Map) {
      final loc = header['localizationSettings'];
      if (loc is Map && loc['currencyCode'] is String) currency = loc['currencyCode'] as String;
      if (header['reportingTimeZone'] is String) timeZone = header['reportingTimeZone'] as String;
    } else if (row is Map) {
      final parsed = _parseRow(row);
      if (parsed != null) rows.add(parsed);
    } else if (json['footer'] is Map) {
      sawFooter = true;
    }
  }
  if (!sawFooter && rows.isEmpty && currency == null) {
    throw const SourceException(ErrorKind.invalidResponse, source: DataSource.adMob);
  }
  return NetworkReport(
    rows: rows,
    currency: currency ?? requestedCurrency,
    requestedCurrency: requestedCurrency,
    timeZone: timeZone,
  );
}

ReportRow? _parseRow(Map<Object?, Object?> row) {
  final dims = (row['dimensionValues'] as Map?) ?? const {};
  final mets = (row['metricValues'] as Map?) ?? const {};
  String? dim(String k) => (dims[k] as Map?)?['value'] as String?;
  String? label(String k) => (dims[k] as Map?)?['displayLabel'] as String?;
  int? metric(String k) {
    final m = mets[k];
    if (m is! Map) return null;
    final v = m['microsValue'] ?? m['integerValue'];
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    final dbl = m['doubleValue'];
    return dbl is num ? dbl.round() : null;
  }

  final rawDate = dim('DATE');
  final appId = dim('APP');
  if (rawDate == null || rawDate.length != 8 || appId == null) return null;
  final date = DateTime.utc(
    int.parse(rawDate.substring(0, 4)),
    int.parse(rawDate.substring(4, 6)),
    int.parse(rawDate.substring(6, 8)),
  );
  return ReportRow(
    date: date,
    appId: appId,
    appName: label('APP') ?? appId,
    platform: (dim('PLATFORM') ?? 'UNKNOWN').toUpperCase(),
    earningsMicros: metric('ESTIMATED_EARNINGS'),
    impressions: metric('IMPRESSIONS'),
    requests: metric('AD_REQUESTS'),
    matched: metric('MATCHED_REQUESTS'),
    clicks: metric('CLICKS'),
  );
}

/// Zerlegt einen Text-Stream eines JSON-Arrays in seine Top-Level-Objekte,
/// ohne die gesamte Antwort im Speicher zu halten.
Stream<String> splitJsonArrayObjects(Stream<String> chunks) async* {
  final buf = StringBuffer();
  var depth = 0;
  var inString = false;
  var escape = false;
  await for (final chunk in chunks) {
    for (var i = 0; i < chunk.length; i++) {
      final c = chunk[i];
      if (depth > 0) buf.write(c);
      if (inString) {
        if (escape) {
          escape = false;
        } else if (c == r'\') {
          escape = true;
        } else if (c == '"') {
          inString = false;
        }
        continue;
      }
      if (c == '"') {
        inString = true;
      } else if (c == '{') {
        if (depth == 0) buf.write(c);
        depth++;
      } else if (c == '}') {
        depth--;
        if (depth == 0) {
          yield buf.toString();
          buf.clear();
        }
      }
    }
  }
}

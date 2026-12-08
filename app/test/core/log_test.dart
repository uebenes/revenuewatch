import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revenuewatch/core/errors.dart';
import 'package:revenuewatch/core/log.dart';

void main() {
  late List<String> lines;
  setUp(() {
    lines = [];
    AppLog.sink = lines.add;
  });

  test('401-Fehler: Log enthält weder Key noch Antworttext', () {
    const key = 'sk_unitTestSecretKey1234567890abcd';
    final dioError = DioException(
      requestOptions: RequestOptions(path: '/projects', headers: {'Authorization': 'Bearer $key'}),
      response: Response(
        requestOptions: RequestOptions(path: '/projects'),
        statusCode: 401,
        data: {'message': 'invalid key $key', 'customer': 'cust-123'},
      ),
    );
    AppLog.error('RevenueCat projects', dioError);
    AppLog.error(
      'RevenueCat projects',
      const SourceException(ErrorKind.auth, source: DataSource.revenueCat, status: 401),
    );
    AppLog.info('Request mit Authorization: Bearer $key fehlgeschlagen');
    final all = lines.join('\n');
    expect(all, isNot(contains(key)));
    expect(all, isNot(contains('invalid key')));
    expect(all, isNot(contains('cust-123')));
    expect(all, contains('revenueCat/auth HTTP 401'));
  });

  test('Tokens werden maskiert', () {
    expect(AppLog.sanitize('token ya29.a0AfH6SMBabc-def'), isNot(contains('ya29.a0')));
    expect(AppLog.sanitize('refresh 1//0gabcdefghijk'), isNot(contains('1//0g')));
    expect(AppLog.sanitize('Key appl_abcdefghij'), contains('[redacted]'));
  });
}

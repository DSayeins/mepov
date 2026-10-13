import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/di/modules/core_module.dart';
import 'package:mepov/cores/di/service_locator.dart';

void main() {
  setUp(() => registerCore(sl, db: null));
  tearDown(() => sl.reset());

  test('TLS : certificats vérifiés avec les autorités reconnues (aucun contournement)', () {
    final adapter = sl<Dio>().httpClientAdapter as IOHttpClientAdapter;
    // Pas de HttpClient personnalisé (contexte sans racines + badCertificateCallback qui acceptait tout).
    expect(adapter.createHttpClient, isNull);
    expect(adapter.validateCertificate, isNull);
  });

  test('journal réseau : méthode, URL et code de réponse, sans corps ni en-têtes', () {
    final log = sl<Dio>().interceptors.whereType<LogInterceptor>().single;
    expect(log.requestBody, isFalse);
    expect(log.responseBody, isFalse);
    expect(log.requestHeader, isFalse);
    expect(log.responseHeader, isFalse);
  });
}

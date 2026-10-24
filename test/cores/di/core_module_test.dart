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
    // Client avec le contexte de l'application (racines du système + ISRG Root X1), sans
    // validation personnalisée qui accepterait tout.
    expect(adapter.createHttpClient, isNotNull);
    expect(adapter.createHttpClient!(), isNotNull);
    expect(adapter.validateCertificate, isNull);
  });

  test('délais adaptés aux réseaux lents (handshake de 9 s observé chez un client)', () {
    final options = sl<Dio>().options;
    expect(options.connectTimeout, const Duration(seconds: 30));
    expect(options.receiveTimeout, const Duration(seconds: 60));
  });

  test('journal réseau : méthode, URL et code de réponse, sans corps ni en-têtes', () {
    final log = sl<Dio>().interceptors.whereType<LogInterceptor>().single;
    expect(log.requestBody, isFalse);
    expect(log.responseBody, isFalse);
    expect(log.requestHeader, isFalse);
    expect(log.responseHeader, isFalse);
  });
}

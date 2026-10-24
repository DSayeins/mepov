import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/network/ipv4_connection.dart';

void main() {
  test('connexion en IPv4 même si le nom résout aussi en IPv6', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    InternetAddressType? remoteType;
    server.listen((request) {
      remoteType = request.connectionInfo!.remoteAddress.type;
      request.response
        ..statusCode = 200
        ..close();
    });

    final client = HttpClient()..connectionFactory = ipv4ConnectionFactory(SecurityContext());
    final response = await (await client.getUrl(Uri.parse('http://localhost:${server.port}/api/ping'))).close();
    await response.drain<void>();

    expect(response.statusCode, 200);
    expect(remoteType, InternetAddressType.IPv4);
    client.close();
    await server.close();
  });
}

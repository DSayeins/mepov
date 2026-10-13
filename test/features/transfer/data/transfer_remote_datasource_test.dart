import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/network/api_endpoints.dart';
import 'package:mepov/features/transfer/data/datasource/transfer_remote_datasource.dart';
import 'package:mocktail/mocktail.dart';

class _MockDio extends Mock implements Dio {}

void main() {
  late _MockDio dio;
  late TransferRemoteDatasource datasource;

  final transfer = {
    'id': 1, 'from_shop': 'Plateau', 'to_shop': 'Boutique B', 'product_name': 'Savon', 'quantity': 2,
    'status': 'pending', 'created_at': '2026-10-13T10:00:00.000000Z',
  };

  setUp(() {
    dio = _MockDio();
    datasource = TransferRemoteDatasource(dio);
  });

  Response<dynamic> ok(Object data) => Response(requestOptions: RequestOptions(), statusCode: 200, data: data);

  test('envoi : destination par son identifiant, ni from_shop ni shop', () async {
    when(() => dio.post(any(), data: any(named: 'data'))).thenAnswer((_) async => ok({'data': transfer}));

    await datasource.send(toShopId: 'b-2', toShopName: 'Boutique B', productName: 'Savon', quantity: 2);

    final body = verify(() => dio.post(ApiEndpoints.transferStore, data: captureAny(named: 'data'))).captured.single;
    expect(body, {'to_shop_id': 'b-2', 'product_name': 'Savon', 'quantity': 2});
  });

  test('envoi mis en file par une version précédente (sans identifiant) : destination par son nom', () async {
    when(() => dio.post(any(), data: any(named: 'data'))).thenAnswer((_) async => ok({'data': transfer}));

    await datasource.send(toShopName: 'Boutique B', productName: 'Savon', quantity: 2);

    final body = verify(() => dio.post(ApiEndpoints.transferStore, data: captureAny(named: 'data'))).captured.single;
    expect(body, {'to_shop': 'Boutique B', 'product_name': 'Savon', 'quantity': 2});
  });

  test('transferts en attente et acquittement : sans paramètre shop', () async {
    when(() => dio.get(any(), queryParameters: any(named: 'queryParameters')))
        .thenAnswer((_) async => ok({'data': [transfer]}));
    when(() => dio.patch(any(), queryParameters: any(named: 'queryParameters')))
        .thenAnswer((_) async => ok({'data': transfer}));

    await datasource.getPending();
    await datasource.acknowledge('1');

    verify(() => dio.get(ApiEndpoints.transferPending, queryParameters: null)).called(1);
    verify(() => dio.patch(ApiEndpoints.transferAcknowledge('1'), queryParameters: null)).called(1);
  });
}

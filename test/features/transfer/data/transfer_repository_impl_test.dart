import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/features/transfer/data/datasource/transfer_local_datasource.dart';
import 'package:mepov/features/transfer/data/datasource/transfer_remote_datasource.dart';
import 'package:mepov/features/transfer/data/repository/transfer_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements TransferRemoteDatasource {}

class _MockLocal extends Mock implements TransferLocalDatasource {}

void main() {
  test('destination refusée (422) : message du serveur rendu tel quel', () async {
    final remote = _MockRemote();
    final options = RequestOptions(path: '/transfers/store');
    when(
      () => remote.send(
        toShopId: any(named: 'toShopId'),
        toShopName: any(named: 'toShopName'),
        productName: any(named: 'productName'),
        quantity: any(named: 'quantity'),
      ),
    ).thenThrow(
      DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: options,
          statusCode: 422,
          data: {
            'success': false,
            'message': 'La boutique de destination doit être différente de la vôtre.',
            'errors': {
              'to_shop': ['La boutique de destination doit être différente de la vôtre.'],
            },
          },
        ),
      ),
    );

    final result = await TransferRepositoryImpl(remote: remote, local: _MockLocal())
        .send(toShop: const Shop(id: 'b-1', name: 'Plateau'), productName: 'Savon', quantity: 2);

    final failure = result.fold((f) => f, (_) => null);
    expect(failure, isA<ValidationFailure>());
    expect(failure!.message, 'La boutique de destination doit être différente de la vôtre.');
  });
}

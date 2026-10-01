import 'package:dio/dio.dart';
import 'package:mepov/cores/models/transfer.dart';
import 'package:mepov/cores/network/api_endpoints.dart';

class TransferRemoteDatasource {
  const TransferRemoteDatasource(this._dio);

  final Dio _dio;

  Future<Transfer> send({
    required String fromShop,
    required String toShop,
    required String productName,
    required int quantity,
  }) async {
    final response = await _dio.post(ApiEndpoints.transferStore, data: {
      'from_shop': fromShop,
      'to_shop': toShop,
      'product_name': productName,
      'quantity': quantity,
    });
    return Transfer.fromMap(response.data['data'] as Map<String, dynamic>);
  }

  Future<List<Transfer>> getPending(String shop) async {
    final response = await _dio.get(
      ApiEndpoints.transferPending,
      queryParameters: {'shop': shop},
    );
    final data = response.data['data'] as List<dynamic>;
    return data.map((e) => Transfer.fromMap(e as Map<String, dynamic>)).toList();
  }

Future<Transfer> acknowledge(String id, String shop) async {
    final response = await _dio.patch(
      ApiEndpoints.transferAcknowledge(id),
      queryParameters: {'shop': shop},
    );
    return Transfer.fromMap(response.data['data'] as Map<String, dynamic>);
  }
}

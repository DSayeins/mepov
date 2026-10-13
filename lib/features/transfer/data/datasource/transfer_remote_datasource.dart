import 'package:dio/dio.dart';
import 'package:mepov/cores/models/transfer.dart';
import 'package:mepov/cores/network/api_endpoints.dart';

/// La boutique de départ est celle du compte connecté : le serveur l'impose et ignore `from_shop` et
/// `shop` (voir docs/2026-10-09-spec-api-postes.md, section 2).
class TransferRemoteDatasource {
  const TransferRemoteDatasource(this._dio);

  final Dio _dio;

  Future<Transfer> send({
    required String toShop,
    required String productName,
    required int quantity,
  }) async {
    final response = await _dio.post(ApiEndpoints.transferStore, data: {
      'to_shop': toShop,
      'product_name': productName,
      'quantity': quantity,
    });
    return Transfer.fromMap(response.data['data'] as Map<String, dynamic>);
  }

  /// Transferts `pending` destinés à la boutique du compte.
  Future<List<Transfer>> getPending() async {
    final response = await _dio.get(ApiEndpoints.transferPending);
    final data = response.data['data'] as List<dynamic>;
    return data.map((e) => Transfer.fromMap(e as Map<String, dynamic>)).toList();
  }

  Future<Transfer> acknowledge(String id) async {
    final response = await _dio.patch(ApiEndpoints.transferAcknowledge(id));
    return Transfer.fromMap(response.data['data'] as Map<String, dynamic>);
  }
}

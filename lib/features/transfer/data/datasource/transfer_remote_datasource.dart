import 'package:dio/dio.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/cores/models/transfer.dart';
import 'package:mepov/cores/network/api_endpoints.dart';

/// La boutique de départ est celle du compte connecté : le serveur l'impose et ignore `from_shop` et
/// `shop` (voir docs/2026-10-09-spec-api-postes.md, section 2).
class TransferRemoteDatasource {
  const TransferRemoteDatasource(this._dio);

  final Dio _dio;

  /// La destination part par son identifiant ([toShopId]). Sans identifiant (élément mis en file par
  /// une version précédente), elle part par son nom ([toShopName]), encore accepté par le serveur.
  Future<Transfer> send({
    String? toShopId,
    required String toShopName,
    required String productName,
    required int quantity,
  }) async {
    final response = await _dio.post(ApiEndpoints.transferStore, data: {
      if (toShopId != null) 'to_shop_id': toShopId else 'to_shop': toShopName,
      'product_name': productName,
      'quantity': quantity,
    });
    return Transfer.fromMap(response.data['data'] as Map<String, dynamic>);
  }

  /// Boutiques de destination possibles (celle du compte exclue par le serveur), triées par nom.
  Future<List<Shop>> getShops() async {
    final response = await _dio.get(ApiEndpoints.shops);
    final data = response.data['data'] as List<dynamic>;
    return data.map((e) => Shop.fromMap(e as Map<String, dynamic>)).toList();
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

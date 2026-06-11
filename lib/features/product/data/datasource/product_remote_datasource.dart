import 'package:dio/dio.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/network/api_endpoints.dart';

class ProductRemoteDatasource {
  ProductRemoteDatasource({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<Product> create(Map<String, dynamic> dto) async {
    final response = await _dio.post<Map<String, dynamic>>(ApiEndpoints.productStore, data: dto);
    return Product.fromMap(response.data!['data'] as Map<String, dynamic>);
  }

  Future<void> update(String id, Map<String, dynamic> dto) async =>
      await _dio.put(ApiEndpoints.productUpdate(id), data: dto);

  Future<void> delete(String id) => _dio.delete(ApiEndpoints.productDestroy(id));
}

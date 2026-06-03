import 'package:dio/dio.dart';
import 'package:mepov/cores/dtos/product_dto.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/network/api_endpoints.dart';
import 'package:mepov/cores/network/api_response.dart';

class ProductRemoteDatasource {
  ProductRemoteDatasource({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<List<Product>> getAll() async {
    final response = await _dio.get<Map<String, dynamic>>(ApiEndpoints.products);
    final api = ApiResponse(response);
    final list = api.data?['products'] as List<dynamic>? ?? [];
    return list.map((e) => Product.fromMap(e as Map<String, dynamic>)).toList();
  }

  Future<Product> getById(int id) async {
    final response = await _dio.get<Map<String, dynamic>>(ApiEndpoints.product(id));
    final api = ApiResponse(response);
    return Product.fromMap(api.data!);
  }

  Future<void> create(ProductDto dto) async {
    final response = await _dio.post<Map<String, dynamic>>(ApiEndpoints.productStore, data: dto.toMap());
    ApiResponse(response);
  }

  Future<void> update(ProductDto dto) async {
    final response = await _dio.put<Map<String, dynamic>>(ApiEndpoints.productUpdate(dto.id!), data: dto.toMap());
    ApiResponse(response);
  }

  Future<void> delete(int id) => _dio.delete(ApiEndpoints.productDestroy(id));
}

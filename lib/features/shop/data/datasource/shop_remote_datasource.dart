import 'package:dio/dio.dart';
import 'package:mepov/cores/dtos/shop_dto.dart';
import 'package:mepov/cores/models/shop.dart';
import 'package:mepov/cores/network/api_endpoints.dart';
import 'package:mepov/cores/network/api_response.dart';

class ShopRemoteDatasource {
  ShopRemoteDatasource({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<List<Shop>> getAll() async {
    final response = await _dio.get<Map<String, dynamic>>(ApiEndpoints.shops);
    final api = ApiResponse(response);
    final list = api.data?['shops'] as List<dynamic>? ?? [];
    return list
        .map((e) => ShopDto.fromMap(e as Map<String, dynamic>).toModel())
        .toList();
  }
}

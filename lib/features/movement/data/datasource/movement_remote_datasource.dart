import 'package:dio/dio.dart';
import 'package:mepov/cores/network/api_endpoints.dart';

class MovementRemoteDatasource {
  MovementRemoteDatasource({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<void> create(Map<String, dynamic> dto) =>
      _dio.post(ApiEndpoints.movementStore(dto['product_id'] as String), data: dto);

  Future<void> update(String id, Map<String, dynamic> dto) => _dio.put(ApiEndpoints.movementUpdate(id), data: dto);
}

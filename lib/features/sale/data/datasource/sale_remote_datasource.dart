import 'package:dio/dio.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/network/api_endpoints.dart';

class SaleRemoteDatasource {
  SaleRemoteDatasource({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<Sale> create(Map<String, dynamic> dto) async {
    final response = await _dio.post(ApiEndpoints.saleStore, data: dto);
    return Sale.fromMap(response.data['data'] as Map<String, dynamic>);
  }
}

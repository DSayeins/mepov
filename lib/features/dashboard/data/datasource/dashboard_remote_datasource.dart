import 'package:dio/dio.dart';
import 'package:mepov/cores/models/dashboard_data.dart';
import 'package:mepov/cores/network/api_endpoints.dart';

class DashboardRemoteDatasource {
  DashboardRemoteDatasource({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<DashboardData> get() async {
    final response = await _dio.get(ApiEndpoints.dashboard);
    return DashboardData.fromMap(response.data['data'] as Map<String, dynamic>);
  }
}

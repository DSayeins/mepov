import 'package:dio/dio.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/cores/network/api_endpoints.dart';

class PaymentRemoteDatasource {
  PaymentRemoteDatasource({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<Payment> create(Map<String, dynamic> dto) async {
    final response = await _dio.post(ApiEndpoints.paymentStore, data: dto);
    return Payment.fromMap(response.data['data'] as Map<String, dynamic>);
  }
}

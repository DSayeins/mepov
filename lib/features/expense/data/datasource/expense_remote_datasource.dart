import 'package:dio/dio.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/network/api_endpoints.dart';

class ExpenseRemoteDatasource {
  ExpenseRemoteDatasource({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<Expense> create(Map<String, dynamic> dto) async {
    final response = await _dio.post(ApiEndpoints.expenseStore, data: dto);
    return Expense.fromMap(response.data['data'] as Map<String, dynamic>);
  }

  Future<Expense> update(String id, Map<String, dynamic> dto) async {
    final response = await _dio.put(ApiEndpoints.expenseUpdate(id), data: dto);
    return Expense.fromMap(response.data['data'] as Map<String, dynamic>);
  }

  Future<void> destroy(String id) async {
    await _dio.delete(ApiEndpoints.expenseDestroy(id));
  }
}

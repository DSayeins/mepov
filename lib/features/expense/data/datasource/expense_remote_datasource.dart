import 'package:dio/dio.dart';
import 'package:mepov/cores/dtos/expense_dto.dart';
import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/cores/network/api_endpoints.dart';

class ExpenseRemoteDatasource {
  ExpenseRemoteDatasource({required Dio dio}) : _dio = dio;

  final Dio _dio;

  Future<List<Expense>> getAll() async {
    final response = await _dio.get(ApiEndpoints.expenses);
    final list = response.data['data'] as List<dynamic>? ?? [];
    return list.map((e) => Expense.fromMap(e as Map<String, dynamic>)).toList();
  }

  Future<Expense> create(ExpenseDto dto) async {
    final response = await _dio.post(ApiEndpoints.expenseStore, data: dto.toMap());
    return Expense.fromMap(response.data['data'] as Map<String, dynamic>);
  }

  Future<Expense> update(int id, ExpenseDto dto) async {
    final response = await _dio.put(ApiEndpoints.expenseUpdate(id), data: dto.toMap());
    return Expense.fromMap(response.data['data'] as Map<String, dynamic>);
  }

  Future<void> destroy(int id) async {
    await _dio.delete(ApiEndpoints.expenseDestroy(id));
  }
}

import 'package:dio/dio.dart';
import 'package:mepov/cores/network/api_endpoints.dart';
import 'package:mepov/cores/sync/sync_result.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class SyncService {
  SyncService({required Database db, required Dio dio})
      : _db = db,
        _dio = dio;

  bool _isRunning = false;

  final Database _db;
  final Dio _dio;

  Future<SyncResult> replay() async {
    if (_isRunning) return const SyncResult(synced: 0, failed: 0, pending: 0);
    _isRunning = true;
    try {
      final payload = await _buildPayload();

      try {
        await _dio.post(ApiEndpoints.sync, data: payload);
        return const SyncResult(synced: 1, failed: 0, pending: 0);
      } on DioException catch (e) {
        if (e.response == null || (e.response!.statusCode ?? 0) >= 500) {
          return const SyncResult(synced: 0, failed: 0, pending: 1);
        }
        return const SyncResult(synced: 0, failed: 1, pending: 0);
      }
    } finally {
      _isRunning = false;
    }
  }

  Future<Map<String, dynamic>> _buildPayload() async {
    final products  = await _db.query('products');
    final expenses  = await _db.query('expenses');
    final sales     = await _db.query('sales');
    final saleItems = await _db.query('sale_items');
    final movements = await _db.query('movements');
    final payments  = await _db.query('payments');
    final clients   = await _db.query('clients', where: 'id IS NOT NULL');

    return {
      'products':   products,
      'expenses':   expenses,
      'clients':    clients,
      'sales':      sales,
      'sale_items': saleItems,
      'movements':  movements,
      'payments':   payments,
    };
  }
}

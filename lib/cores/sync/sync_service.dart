import 'package:dio/dio.dart';
import 'package:mepov/cores/network/api_endpoints.dart';
import 'package:mepov/cores/services/network_log_service.dart';
import 'package:mepov/cores/sync/sync_issue.dart';
import 'package:mepov/cores/sync/sync_result.dart';
import 'package:mepov/cores/sync/sync_status_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class SyncService {
  SyncService({
    required Database db,
    required Dio dio,
    required NetworkLogService networkLog,
    required SyncStatusService status,
  }) : _db = db,
       _dio = dio,
       _networkLog = networkLog,
       _status = status;

  bool _isRunning = false;

  final Database _db;
  final Dio _dio;
  final NetworkLogService _networkLog;
  final SyncStatusService _status;

  Future<SyncResult> replay() async {
    if (_isRunning) return const SyncResult(synced: 0, failed: 0, pending: 0);
    _isRunning = true;
    try {
      final payload = await _buildPayload();

      try {
        await _dio.post(ApiEndpoints.sync, data: payload);
        _status.clear();
        return const SyncResult(synced: 1, failed: 0, pending: 0);
      } on DioException catch (e) {
        // Pas de réponse (réseau) : nouvel essai au prochain passage, sans problème à signaler.
        if (e.response == null) return const SyncResult(synced: 0, failed: 0, pending: 1);

        final issue = _issueOf(e.response!);
        _networkLog.write('[Sync] ${e.response!.statusCode} ${_describe(issue)}');
        _status.report(issue);
        return issue is SyncServerError
            ? SyncResult(synced: 0, failed: 0, pending: 1, issue: issue)
            : SyncResult(synced: 0, failed: 1, pending: 0, issue: issue);
      }
    } finally {
      _isRunning = false;
    }
  }

  /// Traduit la réponse du serveur (codes documentés par le backend, section 4.3).
  static SyncIssue _issueOf(Response<dynamic> response) {
    final body = response.data is Map ? response.data as Map : const {};
    return switch (response.statusCode) {
      401 => const SyncUnauthorized(),
      403 => const SyncNoShop(),
      422 => SyncInvalidData([...?(body['errors'] as Map?)?.keys.map((k) => '$k')]),
      _ => SyncServerError(body['reference'] as String?),
    };
  }

  /// Détail utile au backend : champs en cause (422) ou référence de l'erreur (500).
  static String _describe(SyncIssue issue) => switch (issue) {
    SyncInvalidData(:final fields) => 'champs=${fields.join(', ')}',
    SyncServerError(:final reference) => 'reference=${reference ?? '—'}',
    SyncUnauthorized() || SyncNoShop() || SyncTransferRejected() => issue.runtimeType.toString(),
  };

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

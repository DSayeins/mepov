import 'package:mepov/features/log/domain/models/activity_log.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class ActivityLogLocalDatasource {
  const ActivityLogLocalDatasource(this._db);

  final Database _db;

  Future<void> insert(ActivityLog log) async {
    await _db.insert('activity_logs', log.toMap());
  }

  Future<List<ActivityLog>> getAll({int limit = 200}) async {
    final rows = await _db.query(
      'activity_logs',
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return rows.map(ActivityLog.fromMap).toList();
  }

  /// Supprime les entrées antérieures à [limit] ; renvoie le nombre de lignes supprimées.
  Future<int> deleteOlderThan(DateTime limit) =>
      _db.delete('activity_logs', where: 'created_at < ?', whereArgs: [limit.toIso8601String()]);
}

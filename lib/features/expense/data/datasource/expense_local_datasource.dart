import 'package:mepov/cores/models/expense.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class ExpenseLocalDatasource {
  const ExpenseLocalDatasource(this._db);

  final Database _db;

  Future<List<Expense>> getAll() async {
    final rows = await _db.query('expenses', orderBy: 'date DESC');
    return rows.map(Expense.fromMap).toList();
  }

  Future<void> saveAll(List<Expense> expenses) async {
    final batch = _db.batch();
    for (final e in expenses) {
      batch.insert(
        'expenses',
        e.toMap()..['id'] = e.id,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> delete(int id) async {
    await _db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }
}

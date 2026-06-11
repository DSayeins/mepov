import 'package:mepov/cores/models/expense.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class ExpenseLocalDatasource {
  const ExpenseLocalDatasource(this._db);

  final Database _db;

  Future<List<Expense>> getAll() async {
    final rows = await _db.query('expenses', orderBy: 'created_at DESC');
    return rows.map(Expense.fromMap).toList();
  }

  Future<void> create(Expense expense) async {
    await _db.insert('expenses', {...expense.toMap(), 'id': expense.id});
  }

  Future<void> update(Expense expense) async {
    await _db.update('expenses', expense.toMap(), where: 'id = ?', whereArgs: [expense.id]);
  }

  Future<void> delete(String id) async {
    await _db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }
}

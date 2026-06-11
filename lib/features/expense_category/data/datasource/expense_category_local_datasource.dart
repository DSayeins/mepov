import 'package:mepov/cores/models/expense_category.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class ExpenseCategoryLocalDatasource {
  const ExpenseCategoryLocalDatasource(this._db);

  final Database _db;

  Future<List<ExpenseCategory>> getAll() async {
    final rows = await _db.query('expense_categories', orderBy: 'name ASC');
    return rows.map(ExpenseCategory.fromMap).toList();
  }

  Future<void> create(ExpenseCategory category) async {
    await _db.insert('expense_categories', {...category.toMap(), 'id': category.id});
  }

  Future<void> update(ExpenseCategory category) async {
    await _db.update('expense_categories', category.toMap(), where: 'id = ?', whereArgs: [category.id]);
  }

  Future<void> delete(String id) async {
    await _db.delete('expense_categories', where: 'id = ?', whereArgs: [id]);
  }
}

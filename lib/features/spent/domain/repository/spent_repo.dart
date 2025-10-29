import 'package:mepov/cores/models/expense.dart';

abstract class SpentRepo {
  Future<List<Expense>> getAll();

  Future<List<Expense>> getAllByCasher(int id);

  Future<void> store(Expense spent);

  Future<void> delete(int id);
}

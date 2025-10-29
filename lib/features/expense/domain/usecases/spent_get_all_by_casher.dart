import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/features/expense/domain/repository/spent_repo.dart';

class SpentGetAllByCasher {
  final SpentRepo _repo;

  SpentGetAllByCasher({repo}) : _repo = repo;

  Future<List<Expense>> call(int id) {
    return _repo.getAllByCasher(id);
  }
}

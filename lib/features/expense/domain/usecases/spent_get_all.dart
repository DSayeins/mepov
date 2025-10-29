import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/features/expense/domain/repository/spent_repo.dart';

class SpentGetAll {
  final SpentRepo _repo;

  SpentGetAll({repo}) : _repo = repo;

  Future<List<Expense>> call() async {
    return await _repo.getAll();
  }
}

import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/features/expense/domain/repository/spent_repo.dart';

class SpentStore {
  final SpentRepo _repo;

  SpentStore({repo}) : _repo = repo;

  Future<void> call(Expense spent) async {
    await _repo.store(spent);
  }
}

import 'package:mepov/cores/models/spent.dart';
import 'package:mepov/features/spent/domain/repository/spent_repo.dart';

class SpentStore {
  final SpentRepo _repo;

  SpentStore({repo}) : _repo = repo;

  Future<void> call(Spent spent) async {
    await _repo.store(spent);
  }
}

import 'package:mepov/cores/models/spent.dart';
import 'package:mepov/features/spent/domain/repository/spent_repo.dart';

class SpentGetAllByCasher {
  final SpentRepo _repo;

  SpentGetAllByCasher({repo}) : _repo = repo;

  Future<List<Spent>> call(int id) {
    return _repo.getAllByCasher(id);
  }
}

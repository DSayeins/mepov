import 'package:mepov/cores/models/spent.dart';
import 'package:mepov/features/spent/domain/repository/spent_repo.dart';

class SpentGetAll {
  final SpentRepo _repo;

  SpentGetAll({repo}) : _repo = repo;

  Future<List<Spent>> call() async {
    return await _repo.getAll();
  }
}

import 'package:mepov/features/expense/domain/repository/spent_repo.dart';

class SpentDelete {
  final SpentRepo _repo;

  SpentDelete({repo}) : _repo = repo;

  Future<void> call(int id) async {
    await _repo.delete(id);
  }
}

import 'package:mepov/features/bring_back/domain/repository/bring_back_repo.dart';

class BringBackDelete {
  final BringBackRepo _repo;

  BringBackDelete({repo}) : _repo = repo;

  Future<void> call(int id) async {
    await _repo.delete(id);
  }
}

import 'package:mepov/cores/models/bring_back.dart';
import 'package:mepov/features/bring_back/domain/repository/bring_back_repo.dart';

class BringBackGetAll {
  final BringBackRepo _repo;

  BringBackGetAll({repo}) : _repo = repo;

  Future<List<BringBack>> call() async {
    return await _repo.getAll();
  }
}

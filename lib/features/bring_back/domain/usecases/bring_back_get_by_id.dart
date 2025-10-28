import 'package:mepov/cores/models/bring_back.dart';
import 'package:mepov/features/bring_back/domain/repository/bring_back_repo.dart';

class BringBackGetById {
  final BringBackRepo _repo;

  BringBackGetById({repo}) : _repo = repo;

  Future<BringBack> call(int id) async {
    return await _repo.getById(id);
  }
}

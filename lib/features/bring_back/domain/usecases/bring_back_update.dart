import 'package:mepov/cores/models/bring_back.dart';
import 'package:mepov/features/bring_back/domain/repository/bring_back_repo.dart';

class BringBackUpdate {
  final BringBackRepo _repo;

  BringBackUpdate({repo}) : _repo = repo;

  Future<void> call(BringBack bringBack) async {
    await _repo.update(bringBack);
  }
}

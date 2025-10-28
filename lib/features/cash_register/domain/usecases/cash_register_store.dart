import 'package:mepov/features/cash_register/domain/repository/cash_register_repo.dart';

class CashRegisterStore {
  final CashRegisterRepo _repo;

  CashRegisterStore(repo) : _repo = repo;

  Future<void> call() async {
    await _repo.store();
  }
}

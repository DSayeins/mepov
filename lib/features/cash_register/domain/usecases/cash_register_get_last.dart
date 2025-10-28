import 'package:mepov/cores/models/cash_register.dart';
import 'package:mepov/features/cash_register/domain/repository/cash_register_repo.dart';

class CashRegisterGetLast {
  final CashRegisterRepo _repo;

  CashRegisterGetLast(repo) : _repo = repo;

  Future<CashRegister?> call() async {
    return await _repo.getLast();
  }
}

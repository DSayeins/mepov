import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/features/cash_register/domain/repository/cash_register_repo.dart';

class CashRegisterGetLast {
  final CashRegisterRepo _repo;

  CashRegisterGetLast(repo) : _repo = repo;

  Future<Cashier?> call() async {
    return await _repo.getLast();
  }
}

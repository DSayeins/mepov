import 'package:mepov/cores/models/cashier.dart';
import 'package:mepov/features/cash_register/domain/repository/cash_register_repo.dart';

class CashRegisterGetAll {
  final CashRegisterRepo repo;

  CashRegisterGetAll(this.repo);

  Future<List<Cashier>> call() async {
    return await repo.getAll();
  }
}

import 'package:mepov/cores/models/expense.dart';
import 'package:mepov/features/cash_register/domain/repository/cash_register_repo.dart';

class CashRegisterGetSpends {
  final CashRegisterRepo _repo;

  CashRegisterGetSpends(this._repo);

  Future<List<Expense>> call(int cashRegisterId) async {
    return await _repo.getSpendsByCashRegister(cashRegisterId);
  }
}

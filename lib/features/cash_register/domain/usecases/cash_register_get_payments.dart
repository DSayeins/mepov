import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/features/cash_register/domain/repository/cash_register_repo.dart';

class CashRegisterGetPayments {
  final CashRegisterRepo _repo;

  CashRegisterGetPayments(this._repo);

  Future<List<Payment>> call(int cashRegisterId) async {
    return _repo.getPayments(cashRegisterId);
  }
}

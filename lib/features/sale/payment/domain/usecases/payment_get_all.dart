import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/features/sale/payment/domain/repository/payment_repo.dart';

class PaymentGetAll {
  final PaymentRepo repo;

  PaymentGetAll(this.repo);

  Future<List<Payment>> call(int cashRegisterId) async {
    return await repo.getAllByCashRegister(cashRegisterId);
  }
}

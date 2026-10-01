import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/features/payment/domain/repository/payment_repository.dart';

class PayCredit {
  const PayCredit(this._repository);

  final PaymentRepository _repository;

  Future<Either<Failure, Unit>> call({
    required String clientId,
    required int amount,
    required PaymentMethod method,
  }) => _repository.payCredit(clientId: clientId, amount: amount, method: method);
}

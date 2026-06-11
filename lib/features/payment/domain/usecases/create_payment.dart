import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/features/payment/domain/repository/payment_repository.dart';

class CreatePayment {
  const CreatePayment(this._repository);

  final PaymentRepository _repository;

  Future<Either<Failure, Unit>> call(Payment payment) => _repository.createPayment(payment);
}

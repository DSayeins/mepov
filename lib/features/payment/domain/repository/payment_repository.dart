import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/payment.dart';

abstract class PaymentRepository {
  /// Enregistre un paiement sur une vente à crédit.
  Future<Either<Failure, Unit>> createPayment(Payment payment);
}

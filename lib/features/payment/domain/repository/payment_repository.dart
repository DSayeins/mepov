import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/payment_method.dart';

abstract class PaymentRepository {
  /// Règle [amount] sur les ventes à crédit en attente de [clientId], en une seule opération.
  Future<Either<Failure, Unit>> payCredit({
    required String clientId,
    required int amount,
    required PaymentMethod method,
  });
}

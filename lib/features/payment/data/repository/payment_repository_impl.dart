import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/features/payment/data/datasource/payment_local_datasource.dart';
import 'package:mepov/features/payment/domain/models/payment_allocation.dart';
import 'package:mepov/features/payment/domain/repository/payment_repository.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  PaymentRepositoryImpl({required PaymentLocalDatasource localDatasource}) : _local = localDatasource;

  final PaymentLocalDatasource _local;

  @override
  Future<Either<Failure, Unit>> payCredit({
    required String clientId,
    required int amount,
    required PaymentMethod method,
  }) async {
    try {
      await _local.payCredit(clientId: clientId, amount: amount, method: method, at: DateTime.now());
      return const Right(unit);
    } on OverpaymentException {
      return const Left(ValidationFailure(message: AppTexts.creditPaymentExceed));
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }
}

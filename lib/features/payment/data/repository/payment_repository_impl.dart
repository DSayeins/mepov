import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/payment.dart';
import 'package:mepov/features/payment/data/datasource/payment_local_datasource.dart';
import 'package:mepov/features/payment/domain/repository/payment_repository.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  PaymentRepositoryImpl({required PaymentLocalDatasource localDatasource}) : _local = localDatasource;

  final PaymentLocalDatasource _local;

  @override
  Future<Either<Failure, Unit>> createPayment(Payment payment) async {
    await _local.create(payment);

    return Right(unit);
  }
}

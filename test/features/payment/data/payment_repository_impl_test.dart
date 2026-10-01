import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/features/payment/data/datasource/payment_local_datasource.dart';
import 'package:mepov/features/payment/data/repository/payment_repository_impl.dart';
import 'package:mepov/features/payment/domain/models/payment_allocation.dart';
import 'package:mocktail/mocktail.dart';

class _MockDatasource extends Mock implements PaymentLocalDatasource {}

void main() {
  late _MockDatasource datasource;
  late PaymentRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(PaymentMethod.cash);
    registerFallbackValue(DateTime(2026));
  });

  setUp(() {
    datasource = _MockDatasource();
    repository = PaymentRepositoryImpl(localDatasource: datasource);
  });

  void stubPay(Future<void> Function() answer) => when(
    () => datasource.payCredit(
      clientId: any(named: 'clientId'),
      amount: any(named: 'amount'),
      method: any(named: 'method'),
      at: any(named: 'at'),
    ),
  ).thenAnswer((_) => answer());

  Future<Either<Failure, Unit>> pay() => repository.payCredit(clientId: 'awa', amount: 1000, method: PaymentMethod.cash);

  test('succès → Right(unit)', () async {
    stubPay(() async {});
    expect(await pay(), const Right<Failure, Unit>(unit));
  });

  test('surpaiement → ValidationFailure avec le message dédié', () async {
    stubPay(() async => throw const OverpaymentException());
    final failure = (await pay()).fold((f) => f, (_) => null);
    expect(failure, isA<ValidationFailure>());
    expect(failure!.message, AppTexts.creditPaymentExceed);
  });

  test('erreur de base → DatabaseFailure au lieu de laisser remonter l\'exception', () async {
    stubPay(() async => throw StateError('disk I/O error'));
    expect((await pay()).fold((f) => f, (_) => null), isA<DatabaseFailure>());
  });
}

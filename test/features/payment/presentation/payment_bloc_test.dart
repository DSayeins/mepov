import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/convert.dart';
import 'package:mepov/cores/models/client.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/features/credit/presentation/bloc/credit_count_cubit.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mepov/features/payment/domain/usecases/pay_credit.dart';
import 'package:mepov/features/payment/presentation/bloc/payment_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockPayCredit extends Mock implements PayCredit {}

class _MockCreditCount extends Mock implements CreditCountCubit {}

class _MockActivityLog extends Mock implements ActivityLogService {}

void main() {
  late _MockPayCredit payCredit;
  late _MockCreditCount creditCount;
  late _MockActivityLog activityLog;

  final client = Client(id: 'awa', name: 'Awa Diop', createdAt: DateTime(2026));

  setUpAll(() {
    registerFallbackValue(ActivityAction.login);
    registerFallbackValue(PaymentMethod.cash);
  });

  setUp(() {
    payCredit = _MockPayCredit();
    creditCount = _MockCreditCount();
    activityLog = _MockActivityLog();
    when(() => creditCount.load()).thenAnswer((_) async {});
    when(() => activityLog.log(any(), details: any(named: 'details'))).thenAnswer((_) async {});
  });

  PaymentBloc buildBloc() =>
      PaymentBloc(payCredit: payCredit, creditCountCubit: creditCount, activityLogService: activityLog);

  void stubPay(Either<Failure, Unit> result) => when(
    () => payCredit(clientId: any(named: 'clientId'), amount: any(named: 'amount'), method: any(named: 'method')),
  ).thenAnswer((_) async => result);

  blocTest<PaymentBloc, PaymentState>(
    'règlement réussi → PaymentCreated, compteur rafraîchi, journal détaillé',
    build: buildBloc,
    setUp: () => stubPay(const Right(unit)),
    act: (bloc) => bloc.add(PayCreditRequested(client: client, amount: 6000, method: PaymentMethod.wave)),
    expect: () => [PaymentLoading(), PaymentCreated()],
    verify: (_) {
      verify(() => payCredit(clientId: 'awa', amount: 6000, method: PaymentMethod.wave)).called(1);
      verify(() => creditCount.load()).called(1);
      verify(
        () => activityLog.log(
          ActivityAction.paymentCreated,
          details: 'Awa Diop · ${Convert.numberToDisplay(6000)} · Wave',
        ),
      ).called(1);
    },
  );

  blocTest<PaymentBloc, PaymentState>(
    'règlement refusé → PaymentFailure, rien journalisé',
    build: buildBloc,
    setUp: () => stubPay(const Left(ValidationFailure(message: 'trop'))),
    act: (bloc) => bloc.add(PayCreditRequested(client: client, amount: 99999, method: PaymentMethod.cash)),
    expect: () => [PaymentLoading(), const PaymentFailure('trop')],
    verify: (_) {
      verifyNever(() => activityLog.log(any(), details: any(named: 'details')));
      verifyNever(() => creditCount.load());
    },
  );
}

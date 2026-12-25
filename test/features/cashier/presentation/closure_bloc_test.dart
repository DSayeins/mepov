import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/features/cashier/domain/models/current_register.dart';
import 'package:mepov/features/cashier/domain/usecases/close_cash_register.dart';
import 'package:mepov/features/cashier/domain/usecases/get_current_register.dart';
import 'package:mepov/features/cashier/domain/usecases/print_ticket_z.dart';
import 'package:mepov/features/cashier/presentation/bloc/closure_bloc.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockGet extends Mock implements GetCurrentRegister {}

class _MockClose extends Mock implements CloseCashRegister {}

class _MockPrint extends Mock implements PrintTicketZ {}

class _MockLog extends Mock implements ActivityLogService {}

void main() {
  late _MockGet getRegister;
  late _MockClose close;
  late _MockPrint print;
  late _MockLog log;

  final register = CurrentRegister(
    start: DateTime(2026, 11, 1),
    entry: CashierEntry(id: 'e', createdAt: DateTime(2026, 11, 2), paymentsByMethod: const {PaymentMethod.cash: 1000}),
  );
  final emptyRegister = CurrentRegister(
    start: DateTime(2026, 11, 1),
    entry: CashierEntry(id: 'e', createdAt: DateTime(2026, 11, 2)),
  );

  CashierClosure closure(int gap) => CashierClosure(
    id: 'c1',
    number: 3,
    shopId: 's1',
    shopName: 'Boutique',
    periodStart: DateTime(2026, 11, 1),
    periodEnd: DateTime(2026, 11, 2),
    paymentsByMethod: const {PaymentMethod.cash: 1000},
    expense: 0,
    refund: 0,
    cashExpense: 0,
    cashRefund: 0,
    salesCount: 1,
    expensesCount: 0,
    expected: 1000,
    counted: 1000 + gap,
    gap: gap,
    userId: 'u1',
    userName: 'Admin',
    createdAt: DateTime(2026, 11, 2),
  );

  Future<Either<Failure, CashierClosure>> callClose() => close(
    counted: any(named: 'counted'),
    reason: any(named: 'reason'),
    comment: any(named: 'comment'),
  );

  void stubClose(Either<Failure, CashierClosure> result) => when(() => callClose()).thenAnswer((_) async => result);

  setUpAll(() {
    registerFallbackValue(ActivityAction.login);
    registerFallbackValue(closure(0));
  });

  setUp(() {
    getRegister = _MockGet();
    close = _MockClose();
    print = _MockPrint();
    log = _MockLog();
    when(() => log.log(any(), details: any(named: 'details'))).thenAnswer((_) async {});
  });

  ClosureBloc build() => ClosureBloc(
    getCurrentRegister: getRegister,
    closeCashRegister: close,
    printTicketZ: print,
    activityLogService: log,
  );

  blocTest<ClosureBloc, ClosureState>(
    'chargement : Loading puis Ready',
    setUp: () => when(() => getRegister()).thenAnswer((_) async => Right(register)),
    build: build,
    act: (b) => b.add(const ClosureLoadRequested()),
    expect: () => [const ClosureLoading(), ClosureReady(register)],
  );

  blocTest<ClosureBloc, ClosureState>(
    'chargement en échec : Loading puis Failure',
    setUp: () => when(() => getRegister()).thenAnswer((_) async => const Left(DatabaseFailure(message: 'x'))),
    build: build,
    act: (b) => b.add(const ClosureLoadRequested()),
    expect: () => [const ClosureLoading(), const ClosureFailure('x')],
  );

  blocTest<ClosureBloc, ClosureState>(
    'comptage avec écart : journalisé, état inchangé',
    build: build,
    seed: () => ClosureReady(register),
    act: (b) => b.add(const ClosureCounted(700)),
    expect: () => <ClosureState>[],
    verify: (_) => verify(() => log.log(ActivityAction.cashierCounted, details: 'Compté 700 · Écart -300')).called(1),
  );

  blocTest<ClosureBloc, ClosureState>(
    'comptage juste : rien au journal',
    build: build,
    seed: () => ClosureReady(register),
    act: (b) => b.add(const ClosureCounted(1000)),
    verify: (_) => verifyNever(() => log.log(any(), details: any(named: 'details'))),
  );

  blocTest<ClosureBloc, ClosureState>(
    'validation avec écart négatif : Submitting, Done et journal signé',
    setUp: () => stubClose(Right(closure(-1500))),
    build: build,
    seed: () => ClosureReady(register),
    act: (b) => b.add(const ClosureSubmitted(counted: -500)),
    expect: () => [ClosureSubmitting(register), ClosureDone(closure(-1500))],
    verify: (_) => verify(() => log.log(ActivityAction.cashierClosed, details: 'Z n°3 · Écart -1 500')).called(1),
  );

  blocTest<ClosureBloc, ClosureState>(
    'validation avec écart positif : journal avec +',
    setUp: () => stubClose(Right(closure(1500))),
    build: build,
    seed: () => ClosureReady(register),
    act: (b) => b.add(const ClosureSubmitted(counted: 2500)),
    verify: (_) => verify(() => log.log(ActivityAction.cashierClosed, details: 'Z n°3 · Écart +1 500')).called(1),
  );

  blocTest<ClosureBloc, ClosureState>(
    'validation sans écart : journal Juste',
    setUp: () => stubClose(Right(closure(0))),
    build: build,
    seed: () => ClosureReady(register),
    act: (b) => b.add(const ClosureSubmitted(counted: 1000)),
    verify: (_) => verify(() => log.log(ActivityAction.cashierClosed, details: 'Z n°3 · Juste')).called(1),
  );

  blocTest<ClosureBloc, ClosureState>(
    'échec de la clôture : Submitting puis Failure, pas de journal',
    setUp: () => stubClose(const Left(DatabaseFailure(message: 'boom'))),
    build: build,
    seed: () => ClosureReady(register),
    act: (b) => b.add(const ClosureSubmitted(counted: 1000)),
    expect: () => [ClosureSubmitting(register), const ClosureFailure('boom')],
    verify: (_) => verifyNever(() => log.log(any(), details: any(named: 'details'))),
  );

  blocTest<ClosureBloc, ClosureState>(
    "deux ClosureSubmitted d'affilée : un seul appel à CloseCashRegister",
    setUp: () => when(() => callClose()).thenAnswer((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return Right(closure(0));
    }),
    build: build,
    seed: () => ClosureReady(register),
    act: (b) => b
      ..add(const ClosureSubmitted(counted: 1000))
      ..add(const ClosureSubmitted(counted: 1000)),
    wait: const Duration(milliseconds: 100),
    verify: (_) {
      verify(() => callClose()).called(1);
      verify(() => log.log(any(), details: any(named: 'details'))).called(1);
    },
  );

  blocTest<ClosureBloc, ClosureState>(
    'caisse vide : aucun appel',
    build: build,
    seed: () => ClosureReady(emptyRegister),
    act: (b) => b.add(const ClosureSubmitted(counted: 0)),
    expect: () => <ClosureState>[],
    verify: (_) => verifyNever(() => callClose()),
  );

  blocTest<ClosureBloc, ClosureState>(
    'état non Ready : ClosureSubmitted ignoré',
    build: build,
    act: (b) => b.add(const ClosureSubmitted(counted: 0)),
    expect: () => <ClosureState>[],
    verify: (_) => verifyNever(() => callClose()),
  );

  blocTest<ClosureBloc, ClosureState>(
    'impression en échec : ClosureFailure',
    setUp: () => when(() => print(any())).thenAnswer((_) async => const Left(UnknownFailure(message: 'imp'))),
    build: build,
    act: (b) => b.add(TicketZPrintRequested(closure(0))),
    expect: () => [const ClosureFailure('imp')],
  );

  blocTest<ClosureBloc, ClosureState>(
    "impression réussie : pas de changement d'état",
    setUp: () => when(() => print(any())).thenAnswer((_) async => const Right(unit)),
    build: build,
    act: (b) => b.add(TicketZPrintRequested(closure(0))),
    expect: () => <ClosureState>[],
    verify: (_) => verify(() => print(any())).called(1),
  );
}

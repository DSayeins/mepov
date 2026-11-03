import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/features/cashier/domain/usecases/get_pending_closure.dart';
import 'package:mepov/features/cashier/services/closure_guard.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetPendingClosure extends Mock implements GetPendingClosure {}

void main() {
  late _MockGetPendingClosure getPendingClosure;

  setUp(() => getPendingClosure = _MockGetPendingClosure());

  test('refresh : caisse de la veille en attente → pending vrai et notification', () async {
    when(() => getPendingClosure()).thenAnswer((_) async => const Right(true));
    final guard = ClosureGuard(getPendingClosure);
    var notified = 0;
    guard.addListener(() => notified++);

    await guard.refresh();

    expect(guard.pending, isTrue);
    expect(notified, 1);
  });

  test('refresh : pas de changement → aucune notification', () async {
    when(() => getPendingClosure()).thenAnswer((_) async => const Right(false));
    final guard = ClosureGuard(getPendingClosure);
    var notified = 0;
    guard.addListener(() => notified++);

    await guard.refresh();

    expect(guard.pending, isFalse);
    expect(notified, 0);
  });

  test('refresh : échec du use case → pending inchangé', () async {
    when(() => getPendingClosure()).thenAnswer((_) async => const Right(true));
    final guard = ClosureGuard(getPendingClosure);
    await guard.refresh();
    when(() => getPendingClosure()).thenAnswer((_) async => const Left(DatabaseFailure()));
    var notified = 0;
    guard.addListener(() => notified++);

    await guard.refresh();

    expect(guard.pending, isTrue);
    expect(notified, 0);
  });

  // testWidgets fait tourner le test dans une zone fakeAsync : `pump(durée)` avance les minuteurs.
  testWidgets('start : passage au lendemain + tick du minuteur → nouveau refresh', (tester) async {
    when(() => getPendingClosure()).thenAnswer((_) async => const Right(false));
    var now = DateTime(2026, 11, 2, 23, 58);
    final guard = ClosureGuard(getPendingClosure, clock: () => now);

    guard.start();
    await tester.pump();
    verify(() => getPendingClosure()).called(1);

    // Même jour : le tick ne relance pas la vérification.
    now = DateTime(2026, 11, 2, 23, 59);
    await tester.pump(const Duration(minutes: 1));
    verifyNever(() => getPendingClosure());

    // Minuit passé : la caisse de la veille est désormais en attente.
    when(() => getPendingClosure()).thenAnswer((_) async => const Right(true));
    now = DateTime(2026, 11, 3, 0, 0);
    await tester.pump(const Duration(minutes: 1));
    verify(() => getPendingClosure()).called(1);
    expect(guard.pending, isTrue);

    guard.stop();
    // Arrêtée : plus aucun tick.
    now = DateTime(2026, 11, 4);
    await tester.pump(const Duration(minutes: 2));
    verifyNever(() => getPendingClosure());
  });

  testWidgets('start : une vérification en échec est retentée au tick suivant, même jour', (tester) async {
    when(() => getPendingClosure()).thenAnswer((_) async => const Left(DatabaseFailure()));
    final guard = ClosureGuard(getPendingClosure, clock: () => DateTime(2026, 11, 3, 8));

    guard.start();
    await tester.pump();
    verify(() => getPendingClosure()).called(1);

    when(() => getPendingClosure()).thenAnswer((_) async => const Right(true));
    await tester.pump(const Duration(minutes: 1));
    verify(() => getPendingClosure()).called(1);
    expect(guard.pending, isTrue);

    // Vérification réussie : plus de relance tant que le jour ne change pas.
    await tester.pump(const Duration(minutes: 1));
    verifyNever(() => getPendingClosure());
    guard.stop();
  });
}

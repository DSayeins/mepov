import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/models/user.dart';
import 'package:mepov/cores/services/shop_service.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/features/cashier/data/datasource/closure_local_datasource.dart';
import 'package:mepov/features/cashier/data/repository/closure_repository_impl.dart';
import 'package:mepov/features/cashier/data/service/ticket_z_service.dart';
import 'package:mepov/features/cashier/domain/models/current_register.dart';
import 'package:mocktail/mocktail.dart';

class _MockDatasource extends Mock implements ClosureLocalDatasource {}

class _MockTicketZ extends Mock implements TicketZService {}

void main() {
  final now = DateTime(2026, 11, 2, 18);
  late _MockDatasource datasource;
  late _MockTicketZ ticketZ;
  late ShopService shop;
  late UserService user;
  late ClosureRepositoryImpl repository;

  setUp(() {
    datasource = _MockDatasource();
    ticketZ = _MockTicketZ();
    shop = ShopService();
    user = UserService();
    repository = ClosureRepositoryImpl(
      localDatasource: datasource,
      shopService: shop,
      userService: user,
      ticketZService: ticketZ,
      clock: () => now,
    );
  });

  void stubClose() {
    when(
      () => datasource.close(
        shopId: any(named: 'shopId'),
        shopName: any(named: 'shopName'),
        counted: any(named: 'counted'),
        reason: any(named: 'reason'),
        comment: any(named: 'comment'),
        userId: any(named: 'userId'),
        userName: any(named: 'userName'),
        now: any(named: 'now'),
      ),
    ).thenThrow(StateError('disk'));
  }

  test('close transmet boutique, utilisateur et heure', () async {
    shop.setShop('s1', 'Boutique');
    user.set('Awa', UserRole.admin, id: 7);
    final closure = CashierClosure(
      id: 'c',
      number: 1,
      shopId: 's1',
      shopName: 'Boutique',
      periodStart: DateTime(2026, 11),
      periodEnd: now,
      paymentsByMethod: const {},
      expense: 0,
      refund: 0,
      cashExpense: 0,
      cashRefund: 0,
      salesCount: 0,
      expensesCount: 0,
      expected: 0,
      counted: 0,
      gap: 0,
      userId: '7',
      userName: 'Awa',
      createdAt: now,
    );
    when(
      () => datasource.close(
        shopId: 's1',
        shopName: 'Boutique',
        counted: 500,
        reason: ClosureReason.other,
        comment: 'note',
        userId: '7',
        userName: 'Awa',
        now: now,
      ),
    ).thenAnswer((_) async => closure);

    final result = await repository.close(counted: 500, reason: ClosureReason.other, comment: 'note');

    expect(result.fold((_) => null, (c) => c), closure);
  });

  test('shopId, boutique et utilisateur absents → valeurs par défaut', () async {
    stubClose();
    await repository.close(counted: 0);
    verify(
      () => datasource.close(
        shopId: '',
        shopName: AppTexts.appName,
        counted: 0,
        reason: null,
        comment: null,
        userId: '',
        userName: '',
        now: now,
      ),
    ).called(1);
  });

  test('close en erreur → DatabaseFailure', () async {
    stubClose();
    expect((await repository.close(counted: 0)).fold((f) => f, (_) => null), isA<DatabaseFailure>());
  });

  test('getCurrentRegister résume depuis le début jusqu\'à maintenant', () async {
    shop.setShop('s1', 'Boutique');
    final start = DateTime(2026, 11);
    final entry = CashierEntry(id: 'e', createdAt: start);
    when(() => datasource.currentStart('s1')).thenAnswer((_) async => start);
    when(() => datasource.summarize(start, now)).thenAnswer((_) async => entry);

    final result = await repository.getCurrentRegister();

    expect(result.fold((_) => null, (r) => r), CurrentRegister(start: start, entry: entry));
  });

  test('getCurrentRegister en erreur → DatabaseFailure', () async {
    when(() => datasource.currentStart(any())).thenThrow(StateError('disk'));
    expect((await repository.getCurrentRegister()).fold((f) => f, (_) => null), isA<DatabaseFailure>());
  });

  test('hasPending transmet la boutique et l\'heure ; erreur → DatabaseFailure', () async {
    shop.setShop('s1', 'Boutique');
    when(() => datasource.hasPending('s1', now)).thenAnswer((_) async => true);
    expect((await repository.hasPending()).fold((_) => null, (v) => v), isTrue);

    when(() => datasource.hasPending(any(), any())).thenThrow(StateError('disk'));
    expect((await repository.hasPending()).fold((f) => f, (_) => null), isA<DatabaseFailure>());
  });

  test('getClosures transmet la boutique et la période ; erreur → DatabaseFailure', () async {
    shop.setShop('s1', 'Boutique');
    final from = DateTime(2026, 10);
    when(() => datasource.getClosures('s1', from: from, to: now)).thenAnswer((_) async => []);
    expect((await repository.getClosures(from: from, to: now)).isRight(), isTrue);

    when(
      () => datasource.getClosures(
        any(),
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).thenThrow(StateError('x'));
    expect((await repository.getClosures()).fold((f) => f, (_) => null), isA<DatabaseFailure>());
  });

  test('printTicketZ imprime la clôture ; échec → UnknownFailure avec le message du ticket Z', () async {
    final closure = CashierClosure(
      id: 'c',
      number: 1,
      shopId: 's1',
      shopName: 'Boutique',
      periodStart: DateTime(2026, 11),
      periodEnd: now,
      paymentsByMethod: const {},
      expense: 0,
      refund: 0,
      cashExpense: 0,
      cashRefund: 0,
      salesCount: 0,
      expensesCount: 0,
      expected: 0,
      counted: 0,
      gap: 0,
      userId: '7',
      userName: 'Awa',
      createdAt: now,
    );
    when(() => ticketZ.print(closure)).thenAnswer((_) async {});
    expect(await repository.printTicketZ(closure), const Right<Failure, Unit>(unit));
    verify(() => ticketZ.print(closure)).called(1);

    when(() => ticketZ.print(closure)).thenThrow(StateError('imprimante'));
    final failure = (await repository.printTicketZ(closure)).fold((f) => f, (_) => null);
    expect(failure, isA<UnknownFailure>());
    expect(failure!.message, AppTexts.ticketZError);
  });

  test('CurrentRegister.isEmpty : vide sans opération, non vide avec un paiement', () {
    final start = DateTime(2026, 11);
    expect(
      CurrentRegister(
        start: start,
        entry: CashierEntry(id: 'e', createdAt: start),
      ).isEmpty,
      isTrue,
    );
    final paid = CashierEntry(id: 'e', createdAt: start, paymentsByMethod: const {PaymentMethod.cash: 100});
    expect(CurrentRegister(start: start, entry: paid).isEmpty, isFalse);
  });
}

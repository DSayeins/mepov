import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/services/shop_service.dart';
import 'package:mepov/features/cashier/data/datasource/cashier_local_datasource.dart';
import 'package:mepov/features/cashier/data/datasource/closure_local_datasource.dart';
import 'package:mepov/features/cashier/data/repository/cashier_repository_impl.dart';
import 'package:mepov/features/cashier/data/service/cashier_export_service.dart';
import 'package:mepov/features/cashier/domain/models/cashier_history.dart';
import 'package:mocktail/mocktail.dart';

class _MockDatasource extends Mock implements CashierLocalDatasource {}

class _MockClosureDatasource extends Mock implements ClosureLocalDatasource {}

class _MockExport extends Mock implements CashierExportService {}

CashierClosure _closure(int number, DateTime start, DateTime end) => CashierClosure(
  id: 'z$number',
  number: number,
  shopId: 's1',
  shopName: 'Boutique',
  periodStart: start,
  periodEnd: end,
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
  userId: '1',
  userName: 'Awa',
  createdAt: end,
);

CashierEntry _entry(DateTime start) => CashierEntry(id: start.toIso8601String(), createdAt: start);

void main() {
  final now = DateTime(2026, 11, 2, 18);
  final serviceStart = DateTime(2026, 10, 20, 9);
  final z1 = _closure(1, serviceStart, DateTime(2026, 10, 31, 20));
  final z2 = _closure(2, DateTime(2026, 10, 31, 20), DateTime(2026, 11, 1, 20));
  final currentStart = z2.periodEnd;
  final oldDay = CashierEntry(id: '2026-10-15', createdAt: DateTime(2026, 10, 15));

  late _MockDatasource datasource;
  late _MockClosureDatasource closures;
  late _MockExport exportService;
  late CashierRepositoryImpl repository;

  setUp(() {
    datasource = _MockDatasource();
    closures = _MockClosureDatasource();
    exportService = _MockExport();
    repository = CashierRepositoryImpl(
      localDatasource: datasource,
      closureDatasource: closures,
      shopService: ShopService()..setShop('s1', 'Boutique'),
      exportService: exportService,
      clock: () => now,
    );
    when(() => closures.serviceStart()).thenAnswer((_) async => serviceStart);
    when(() => closures.currentStart('s1')).thenAnswer((_) async => currentStart);
    when(() => closures.summarize(any(), any())).thenAnswer((i) async => _entry(i.positionalArguments[0] as DateTime));
    when(
      () => closures.getClosures('s1', from: any(named: 'from'), to: any(named: 'to')),
    ).thenAnswer((_) async => [z2, z1]);
    when(() => datasource.getAll(from: any(named: 'from'), to: any(named: 'to'))).thenAnswer((_) async => [oldDay]);
  });

  test('répartit caisse en cours, caisses clôturées et jours d\'avant la mise en service', () async {
    final history = (await repository.getHistory()).fold((_) => null, (h) => h)!;

    expect(history.current, CashRegister(entry: _entry(currentStart)));
    expect(history.closed, [
      CashRegister(entry: _entry(z2.periodStart), closure: z2),
      CashRegister(entry: _entry(z1.periodStart), closure: z1),
    ]);
    expect(history.legacyDays, [oldDay]);
    expect(history.entries, [_entry(currentStart), _entry(z2.periodStart), _entry(z1.periodStart), oldDay]);
    verify(() => closures.summarize(currentStart, now)).called(1);
    verify(() => closures.summarize(z1.periodStart, z1.periodEnd)).called(1);
    // Jours anciens : jusqu'à la mise en service seulement.
    verify(() => datasource.getAll(from: null, to: serviceStart)).called(1);
  });

  test("une caisse clôturée affiche les montants figés de sa clôture, pas les opérations modifiées depuis", () async {
    // Après la clôture, une dépense a été supprimée : les opérations relues ne correspondent plus au Z.
    final sale = Sale(
      id: 'v1', type: SaleType.sale, status: SaleStatus.completed, total: 9000, createdAt: z1.periodStart,
    );
    when(() => closures.summarize(z1.periodStart, z1.periodEnd)).thenAnswer(
      (_) async => CashierEntry(
        id: z1.periodStart.toIso8601String(),
        createdAt: z1.periodStart,
        paymentsByMethod: const {PaymentMethod.cash: 9000},
        saleItems: [sale],
      ),
    );
    final frozen = CashierClosure(
      id: 'z1', number: 1, shopId: 's1', shopName: 'Boutique', periodStart: z1.periodStart, periodEnd: z1.periodEnd,
      paymentsByMethod: const {PaymentMethod.cash: 9000}, expense: 1500, refund: 0, cashExpense: 1500, cashRefund: 0,
      salesCount: 1, expensesCount: 1, expected: 7500, counted: 7500, gap: 0, userId: '1', userName: 'Awa',
      createdAt: z1.periodEnd,
    );
    when(() => closures.getClosures('s1', from: any(named: 'from'), to: any(named: 'to'))).thenAnswer((_) async => [frozen]);

    final entry = (await repository.getHistory()).fold((_) => null, (h) => h)!.closed.single.entry;

    expect((entry.expense, entry.cashExpense, entry.cashBalance, entry.net), (1500, 1500, 7500, 7500));
    // Les opérations du détail restent celles de la période.
    expect(entry.saleItems, [sale]);
  });

  test('caisses clôturées filtrées sur la fin de période, jours anciens bornés par la mise en service', () async {
    final from = DateTime(2026, 10);
    final to = DateTime(2026, 11);

    final history = (await repository.getHistory(from: from, to: to)).fold((_) => null, (h) => h)!;

    verify(() => closures.getClosures('s1', from: from, to: to)).called(1);
    verify(() => datasource.getAll(from: from, to: serviceStart)).called(1);
    // Maintenant est hors de la période : pas de caisse en cours.
    expect(history.current, isNull);
    verifyNever(() => closures.currentStart(any()));
  });

  test('période avant la mise en service : jours anciens jusqu\'à la fin de la période', () async {
    final from = DateTime(2026, 10);
    final to = DateTime(2026, 10, 16);

    await repository.getHistory(from: from, to: to);

    verify(() => datasource.getAll(from: from, to: to)).called(1);
  });

  test('période après la mise en service : aucun jour ancien', () async {
    final history = (await repository.getHistory(from: DateTime(2026, 11))).fold((_) => null, (h) => h)!;

    expect(history.legacyDays, isEmpty);
    expect(history.current, isNotNull);
    verifyNever(() => datasource.getAll(from: any(named: 'from'), to: any(named: 'to')));
  });

  test('erreur de lecture → DatabaseFailure', () async {
    when(() => closures.serviceStart()).thenThrow(StateError('disk'));
    expect((await repository.getHistory()).fold((f) => f, (_) => null), isA<DatabaseFailure>());
  });

  test('erreur d\'export → message d\'export dédié', () async {
    when(() => exportService.exportToExcel(any())).thenThrow(StateError('fichier verrouillé'));
    final failure = (await repository.export(const [])).fold((f) => f, (_) => null);
    expect(failure!.message, AppTexts.cashierExportError);
  });
}

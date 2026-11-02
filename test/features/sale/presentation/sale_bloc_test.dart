import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/payment_method.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/services/activity_log_service.dart';
import 'package:mepov/features/sale/domain/usecases/create_sale.dart';
import 'package:mepov/features/sale/domain/usecases/export_sale_product_summary.dart';
import 'package:mepov/features/sale/domain/usecases/export_sales.dart';
import 'package:mepov/features/sale/domain/usecases/get_sale_items.dart';
import 'package:mepov/features/sale/domain/usecases/get_sales_by_shop.dart';
import 'package:mepov/features/sale/domain/usecases/print_sale_ticket.dart';
import 'package:mepov/features/sale/presentation/bloc/sale_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetSales extends Mock implements GetSalesByShop {}

class _MockGetItems extends Mock implements GetSaleItems {}

class _MockCreate extends Mock implements CreateSale {}

class _MockExport extends Mock implements ExportSales {}

class _MockExportSummary extends Mock implements ExportSaleProductSummary {}

class _MockLog extends Mock implements ActivityLogService {}

class _MockPrint extends Mock implements PrintSaleTicket {}

void main() {
  late _MockGetSales getSales;
  late _MockCreate create;
  late _MockLog log;
  late _MockPrint print;

  final refund = Sale(
    id: 's1',
    type: SaleType.refund,
    status: SaleStatus.completed,
    total: 4500,
    createdAt: DateTime(2026, 11, 2),
    paymentMethod: PaymentMethod.cash,
  );

  setUpAll(() {
    registerFallbackValue(ActivityAction.login);
    registerFallbackValue(refund);
  });

  setUp(() {
    getSales = _MockGetSales();
    create = _MockCreate();
    log = _MockLog();
    print = _MockPrint();
    when(() => print(any())).thenAnswer((_) async => const Right(unit));
    when(() => getSales(from: any(named: 'from'), to: any(named: 'to'))).thenAnswer((_) async => const Right([]));
    when(() => log.log(any(), details: any(named: 'details'))).thenAnswer((_) async {});
  });

  SaleBloc buildBloc() => SaleBloc(
    getSalesByShop: getSales,
    getSaleItems: _MockGetItems(),
    createSale: create,
    exportSales: _MockExport(),
    exportSaleProductSummary: _MockExportSummary(),
    printSaleTicket: print,
    activityLogService: log,
  );

  blocTest<SaleBloc, SaleState>(
    'un remboursement enregistré émet SaleCreated avec son type',
    setUp: () => when(() => create(any())).thenAnswer((_) async => const Right(unit)),
    build: buildBloc,
    act: (bloc) => bloc.add(CreateSaleRequested(refund)),
    expect: () => [SaleProcessing(), const SaleCreated(SaleType.refund)],
  );

  blocTest<SaleBloc, SaleState>(
    'un remboursement en échec émet SaleFailure, sans SaleCreated',
    setUp: () => when(() => create(any())).thenAnswer((_) async => const Left(DatabaseFailure())),
    build: buildBloc,
    act: (bloc) => bloc.add(CreateSaleRequested(refund)),
    expect: () => [SaleProcessing(), isA<SaleFailure>()],
  );

  blocTest<SaleBloc, SaleState>(
    'le chargement transmet la période au use case',
    build: buildBloc,
    act: (bloc) => bloc.add(LoadSalesRequested(from: DateTime(2026, 11), to: DateTime(2026, 12))),
    expect: () => [SaleLoading(), const SaleLoaded([])],
    verify: (_) => verify(() => getSales(from: DateTime(2026, 11), to: DateTime(2026, 12))).called(1),
  );

  blocTest<SaleBloc, SaleState>(
    'ticket demandé : imprimé une fois la vente enregistrée',
    setUp: () => when(() => create(any())).thenAnswer((_) async => const Right(unit)),
    build: buildBloc,
    act: (bloc) => bloc.add(CreateSaleRequested(refund, printTicket: true)),
    expect: () => [SaleProcessing(), const SaleCreated(SaleType.refund)],
    verify: (_) => verify(() => print(refund)).called(1),
  );

  blocTest<SaleBloc, SaleState>(
    'ticket non demandé : rien n\'est imprimé',
    setUp: () => when(() => create(any())).thenAnswer((_) async => const Right(unit)),
    build: buildBloc,
    act: (bloc) => bloc.add(CreateSaleRequested(refund)),
    verify: (_) => verifyNever(() => print(any())),
  );

  blocTest<SaleBloc, SaleState>(
    'vente en échec : pas de ticket',
    setUp: () => when(() => create(any())).thenAnswer((_) async => const Left(DatabaseFailure())),
    build: buildBloc,
    act: (bloc) => bloc.add(CreateSaleRequested(refund, printTicket: true)),
    verify: (_) => verifyNever(() => print(any())),
  );

  blocTest<SaleBloc, SaleState>(
    'impression impossible : SaleFailure avec le message',
    setUp: () => when(() => print(any()))
        .thenAnswer((_) async => const Left(UnknownFailure(message: AppTexts.saleTicketError))),
    build: buildBloc,
    act: (bloc) => bloc.add(PrintSaleTicketRequested(refund)),
    expect: () => [const SaleFailure(AppTexts.saleTicketError)],
  );
}

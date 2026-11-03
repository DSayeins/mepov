import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/cashier_closure.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/cores/services/shop_service.dart';
import 'package:mepov/features/cashier/data/datasource/cashier_local_datasource.dart';
import 'package:mepov/features/cashier/data/datasource/closure_local_datasource.dart';
import 'package:mepov/features/cashier/data/service/cashier_export_service.dart';
import 'package:mepov/features/cashier/domain/models/cashier_history.dart';
import 'package:mepov/features/cashier/domain/repository/cashier_repository.dart';

class CashierRepositoryImpl implements CashierRepository {
  CashierRepositoryImpl({
    required CashierLocalDatasource localDatasource,
    required ClosureLocalDatasource closureDatasource,
    required ShopService shopService,
    required CashierExportService exportService,
    DateTime Function() clock = DateTime.now,
  })  : _local = localDatasource,
        _closures = closureDatasource,
        _shop = shopService,
        _export = exportService,
        _clock = clock;

  final CashierLocalDatasource _local;
  final ClosureLocalDatasource _closures;
  final ShopService _shop;
  final CashierExportService _export;
  final DateTime Function() _clock;

  String get _shopId => _shop.shopId ?? '';

  @override
  Future<Either<Failure, CashierHistory>> getHistory({DateTime? from, DateTime? to}) async {
    try {
      final now = _clock();
      final serviceStart = await _closures.serviceStart();

      // Caisse en cours : retenue si maintenant tombe dans la période.
      CashRegister? current;
      if ((from == null || !now.isBefore(from)) && (to == null || now.isBefore(to))) {
        final start = await _closures.currentStart(_shopId);
        current = CashRegister(entry: await _closures.summarize(start, now));
      }

      // Caisses clôturées : retenues sur leur fin de période. Montants figés de la clôture (une opération
      // saisie ou supprimée ensuite ne les change pas) ; opérations de la période pour le détail.
      final closed = <CashRegister>[
        for (final closure in await _closures.getClosures(_shopId, from: from, to: to))
          CashRegister(
            entry: _frozen(closure, await _closures.summarize(closure.periodStart, closure.periodEnd)),
            closure: closure,
          ),
      ];

      // Jours d'avant la mise en service : la période, bornée par la mise en service.
      final legacyTo = to != null && to.isBefore(serviceStart) ? to : serviceStart;
      final legacyDays = from != null && !from.isBefore(legacyTo)
          ? const <CashierEntry>[]
          : await _local.getAll(from: from, to: legacyTo);

      return Right(CashierHistory(current: current, closed: closed, legacyDays: legacyDays));
    } catch (_) {
      return const Left(DatabaseFailure());
    }
  }

  /// Totaux de l'instantané de [closure], avec les opérations de [operations] pour le détail.
  static CashierEntry _frozen(CashierClosure closure, CashierEntry operations) => CashierEntry(
    id: operations.id,
    createdAt: operations.createdAt,
    paymentsByMethod: closure.paymentsByMethod,
    expense: closure.expense,
    refund: closure.refund,
    cashExpense: closure.cashExpense,
    cashRefund: closure.cashRefund,
    saleItems: operations.saleItems,
    expenseItems: operations.expenseItems,
    refundItems: operations.refundItems,
  );

  @override
  Future<Either<Failure, String>> export(List<CashierEntry> entries) async {
    try {
      return Right(await _export.exportToExcel(entries));
    } catch (_) {
      return const Left(UnknownFailure(message: AppTexts.cashierExportError));
    }
  }
}

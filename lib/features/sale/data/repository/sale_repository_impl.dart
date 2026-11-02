import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/sale.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/cores/services/user_service.dart';
import 'package:mepov/features/sale/data/datasource/sale_local_datasource.dart';
import 'package:mepov/features/sale/data/service/sale_export_service.dart';
import 'package:mepov/features/sale/data/service/sale_ticket_service.dart';
import 'package:mepov/features/sale/domain/repository/sale_repository.dart';

class SaleRepositoryImpl implements SaleRepository {
  SaleRepositoryImpl({
    required SaleLocalDatasource localDatasource,
    required SaleExportService exportService,
    required SaleTicketService ticketService,
    required UserService userService,
  }) : _local = localDatasource,
       _export = exportService,
       _ticket = ticketService,
       _user = userService;

  final SaleLocalDatasource _local;
  final SaleExportService _export;
  final SaleTicketService _ticket;
  final UserService _user;

  @override
  Future<Either<Failure, Unit>> printTicket(Sale sale) async {
    try {
      await _ticket.print(sale);
      return const Right(unit);
    } catch (_) {
      return const Left(UnknownFailure(message: AppTexts.saleTicketError));
    }
  }

  @override
  Future<Either<Failure, List<Sale>>> getSales({DateTime? from, DateTime? to}) async {
    try {
      return Right(await _local.getAll(from: from, to: to));
    } catch (_) {
      return Left(DatabaseFailure());
    }
  }

  @override
  Future<Either<Failure, List<SaleItem>>> getItems(String saleId) async {
    final items = await _local.getItems(saleId);
    return Right(items);
  }

  @override
  Future<Either<Failure, Unit>> create(Sale sale) async {
    try {
      await _local.create(sale.copyWith(userId: _user.id?.toString(), userName: _user.name));
    } catch (_) {
      return Left(DatabaseFailure());
    }

    return const Right(unit);
  }

  @override
  Future<Either<Failure, String>> export(List<Sale> sales) async {
    try {
      return Right(await _export.exportToExcel(sales));
    } catch (_) {
      return Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, String>> exportProductSummary(List<Sale> sales) async {
    try {
      return Right(await _export.exportProductSummary(sales));
    } catch (_) {
      return Left(UnknownFailure());
    }
  }
}

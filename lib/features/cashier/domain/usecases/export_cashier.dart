import 'package:dartz/dartz.dart';
import 'package:mepov/cores/error/failure.dart';
import 'package:mepov/cores/models/cashier_entry.dart';
import 'package:mepov/features/cashier/domain/repository/cashier_repository.dart';

class ExportCashier {
  const ExportCashier(this._repository);

  final CashierRepository _repository;

  Future<Either<Failure, String>> call(List<CashierEntry> entries) =>
      _repository.export(entries);
}

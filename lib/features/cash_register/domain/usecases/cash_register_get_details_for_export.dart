import 'package:mepov/cores/models/detail_data_to_export.dart';
import 'package:mepov/features/cash_register/domain/repository/cash_register_repo.dart';

class CashRegisterGetDetailsForExport {
  final CashRegisterRepo _repo;

  const CashRegisterGetDetailsForExport(this._repo);

  Future<List<DetailDataToExport>> call(DateTime? start, DateTime? end) async {
    return _repo.getAllData(start, end);
  }
}

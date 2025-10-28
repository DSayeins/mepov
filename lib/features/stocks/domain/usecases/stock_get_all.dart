import 'package:mepov/cores/models/stock.dart';
import 'package:mepov/features/stocks/domain/repository/stock_repo.dart';

class StockGetAll {
  final StockRepo _repo;

  StockGetAll(this._repo);

  Future<List<Stock>> call() async {
    return await _repo.getAll();
  }
}

import 'package:mepov/cores/models/stock.dart';
import 'package:mepov/features/stocks/domain/repository/stock_repo.dart';

class GetProductOutOfStock {
  final StockRepo _repo;

  GetProductOutOfStock(repo) : _repo = repo;

  Future<List<Stock>> call(int limit) async {
    return _repo.getProductOutOfStock(limit);
  }
}

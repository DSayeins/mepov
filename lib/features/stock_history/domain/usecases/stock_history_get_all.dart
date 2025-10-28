import 'package:mepov/cores/models/stock_history.dart';
import 'package:mepov/features/stock_history/domain/repository/stock_history_repo.dart';

class StockHistoryGetAll {
  final StockHistoryRepo _repo;

  const StockHistoryGetAll(repo) : _repo = repo;

  Future<List<StockHistory>> call(int stockId) async {
    return _repo.getAllByStock(stockId);
  }
}

import 'package:mepov/cores/models/stock_history.dart';
import 'package:mepov/cores/request/stock_history_request.dart';
import 'package:mepov/features/stock_history/domain/repository/stock_history_repo.dart';

class StockHistoryRepoImpl extends StockHistoryRepo {
  final stockHitoryRequest = StockHistoryRequest();

  @override
  Future<List<StockHistory>> getAllByStock(int stockId) async {
    return await stockHitoryRequest.fetchAll(stockId);
  }
}

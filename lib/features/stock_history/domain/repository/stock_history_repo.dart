import 'package:mepov/cores/models/stock_history.dart';

abstract class StockHistoryRepo {
  Future<List<StockHistory>> getAllByStock(int stockId);
}

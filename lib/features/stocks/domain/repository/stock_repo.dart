import 'package:mepov/cores/models/stock.dart';

abstract class StockRepo {
  Future<List<Stock>> getAll();

  Future<void> add(Map<String, dynamic> map);

  Future<void> retrieve(Map<String, dynamic> map);

  Future<List<Stock>> getProductOutOfStock(int limit);
}

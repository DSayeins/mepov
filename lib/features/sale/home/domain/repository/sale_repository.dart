import 'package:mepov/cores/models/stock.dart';

abstract class SaleRepository {
  Future<List<Stock>> getAll();

  Future<void> store(List<Stock> stock);

  Future<int> getCount();
}

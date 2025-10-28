import 'package:mepov/cores/models/stock.dart';
import 'package:mepov/cores/config/request/request.dart';

class StockRequest {
  final _request = Request('stocks');

  Future<void> store(Stock stock) async {
    await _request.store(
      columns: [
        'product_id=:product_id',
        'quantity=:quantity',
      ],
      params: stock.toMap(),
    );
  }

  Future<List<Stock>> getAll() async {
    final list = await _request.getAll(
      columns: [
        'stocks.*',
        'name',
        'description',
        'price',
        'barcode as code',
      ],
      innerJoins: [
        'inner join products on stocks.product_id=products.id',
      ],
    );

    return list.map((map) => Stock.fromMap(map)).toList();
  }

  Future<Stock> getByProduct(int id) async {
    final map = await _request.getOne(
      conditions: 'product_id=:id',
      params: {'id': id},
    );

    return Stock.fromMap(map!);
  }

  Future<Stock?> getById(int id) async {
    final map = await _request.getOne(
      conditions: 'id=:id',
      params: {'id': id},
    );

    if (map == null) return null;

    return Stock.fromMap(map);
  }

  Future<void> update(Stock stock) async {
    await _request.update(
      columns: [
        'product_id=:product_id',
        'quantity=:quantity',
      ],
      condition: 'id=:id',
      params: stock.toMap(),
    );
  }

  Future<void> delete(int id) async {
    await _request.delete(
      condition: 'id=:id',
      params: {'id': id},
    );
  }

  Future<List<Stock>> outOfStock(int limit) async {
    final list = await _request.getAll(
      columns: [
        'stocks.*',
        'name',
        'description',
      ],
      conditions: 'quantity<=:limit',
      innerJoins: [
        'inner join products on stocks.product_id=products.id',
      ],
      params: {'limit': limit},
    );

    return list.map((map) => Stock.fromMap(map)).toList();
  }
}

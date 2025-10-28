import 'package:mepov/cores/models/stock_history.dart';
import 'package:mepov/cores/config/request/request.dart';

class StockHistoryRequest {
  final _request = Request('stock_histories');

  Future<void> store(StockHistory action) async {
    await _request.store(
      columns: [
        'stock_id=:stock_id',
        'quantity=:quantity',
        'title=:title',
        'date=:date',
        'destination=:destination',
        'origin=:origin'
      ],
      params: action.toMap(),
    );
  }

  Future<List<StockHistory>> fetchAll(int stockId) async {
    final list = await _request.getAll(
      conditions: 'stock_id=:id',
      params: {'id': stockId},
    );

    return list.map((map) => StockHistory.fromMap(map)).toList();
  }

  Future<void> deleteByStock(int id) async {
    await _request.delete(
      condition: 'stock_id=:id',
      params: {'id': id},
    );
  }
}

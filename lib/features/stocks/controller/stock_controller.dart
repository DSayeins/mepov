import 'package:mepov/cores/models/entry.dart';
import 'package:mepov/cores/models/exit.dart';
import 'package:mepov/cores/models/stock.dart';
import 'package:mepov/cores/models/stock_data.dart';
import 'package:mepov/cores/request/entry_request.dart';
import 'package:mepov/cores/request/exist_request.dart';
import 'package:mepov/cores/request/stock_request.dart';

class StockController {
  Future<List<StockData>> getAll() async {
    return await StockRequest.getAll();
  }

  Future<void> store(Map<String, dynamic> map) async {
    final Stock stock = map['stock'];
    final int quantity = map['quantity'];
    final String origin = map['origin'];

    await StockRequest.update(stock);

    EntryRequest.store(
      Entry(
        id: 0,
        stockId: stock.id,
        quantity: quantity,
        date: DateTime.now(),
        origin: origin,
        type: 'entrée',
        unit: 0,
      ),
    );
  }

  Future<List<Stock>> getProductOutOfStock(int limit) {
    return StockRequest.outOfStock(limit);
  }

  Future<void> retrieve(Map<String, dynamic> map) async {
    final Stock stock = map['stock'];
    final int quantity = map['quantity'];
    final String destination = map['destination'];

    final newQuantity = stock.quantity - quantity;

    await StockRequest.update(stock.copyWith(quantity: newQuantity));

    await ExitRequest.store(
      Exit(
        id: 0,
        stockId: stock.id,
        quantity: quantity,
        date: DateTime.now(),
        destination: destination,
        type: 'sortie',
      ),
    );
  }
}

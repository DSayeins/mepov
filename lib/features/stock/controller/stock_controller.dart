import 'package:mepov/cores/models/entry.dart';
import 'package:mepov/cores/models/exit.dart';
import 'package:mepov/cores/models/stock.dart';
import 'package:mepov/cores/models/stock_data.dart';
import 'package:mepov/cores/request/stock_request.dart';

class StockController {
  Future<List<StockData>> getAll() async {
    return await StockRequest.getAll();
  }

  Future<void> update(Stock stock) async {
    await StockRequest.update(stock);
  }

  Future<void> addQuantity(
      StockData stockData, Map<String, dynamic> data) async {
    final stock = stockData.toStock();
    final quantity = data['quantity'] as int;
    final origin = data['origin'] as String;
    final entry = Entry(
      id: 0,
      stockId: stock.id,
      quantity: quantity,
      type: "stockage",
      origin: origin,
      date: DateTime.now(),
    );

    await StockRequest.add(
      stock.copyWith(quantity: quantity + stock.quantity),
      entry,
    );
  }

  Future<void> retrieveQuantity(
      StockData stockData, Map<String, dynamic> data) async {
    final stock = stockData.toStock();
    final quantity = data['quantity'] as int;
    final destination = data['destination'] as String;

    final exit = Exit(
      id: 0,
      stockId: stock.id,
      quantity: quantity,
      type: "destockage",
      destination: destination,
      date: DateTime.now(),
    );

    await StockRequest.retrieve(
      stock.copyWith(quantity: stock.quantity - quantity),
      exit,
    );
  }

  Future<List<Stock>> getProductOutOfStock(int limit) {
    return StockRequest.outOfStock(limit);
  }
}

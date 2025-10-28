import 'package:mepov/cores/models/stock.dart';
import 'package:mepov/cores/models/stock_history.dart';
import 'package:mepov/cores/request/stock_history_request.dart';
import 'package:mepov/cores/request/stock_request.dart';
import 'package:mepov/features/stocks/domain/repository/stock_repo.dart';

class StockRepoImpl extends StockRepo {
  final sRequest = StockRequest();

  @override
  Future<List<Stock>> getAll() async {
    return await sRequest.getAll();
  }

  @override
  Future<void> add(Map<String, dynamic> map) async {
    final historyRequest = StockHistoryRequest();

    final Stock stock = map['stock'];
    final int quantity = map['quantity'];
    final String origin = map['origin'];

    await sRequest.update(stock);

    await historyRequest.store(
      StockHistory(
        id: 0,
        stockId: stock.id,
        quantity: quantity,
        title: "Entrée",
        date: DateTime.now(),
        origin: origin,
        destination: 'boutique',
      ),
    );
  }

  @override
  Future<List<Stock>> getProductOutOfStock(int limit) {
    return sRequest.outOfStock(limit);
  }

  @override
  Future<void> retrieve(Map<String, dynamic> map) async {
    final hRequest = StockHistoryRequest();

    final Stock stock = map['stock'];
    final int quantity = map['quantity'];
    final String destination = map['destination'];

    final newQuantity = stock.quantity - quantity;

    await sRequest.update(stock.copyWith(quantity: newQuantity));

    await hRequest.store(
      StockHistory(
        stockId: stock.id,
        quantity: quantity,
        title: "Sortie",
        date: DateTime.now(),
        destination: destination,
        origin: 'boutique',
      ),
    );
  }
}

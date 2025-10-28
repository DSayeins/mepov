import 'package:mepov/features/stocks/domain/repository/stock_repo.dart';

class StockAdd {
  final StockRepo _repo;

  StockAdd(this._repo);

  Future<void> call(Map<String, dynamic> map) async {
    await _repo.add(map);
  }
}

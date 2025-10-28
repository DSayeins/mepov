import 'package:mepov/features/stocks/domain/repository/stock_repo.dart';

class StockRetrieve {
  final StockRepo _repo;

  StockRetrieve(this._repo);

  Future<void> call(Map<String, dynamic> map) async {
    return _repo.retrieve(map);
  }
}

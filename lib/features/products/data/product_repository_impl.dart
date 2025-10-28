import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/models/stock.dart';
import 'package:mepov/cores/request/product_request.dart';
import 'package:mepov/cores/request/stock_history_request.dart';
import 'package:mepov/cores/request/stock_request.dart';
import 'package:mepov/features/products/domain/repository/product_repository.dart';

class ProductRepositoryImpl extends ProductRepository {
  final pRequest = ProductRequest();
  final sRequest = StockRequest();

  @override
  Future<List<Product>> getAll() async {
    return await pRequest.getAll();
  }

  @override
  Future<void> update(Product product) async {
    var product_ = await pRequest.getSame(product);
    if (product_ != null && product_.id != product.id) {
      throw CustomException(message: AppText.issetData);
    }
    await pRequest.update(product);
  }

  @override
  Future<void> store(Product product) async {
    var product_ = await pRequest.getSame(product);

    if (product_ != null) throw CustomException(message: AppText.issetData);

    await pRequest.store(product);

    final last = await pRequest.getLast();

    await sRequest.store(Stock(id: 0, productId: last.id, quantity: 0, name: ''));
  }

  @override
  Future<void> delete(int id) async {
    final historyRequest = StockHistoryRequest();

    final product = await pRequest.getById(id);

    final stock = await sRequest.getByProduct(product.id);

    await historyRequest.deleteByStock(stock.id);

    await sRequest.delete(stock.id);
    await pRequest.delete(id);
  }
}

import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/models/stock.dart';
import 'package:mepov/cores/request/product_request.dart';
import 'package:mepov/cores/request/stock_history_request.dart';
import 'package:mepov/cores/request/stock_request.dart';

class ProductController {
  Future<List<Product>> getAll() async {
    return await ProductRequest.getAll();
  }

  Future<void> update(Product product) async {
    var product_ = await ProductRequest.getSame(product);

    if (product_ != null && product_.id != product.id) {
      throw CustomException(message: AppText.issetData);
    }

    await ProductRequest.update(product);
  }

  Future<void> store(Product product) async {
    var product_ = await ProductRequest.getSame(product);

    if (product_ != null) throw CustomException(message: AppText.issetData);

    await ProductRequest.store(product);

    final last = await ProductRequest.getLast();

    if (last == null) {
      throw CustomException(message: AppText.noDataFound);
    }

    await StockRequest.store(Stock(
      id: 0,
      productId: last.id,
      quantity: 0,
    ));
  }

  Future<void> delete(int id) async {
    final historyRequest = StockHistoryRequest();

    final product = await ProductRequest.getById(id);

    if (product == null) {
      throw CustomException(message: AppText.noDataFound);
    }

    final stock = await StockRequest.getByProduct(product.id);

    if (stock == null) {
      throw CustomException(message: AppText.noDataFound);
    }

    await historyRequest.deleteByStock(stock.id);

    await StockRequest.delete(stock.id);
    await ProductRequest.delete(id);
  }
}

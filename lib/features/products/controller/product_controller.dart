import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/request/product_request.dart';

class ProductController {
  Future<List<Product>> getAll() async {
    return await ProductRequest.getAll();
  }

  Future<void> update(Product product) async {
    var product_ = await ProductRequest.getSame(product);

    if (product_ != null && product_.id != product.id) {
      throw CustomException(message: AppText.productExist);
    }

    await ProductRequest.update(product);
  }

  Future<void> store(Product product) async {
    var product_ = await ProductRequest.getSame(product);

    if (product_ != null) throw CustomException(message: AppText.productExist);

    final date = Convert.dateTimeToDate(DateTime.now());

    await ProductRequest.store(product.copyWith(date: date));
  }

  Future<void> delete(int id) async {
    await ProductRequest.delete(id);
  }
}

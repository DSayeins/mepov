import 'dart:io';

import 'package:excel/excel.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/helpers/app_text.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/request/product_request.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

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

  Future<void> exportExcel(List<Product> products) async {
    final documentDirectory = await getApplicationDocumentsDirectory();
    final date = Convert.dateToStringForDocument(DateTime.now());
    final filename = "$date liste des produits.xlsx";
    final directory = documentDirectory.path;

    final filePath = path.join(directory, filename);

    var excel = Excel.createExcel();

    var sheet = excel['Mouvement de stock'];

    excel.delete("Sheet1");

    sheet.appendRow([
      TextCellValue(''),
      TextCellValue('Nom'),
      TextCellValue('Description'),
      TextCellValue('Code barre'),
      TextCellValue('Quantité'),
      TextCellValue('Prix de vente'),
      TextCellValue('Date'),
    ]);

    int cpt = 1;

    for (var product in products) {
      sheet.appendRow([
        IntCellValue(cpt),
        TextCellValue(product.name),
        TextCellValue(product.description),
        TextCellValue(product.barcode),
        IntCellValue(product.quantity),
        IntCellValue(product.price),
        DateTimeCellValue.fromDateTime(product.date),
      ]);

      cpt++;
    }

    var bytes = excel.save(fileName: filePath);

    var file = File(filePath);

    file.createSync(recursive: true);
    file.writeAsBytesSync(bytes!);
  }
}

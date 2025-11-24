import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:excel/excel.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/request/movement_request.dart';
import 'package:mepov/cores/request/product_request.dart';
import 'package:path_provider/path_provider.dart';

class MovementController {
  Future<List<Movement>> getAllByProduct(int productId) async {
    return await MovementRequest.getAllByProduct(productId);
  }

  Future<Product> getProduct(int productId) async {
    return ProductRequest.getById(productId);
  }

  Future<void> add(Movement movement) async {
    final product = await ProductRequest.getById(movement.productId);
    await ProductRequest.update(product.copyWith(quantity: product.quantity + movement.quantity));

    final date = DateTime.now();
    await MovementRequest.store(movement.copyWith(date: date));
  }

  Future<void> remove(Movement movement) async {
    final product = await ProductRequest.getById(movement.productId);
    await ProductRequest.update(product.copyWith(quantity: product.quantity - movement.quantity));

    final date = DateTime.now();
    await MovementRequest.store(movement.copyWith(date: date, quantity: -movement.quantity));
  }

  Future<void> delete(int id) async {
    await MovementRequest.delete(id);
  }

  Future<void> exportExcel({required Product product, required List<Movement> movements}) async {
    final documentDirectory = await getApplicationDocumentsDirectory();
    final date = Convert.dateToStringForDocument(DateTime.now());
    final filename = "$date movement-de-stock-${product.name}.xlsx";
    final directory = documentDirectory.path.replaceAll('/', ' ');

    final filePath = path.join(directory, filename);

    var excel = Excel.createExcel();

    var sheet = excel['Mouvement de stock'];

    excel.delete("Sheet1");

    sheet.appendRow([TextCellValue('Produit')]);
    sheet.appendRow([TextCellValue('Nom: '), TextCellValue(product.name)]);
    sheet.appendRow([TextCellValue('Description: '), TextCellValue(product.description)]);
    sheet.appendRow([TextCellValue('Code barre: '), TextCellValue(product.barcode)]);
    sheet.appendRow([TextCellValue('Quantité: '), IntCellValue(product.quantity)]);
    sheet.appendRow([TextCellValue('Prix de vente: '), IntCellValue(product.price)]);
    sheet.appendRow([]);
    sheet.appendRow([]);
    sheet.appendRow([
      TextCellValue(''),
      TextCellValue('Type'),
      TextCellValue('Quantité'),
      TextCellValue('Origine'),
      TextCellValue('Destination'),
      TextCellValue('Description'),
      TextCellValue('Date'),
    ]);

    int cpt = 1;

    for (var movement in movements) {
      sheet.appendRow([
        IntCellValue(cpt),
        TextCellValue(movement.type),
        IntCellValue(movement.quantity),
        TextCellValue(movement.origin),
        TextCellValue(movement.destination),
        TextCellValue(movement.description),
        DateTimeCellValue.fromDateTime(movement.date),
      ]);

      cpt++;
    }

    var bytes = excel.save(fileName: filePath);

    var file = File(filePath);

    file.createSync(recursive: true);
    file.writeAsBytesSync(bytes!);
  }
}

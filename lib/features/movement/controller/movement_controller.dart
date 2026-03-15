import 'dart:io';

import 'package:excel/excel.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/constantes/convert.dart';
import 'package:mepov/cores/helpers/app_texts.dart';
import 'package:mepov/cores/models/movement.dart';
import 'package:mepov/cores/models/product.dart';
import 'package:mepov/cores/request/movement_request.dart';
import 'package:mepov/cores/request/product_request.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

// ─────────────────────────────────────────────
//  MOVEMENT CONTROLLER
//  Gestion des mouvements de stock
// ─────────────────────────────────────────────

class MovementController {
  final _movementRequest = MovementRequest();
  final _productRequest = ProductRequest();

  // ───────────────────────────────────────────
  //  CRUD OPÉRATIONS
  // ───────────────────────────────────────────

  /// Retourne tous les mouvements d'un produit
  Future<List<Movement>> getByProduct(int productId) async {
    return await _movementRequest.getByProduct(productId);
  }

  /// Retourne un mouvement par son ID
  Future<Movement?> getById(int id) async {
    try {
      return await _movementRequest.getOne(id);
    } catch (_) {
      return null;
    }
  }

  /// Retourne un produit par son ID
  Future<Product?> getProduct(int productId) async {
    try {
      return await _productRequest.getOne(productId);
    } catch (_) {
      return null;
    }
  }

  /// Ajoute un mouvement de stock (entrée ou sortie)
  Future<void> add(Movement movement) async {
    // Récupérer le produit
    final product = await _productRequest.getOne(movement.productId);

    // Vérifier la quantité pour les sorties
    if (movement.type == 'sortie' && movement.quantity > product.quantity) {
      throw CustomException(message: 'Quantité insuffisante en stock');
    }

    // Mettre à jour le stock
    final newQuantity = movement.type == 'entrée'
        ? product.quantity + movement.quantity
        : product.quantity - movement.quantity;

    await _productRequest.update(product.id, product.copyWith(quantity: newQuantity).toMap());

    // Enregistrer le mouvement
    final newMovement = movement.copyWith(
      date: DateTime.now(),
      quantity: movement.type == 'sortie' ? movement.quantity : movement.quantity,
    );
    await _movementRequest.store(newMovement.toMap());
  }

  /// Supprime un mouvement et ajuste le stock
  Future<void> remove(Movement movement) async {
    // Récupérer le produit
    final product = await _productRequest.getOne(movement.productId);

    // Ajuster le stock (inverse du mouvement)
    final newQuantity = movement.type == 'entrée'
        ? product.quantity - movement.quantity.abs()
        : product.quantity + movement.quantity.abs();

    if (newQuantity < 0) {
      throw CustomException(message: 'Operation impossible sur le stock');
    }

    await _productRequest.update(product.id, product.copyWith(quantity: newQuantity).toMap());

    // Enregistrer le mouvement opposé pour trace
    final reverseMovement = movement.copyWith(
      date: DateTime.now(),
      quantity: -movement.quantity,
      description: 'Annulation: ${movement.description}',
    );
    await _movementRequest.store(reverseMovement.toMap());
  }

  /// Supprime un mouvement par son ID
  Future<void> delete(int id) async {
    final movement = await getById(id);
    if (movement == null) {
      throw CustomException(message: AppTexts.errorNotFound);
    }

    // Ajuster le stock avant suppression
    await remove(movement);

    // Supprimer le mouvement
    await _movementRequest.delete(id);
  }

  // ───────────────────────────────────────────
  //  STATISTIQUES
  // ───────────────────────────────────────────

  /// Retourne le total des entrées pour un produit
  Future<int> getTotalEntries(int productId) async {
    final movements = await getByProduct(productId);
    return movements.where((m) => m.type == 'entrée').fold<int>(0, (sum, m) => sum + m.quantity);
  }

  /// Retourne le total des sorties pour un produit
  Future<int> getTotalExits(int productId) async {
    final movements = await getByProduct(productId);
    return movements.where((m) => m.type == 'sortie').fold<int>(0, (sum, m) => sum + m.quantity.abs());
  }

  /// Retourne les mouvements par type
  Future<Map<String, List<Movement>>> getMovementsByType(int productId) async {
    final movements = await getByProduct(productId);
    final entries = <Movement>[];
    final exits = <Movement>[];

    for (final movement in movements) {
      if (movement.type == 'entrée') {
        entries.add(movement);
      } else {
        exits.add(movement);
      }
    }

    return {'entries': entries, 'exits': exits};
  }

  // ───────────────────────────────────────────
  //  EXPORT EXCEL
  // ───────────────────────────────────────────

  /// Exporte les mouvements d'un produit vers Excel
  Future<String> exportExcel({required Product product, required List<Movement> movements}) async {
    final filePath = await _makePath('Mouvements de stock - ${product.name}.xlsx');
    final excel = Excel.createExcel();
    final sheet = excel['Mouvements'];
    excel.delete('Sheet1');

    // En-têtes du produit
    _appendRow(sheet, ['Produit', product.name]);
    _appendRow(sheet, ['Description', product.description]);
    _appendRow(sheet, ['Code-barres', product.barcode]);
    _appendRow(sheet, ['Quantité actuelle', product.quantity]);
    _appendRow(sheet, ['Prix de vente', Convert.intToCurrency(product.price)]);
    _appendRow(sheet, []);
    _appendRow(sheet, []);

    // En-têtes du tableau
    _appendRow(sheet, ['', 'Type', 'Quantité', 'Origine', 'Destination', 'Description', 'Date']);

    // Mouvements
    for (var i = 0; i < movements.length; i++) {
      final m = movements[i];
      _appendRow(sheet, [i + 1, m.type, m.quantity, m.origin, m.destination, m.description, m.date]);
    }

    return _saveExcel(excel, filePath);
  }

  // ───────────────────────────────────────────
  //  HELPERS PRIVÉS
  // ───────────────────────────────────────────

  /// Génère le chemin du fichier
  Future<String> _makePath(String name) async {
    final directory = await getApplicationDocumentsDirectory();
    final date = Convert.dateToStringForDocument(DateTime.now());
    final filename = '$date $name';
    return path.join(directory.path, filename);
  }

  /// Ajoute une ligne dans une sheet Excel
  void _appendRow(Sheet sheet, List<dynamic> data) {
    sheet.appendRow(data.map(_toCellValue).toList() as List<CellValue?>);
  }

  /// Convertit une valeur en CellValue
  dynamic _toCellValue(dynamic value) {
    if (value is int) return IntCellValue(value);
    if (value is String) return TextCellValue(value);
    if (value is DateTime) return DateCellValue.fromDateTime(value);
    if (value is TextCellValue || value is IntCellValue || value is DateCellValue) return value;
    return TextCellValue(value?.toString() ?? '');
  }

  /// Sauvegarde le fichier Excel
  String _saveExcel(Excel excel, String filePath) {
    final bytes = excel.save(fileName: filePath);
    final file = File(filePath);
    file.createSync(recursive: true);
    file.writeAsBytesSync(bytes!);
    return filePath;
  }
}

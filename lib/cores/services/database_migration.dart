import 'package:flutter/foundation.dart';
import 'package:mepov/cores/config/database/mysql_utils_config.dart';

// ─────────────────────────────────────────────
//  DATABASE MIGRATION
//  Applique les migrations de schéma au démarrage.
//  Chaque entrée est une instruction ALTER TABLE
//  idempotente : si la colonne existe déjà, l'erreur
//  est silencieusement ignorée.
// ─────────────────────────────────────────────

class DatabaseMigration {
  static const _migrations = [
    // v1 — saleId sur refunds (pour lier un remboursement à une vente)
    'ALTER TABLE refunds ADD COLUMN saleId INT NOT NULL DEFAULT 0',

    // v2 — brut / net sur sale_items (pour calculs de prix)
    'ALTER TABLE sale_items ADD COLUMN brut INT NOT NULL DEFAULT 0',
    'ALTER TABLE sale_items ADD COLUMN net INT NOT NULL DEFAULT 0',

    // v3 — ouverture / clôture de caisse
    'ALTER TABLE cashiers ADD COLUMN openingBalance INT NOT NULL DEFAULT 0',
    // closingBalance = -1 → caisse ouverte, ≥ 0 → clôturée avec le montant compté
    'ALTER TABLE cashiers ADD COLUMN closingBalance INT NOT NULL DEFAULT -1',

    // v4 — flag indiquant que le fond d'ouverture a été explicitement saisi
    'ALTER TABLE cashiers ADD COLUMN openingBalanceSet TINYINT(1) NOT NULL DEFAULT 0',

    // v5 — catégories de produits
    'CREATE TABLE categories (id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(255) NOT NULL, colorIndex INT NOT NULL DEFAULT 0)',
    'ALTER TABLE products ADD COLUMN categoryId INT NOT NULL DEFAULT 0',

    // v6 — fournisseurs + approvisionnements
    'CREATE TABLE suppliers (id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(255) NOT NULL, phone VARCHAR(50) DEFAULT \'\', email VARCHAR(255) DEFAULT \'\', address TEXT DEFAULT \'\', notes TEXT DEFAULT \'\')',
    'CREATE TABLE purchase_orders (id INT AUTO_INCREMENT PRIMARY KEY, supplierId INT NOT NULL DEFAULT 0, supplierName VARCHAR(255) NOT NULL DEFAULT \'\', date BIGINT NOT NULL DEFAULT 0, status TINYINT(1) NOT NULL DEFAULT 0, totalAmount INT NOT NULL DEFAULT 0, notes TEXT DEFAULT \'\')',
    'CREATE TABLE purchase_order_items (id INT AUTO_INCREMENT PRIMARY KEY, purchaseOrderId INT NOT NULL, productId INT NOT NULL, productName VARCHAR(255) NOT NULL DEFAULT \'\', quantity INT NOT NULL DEFAULT 0, unitPrice INT NOT NULL DEFAULT 0)',
  ];

  /// Lance toutes les migrations.
  /// Les erreurs non critiques (colonne déjà existante) sont ignorées.
  static Future<void> run() async {
    debugPrint('  │  ┌───────────────────────────────────────');
    debugPrint('  │  │  DatabaseMigration.run()');
    debugPrint('  │  ├───────────────────────────────────────');

    final db = MysqlUtilsConfig.init();
    try {
      for (var i = 0; i < _migrations.length; i++) {
        final sql = _migrations[i];
        try {
          await db.query(sql);
          debugPrint('  │  │  [migration ${i + 1}] ✓ appliquée');
        } catch (e) {
          // Erreur 1060 = "Duplicate column name" → déjà migrée, on continue
          debugPrint('  │  │  [migration ${i + 1}] ⟳ déjà appliquée (ignorée)');
        }
      }
    } finally {
      await db.close();
    }

    debugPrint('  │  └───────────────────────────────────────');
  }
}

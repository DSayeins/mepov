import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:mepov/features/cart/data/datasource/cart_local_datasource.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../helpers/sqlite_test_helper.dart';

void main() {
  setUpAll(initSqliteFfi);

  late Directory dir;
  late Database db;
  late CartLocalDatasource datasource;

  setUp(() async {
    dir = await createTempDir();
    db = await LocalDatabaseService.openAt(dir.path);
    datasource = CartLocalDatasource(db);
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  SaleItem item(String productId, {bool promo = false}) => SaleItem(
    id: '', saleId: '', productId: productId, productName: 'Article $productId', quantity: 1, unitPrice: 1000,
    reduction: promo ? 100 : 0, hasPromotion: promo,
  );

  test("les articles gardent leur ordre d'ajout ; un article déjà présent n'est pas dupliqué", () async {
    await datasource.add(item('b'));
    await datasource.add(item('a', promo: true));
    await datasource.add(item('b'));

    final items = await datasource.getItems();
    expect(items.map((i) => i.productId), ['b', 'a']);
    expect((items.last.reduction, items.last.hasPromotion), (100, true));
  });

  test('quantité et remise de ligne sont enregistrées ; un article se retire', () async {
    await datasource.add(item('a'));
    await datasource.add(item('b'));
    await datasource.updateQuantity('a', 3);
    await datasource.updateReduction('a', 250);
    await datasource.remove('b');

    final a = (await datasource.getItems()).single;
    expect((a.quantity, a.reduction), (3, 250));
  });

  test('la remise globale est enregistrée ; vider remet tout à zéro', () async {
    await datasource.add(item('a'));
    await datasource.setDiscount(500);
    expect(await datasource.getDiscount(), 500);

    await datasource.clear();

    expect(await datasource.getItems(), isEmpty);
    expect(await datasource.getDiscount(), 0);
  });

  test('le panier survit à la réouverture de la base', () async {
    await datasource.add(item('a'));
    await datasource.setDiscount(300);
    await db.close();

    db = await LocalDatabaseService.openAt(dir.path);
    datasource = CartLocalDatasource(db);

    expect((await datasource.getItems()).single.productId, 'a');
    expect(await datasource.getDiscount(), 300);
  });
}

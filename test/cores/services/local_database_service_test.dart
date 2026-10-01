import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../helpers/sqlite_test_helper.dart';
import '../../helpers/v2_database_fixture.dart';

void main() {
  setUpAll(initSqliteFfi);

  late Directory dir;
  setUp(() async => dir = await createTempDir());
  tearDown(() async => dir.delete(recursive: true));

  group('openAt', () {
    test('crée une base neuve à la version courante', () async {
      final db = await LocalDatabaseService.openAt(dir.path);
      expect(await db.getVersion(), LocalDatabaseService.currentVersion);
      expect(File(p.join(dir.path, LocalDatabaseService.fileName)).existsSync(), isTrue);
      await db.close();
    });

    test('une base v2 (version client 108bfbd) conserve ses données métier en v11', () async {
      await createV2Database(p.join(dir.path, LocalDatabaseService.fileName));

      final db = await LocalDatabaseService.openAt(dir.path);

      expect(await db.getVersion(), 11);
      for (final table in ['shops', 'products', 'clients', 'sales', 'sale_items', 'payments', 'expenses']) {
        expect(await db.query(table), hasLength(1), reason: table);
      }
      expect((await db.query('products')).single['name'], 'Riz 5 kg');
      expect((await db.query('expenses')).single['sale_id'], isNull);
      // Migrations v5 et v11 inchangées (décision utilisateur) : comptes et serveur à reconfigurer.
      expect(await db.query('users'), isEmpty);
      expect(await db.query('first_config'), isEmpty);
      expect(await db.query('servers'), isEmpty);
      await db.close();
    });
  });
}

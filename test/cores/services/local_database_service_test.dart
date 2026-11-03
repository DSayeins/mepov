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

    test('v13 : la source des mouvements existants est déduite du motif et du sens', () async {
      final db = await LocalDatabaseService.openAt(dir.path);
      Future<void> movement(String id, String type, {String? origin, String? destination, String? reason}) =>
          db.insert('movements', {
            'id': id, 'product_id': 'p1', 'type': type, 'quantity': 1, 'created_at': '2026-10-01T00:00:00',
            'origin': origin, 'destination': destination, 'reason': reason,
          });

      await movement('vente', 'stock_out', reason: 'vente #abc');
      await movement('remb', 'stock_in', reason: 'remboursement #abc');
      await movement('transfert-recu', 'stock_in', origin: 'Boutique B');
      await movement('transfert-envoye', 'stock_out', destination: 'Boutique B');
      await movement('manuel', 'stock_in', origin: 'Fournisseur', destination: 'Plateau', reason: 'Réassort');
      await movement('ajustement', 'adjustment', origin: 'Plateau', destination: 'Plateau');

      await LocalDatabaseService.backfillMovementSource(db);

      final sources = {for (final r in await db.query('movements')) r['id']: r['source']};
      expect(sources, {
        'vente': 'sale',
        'remb': 'refund',
        'transfert-recu': 'transfer',
        'transfert-envoye': 'transfer',
        'manuel': 'manual',
        'ajustement': 'manual',
      });
      await db.close();
    });

    test('v15 : cache des boutiques de destination ; table des destinataires locaux supprimée', () async {
      final db = await LocalDatabaseService.openAt(dir.path);
      final tables = (await db.rawQuery("SELECT name FROM sqlite_master WHERE type = 'table'")).map((r) => r['name']);
      expect(tables, contains('shop_destinations'));
      expect(tables, isNot(contains('recipients')));
      await db.close();
    });

    test('v16 : la vente enregistre son auteur ; inconnu pour les ventes existantes', () async {
      await createV2Database(p.join(dir.path, LocalDatabaseService.fileName));

      final db = await LocalDatabaseService.openAt(dir.path);

      final sale = (await db.query('sales')).single;
      expect(sale.containsKey('user_id'), isTrue);
      expect(sale['user_name'], isNull);
      // v17 : pas de remise globale sur les ventes existantes.
      expect(sale['discount'], 0);
      await db.close();
    });

    test('v18 : tables du panier en cours', () async {
      final db = await LocalDatabaseService.openAt(dir.path);
      final tables = (await db.rawQuery("SELECT name FROM sqlite_master WHERE type = 'table'")).map((r) => r['name']);
      expect(tables, containsAll(['cart_items', 'cart']));
      await db.close();
    });

    test('v19 : clôtures et date de mise en service', () async {
      final db = await LocalDatabaseService.openAt(dir.path);
      final tables = (await db.rawQuery("SELECT name FROM sqlite_master WHERE type = 'table'")).map((r) => r['name']);
      expect(tables, containsAll(['cashier_closures', 'app_settings']));
      final start = await db.query('app_settings', where: 'key = ?', whereArgs: [LocalDatabaseService.closureServiceStartKey]);
      expect(start, hasLength(1));
      expect(DateTime.tryParse(start.single['value']! as String), isNotNull);
      await db.close();
    });

    test('v19 : une base v2 migrée reçoit aussi la date de mise en service', () async {
      await createV2Database(p.join(dir.path, LocalDatabaseService.fileName));
      final db = await LocalDatabaseService.openAt(dir.path);
      final start = await db.query('app_settings', where: 'key = ?', whereArgs: [LocalDatabaseService.closureServiceStartKey]);
      expect(start, hasLength(1));
      expect(await db.query('cashier_closures'), isEmpty);
      await db.close();
    });

    test('v20 : prix d\'achat facultatif, inconnu pour les articles existants', () async {
      await createV2Database(p.join(dir.path, LocalDatabaseService.fileName));
      final db = await LocalDatabaseService.openAt(dir.path);
      final product = (await db.query('products')).single;
      expect(product.containsKey('purchase_price'), isTrue);
      expect(product['purchase_price'], isNull);
      await db.close();
    });

    test('une base v2 (version client 108bfbd) conserve ses données métier en v20', () async {
      await createV2Database(p.join(dir.path, LocalDatabaseService.fileName));

      final db = await LocalDatabaseService.openAt(dir.path);

      expect(await db.getVersion(), 20);
      // v14 : suppressions logiques, toutes les lignes existantes restent actives.
      for (final table in ['products', 'expenses', 'clients']) {
        expect((await db.query(table)).single['deleted_at'], isNull, reason: table);
      }
      for (final table in ['shops', 'products', 'clients', 'sales', 'sale_items', 'payments', 'expenses']) {
        expect(await db.query(table), hasLength(1), reason: table);
      }
      expect((await db.query('products')).single['name'], 'Riz 5 kg');
      expect((await db.query('expenses')).single['sale_id'], isNull);
      // v12 : les dépenses existantes sont réputées payées en espèces.
      expect((await db.query('expenses')).single['payment_method'], 'cash');
      // Migrations v5 et v11 inchangées (décision utilisateur) : comptes et serveur à reconfigurer.
      expect(await db.query('users'), isEmpty);
      expect(await db.query('first_config'), isEmpty);
      expect(await db.query('servers'), isEmpty);
      await db.close();
    });
  });

  group('applyPendingRestore', () {
    File current() => File(p.join(dir.path, LocalDatabaseService.fileName));
    File pending() => File(p.join(dir.path, LocalDatabaseService.pendingRestoreFileName));
    List<FileSystemEntity> backups() {
      final d = Directory(p.join(dir.path, LocalDatabaseService.backupsDirName));
      return d.existsSync() ? d.listSync() : [];
    }

    test('ne fait rien sans fichier en attente', () async {
      current().writeAsStringSync('actuelle');
      await LocalDatabaseService.applyPendingRestore(dir.path);
      expect(current().readAsStringSync(), 'actuelle');
      expect(backups(), isEmpty);
    });

    test('remplace la base et supprime le fichier en attente', () async {
      current().writeAsStringSync('actuelle');
      pending().writeAsStringSync('restauree');
      await LocalDatabaseService.applyPendingRestore(dir.path);
      expect(current().readAsStringSync(), 'restauree');
      expect(pending().existsSync(), isFalse);
    });

    test('garde une copie .bak de la base remplacée', () async {
      current().writeAsStringSync('actuelle');
      pending().writeAsStringSync('restauree');
      await LocalDatabaseService.applyPendingRestore(dir.path);
      final bak = backups().whereType<File>().single;
      expect(p.basename(bak.path), matches(RegExp(r'^mepov\.pre-restore\.\d{8}_\d{6}\.bak$')));
      expect(bak.readAsStringSync(), 'actuelle');
    });

    test('fonctionne sans base existante (première installation)', () async {
      pending().writeAsStringSync('restauree');
      await LocalDatabaseService.applyPendingRestore(dir.path);
      expect(current().readAsStringSync(), 'restauree');
      expect(backups(), isEmpty);
    });

    test('supprime un journal orphelin pour qu\'il ne soit pas rejoué', () async {
      current().writeAsStringSync('actuelle');
      final journal = File('${current().path}-journal')..writeAsStringSync('journal');
      pending().writeAsStringSync('restauree');
      await LocalDatabaseService.applyPendingRestore(dir.path);
      expect(journal.existsSync(), isFalse);
    });

    test('conserve la base actuelle si le remplacement échoue', () async {
      current().writeAsStringSync('actuelle');
      pending().writeAsStringSync('restauree');
      // Un fichier à la place du dossier backups empêche la copie de sécurité.
      File(p.join(dir.path, LocalDatabaseService.backupsDirName)).writeAsStringSync('bloque');
      await LocalDatabaseService.applyPendingRestore(dir.path);
      expect(current().readAsStringSync(), 'actuelle');
      expect(pending().existsSync(), isFalse);
    });

    test('signale un échec de restauration, une seule fois', () async {
      current().writeAsStringSync('actuelle');
      pending().writeAsStringSync('restauree');
      File(p.join(dir.path, LocalDatabaseService.backupsDirName)).writeAsStringSync('bloque');
      await LocalDatabaseService.applyPendingRestore(dir.path);
      expect(LocalDatabaseService.consumeRestoreFailure(), isTrue);
      expect(LocalDatabaseService.consumeRestoreFailure(), isFalse);
    });

    test('aucun échec signalé après une restauration réussie', () async {
      LocalDatabaseService.consumeRestoreFailure();
      pending().writeAsStringSync('restauree');
      await LocalDatabaseService.applyPendingRestore(dir.path);
      expect(LocalDatabaseService.consumeRestoreFailure(), isFalse);
    });

    test('signale une restauration appliquée, une seule fois (pour le journal)', () async {
      LocalDatabaseService.consumeRestoreApplied();
      pending().writeAsStringSync('restauree');
      await LocalDatabaseService.applyPendingRestore(dir.path);
      expect(LocalDatabaseService.consumeRestoreApplied(), isTrue);
      expect(LocalDatabaseService.consumeRestoreApplied(), isFalse);
    });

    test('pas de restauration signalée sans fichier en attente ou après un échec', () async {
      LocalDatabaseService.consumeRestoreApplied();
      await LocalDatabaseService.applyPendingRestore(dir.path);
      expect(LocalDatabaseService.consumeRestoreApplied(), isFalse);

      current().writeAsStringSync('actuelle');
      pending().writeAsStringSync('restauree');
      File(p.join(dir.path, LocalDatabaseService.backupsDirName)).writeAsStringSync('bloque');
      await LocalDatabaseService.applyPendingRestore(dir.path);
      expect(LocalDatabaseService.consumeRestoreApplied(), isFalse);
    });

    test('ne lève pas si le fichier en attente ne peut pas être supprimé', () async {
      current().writeAsStringSync('actuelle');
      pending().writeAsStringSync('restauree');
      File(p.join(dir.path, LocalDatabaseService.backupsDirName)).writeAsStringSync('bloque');
      // Un fichier en lecture seule ne peut pas être supprimé sous Windows.
      Process.runSync('attrib', ['+R', pending().path]);
      addTearDown(() => Process.runSync('attrib', ['-R', pending().path]));

      await expectLater(LocalDatabaseService.applyPendingRestore(dir.path), completes);
      expect(current().readAsStringSync(), 'actuelle');
    });

    test('openAt applique la restauration puis migre (scénario client)', () async {
      await LocalDatabaseService.openAt(dir.path).then((db) => db.close());
      await createV2Database(pending().path);

      final db = await LocalDatabaseService.openAt(dir.path);

      expect(await db.getVersion(), 20);
      expect((await db.query('products')).single['name'], 'Riz 5 kg');
      await db.close();
    });
  });
}

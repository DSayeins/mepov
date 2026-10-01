import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/services/database_file_validator.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:mepov/features/backup/data/datasource/backup_local_datasource.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../helpers/sqlite_test_helper.dart';

void main() {
  setUpAll(initSqliteFfi);

  late Directory dir;
  late Database db;
  late BackupLocalDatasource datasource;

  setUp(() async {
    dir = await createTempDir();
    db = await LocalDatabaseService.openAt(dir.path);
    await db.insert('products', {'id': 'prod-1', 'name': 'Riz', 'price': 4500, 'quantity': 3, 'created_at': ''});
    datasource = BackupLocalDatasource(db, const DatabaseFileValidator());
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  Future<List<Map<String, Object?>>> productsIn(String path) async {
    final copy = await databaseFactoryFfi.openDatabase(path, options: OpenDatabaseOptions(readOnly: true));
    final rows = await copy.query('products');
    await copy.close();
    return rows;
  }

  group('exportTo', () {
    test('produit une base lisible au contenu identique', () async {
      final target = p.join(dir.path, 'manuelle.db');
      await datasource.exportTo(target);
      expect((await productsIn(target)).single['name'], 'Riz');
    });

    test('remplace un fichier existant', () async {
      final target = p.join(dir.path, 'manuelle.db');
      File(target).writeAsStringSync('ancien contenu');
      await datasource.exportTo(target);
      expect((await productsIn(target)).single['name'], 'Riz');
    });

    test('accepte un chemin avec espaces et apostrophe', () async {
      final folder = Directory(p.join(dir.path, "Sauvegardes d'Awa"))..createSync();
      final target = p.join(folder.path, "copie l'été.db");
      await datasource.exportTo(target);
      expect(File(target).existsSync(), isTrue);
    });
  });

  group('sauvegardes automatiques', () {
    Directory autoDir() => Directory(p.join(dir.path, LocalDatabaseService.backupsDirName, 'auto'));

    test('crée le dossier et une sauvegarde lisible', () async {
      final path = await datasource.createAutoBackup();
      expect(p.dirname(path), autoDir().path);
      expect(p.basename(path), matches(RegExp(r'^mepov_\d{8}_\d{6}\.db$')));
      expect((await productsIn(path)).single['name'], 'Riz');
    });

    test('ne garde que les 10 plus récentes et ignore les autres fichiers', () async {
      autoDir().createSync(recursive: true);
      for (var i = 10; i < 22; i++) {
        File(p.join(autoDir().path, 'mepov_20260101_0000$i.db')).writeAsStringSync('ancienne');
      }
      final notes = File(p.join(autoDir().path, 'notes.txt'))..writeAsStringSync('à garder');

      final created = await datasource.createAutoBackup();

      final kept = (await datasource.getAutoBackups()).map((b) => p.basename(b.path)).toList();
      expect(kept, hasLength(BackupLocalDatasource.maxAutoBackups));
      expect(kept.first, p.basename(created));
      expect(kept, isNot(contains('mepov_20260101_000012.db')));
      expect(notes.existsSync(), isTrue);
    });

    test('liste vide si aucune sauvegarde', () async {
      expect(await datasource.getAutoBackups(), isEmpty);
    });
  });

  test('stageRestore copie le fichier en restore_pending.db', () async {
    final source = p.join(dir.path, 'source.db');
    await datasource.exportTo(source);
    await datasource.stageRestore(source);
    final pending = File(p.join(dir.path, LocalDatabaseService.pendingRestoreFileName));
    expect(pending.existsSync(), isTrue);
    expect(File(source).existsSync(), isTrue);
  });
}

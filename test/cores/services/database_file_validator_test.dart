import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/error/backup_exception.dart';
import 'package:mepov/cores/services/database_file_validator.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../helpers/sqlite_test_helper.dart';
import '../../helpers/v2_database_fixture.dart';

void main() {
  setUpAll(initSqliteFfi);

  late Directory dir;
  const validator = DatabaseFileValidator();
  setUp(() async => dir = await createTempDir());
  tearDown(() async => dir.delete(recursive: true));

  Matcher throwsReason(InvalidBackupReason reason) =>
      throwsA(isA<InvalidBackupException>().having((e) => e.reason, 'reason', reason));

  test('accepte une base à la version courante', () async {
    final source = Directory(p.join(dir.path, 'source'))..createSync();
    await LocalDatabaseService.openAt(source.path).then((db) => db.close());
    await expectLater(validator.validate(p.join(source.path, LocalDatabaseService.fileName)), completes);
  });

  test('accepte la base v2 du client', () async {
    final path = p.join(dir.path, 'client.db');
    await createV2Database(path);
    await expectLater(validator.validate(path), completes);
  });

  test('refuse un fichier qui n\'est pas une base SQLite', () async {
    final path = p.join(dir.path, 'notes.db');
    File(path).writeAsStringSync('ceci n\'est pas une base');
    await expectLater(validator.validate(path), throwsReason(InvalidBackupReason.notDatabase));
  });

  test('refuse un fichier vide', () async {
    final path = p.join(dir.path, 'vide.db');
    File(path).createSync();
    await expectLater(validator.validate(path), throwsReason(InvalidBackupReason.missingTables));
  });

  test('refuse une base SQLite sans les tables Mepov', () async {
    final path = p.join(dir.path, 'autre.db');
    final db = await databaseFactoryFfi.openDatabase(path);
    await db.execute('CREATE TABLE notes (id INTEGER)');
    await db.close();
    await expectLater(validator.validate(path), throwsReason(InvalidBackupReason.missingTables));
  });

  test('refuse une base créée par une version plus récente', () async {
    final source = Directory(p.join(dir.path, 'source'))..createSync();
    final db = await LocalDatabaseService.openAt(source.path);
    await db.setVersion(LocalDatabaseService.currentVersion + 1);
    await db.close();
    await expectLater(
      validator.validate(p.join(source.path, LocalDatabaseService.fileName)),
      throwsReason(InvalidBackupReason.newerVersion),
    );
  });

  test('refuse une base tronquée (copie interrompue)', () async {
    final path = p.join(dir.path, 'client.db');
    await createV2Database(path);
    final bytes = File(path).readAsBytesSync();
    File(path).writeAsBytesSync(bytes.sublist(0, 4096 * 2));
    await expectLater(validator.validate(path), throwsReason(InvalidBackupReason.notDatabase));
  });

  test('refuse une base dont la migration échouerait', () async {
    final path = p.join(dir.path, 'client.db');
    await createV2Database(path);
    // La migration v3 fait ALTER TABLE expenses : sans cette table, elle échoue.
    final db = await databaseFactoryFfi.openDatabase(path);
    await db.execute('DROP TABLE expenses');
    await db.close();
    await expectLater(validator.validate(path), throwsReason(InvalidBackupReason.notDatabase));
  });

  test('ne crée aucun fichier à côté de la source', () async {
    final source = Directory(p.join(dir.path, 'source'))..createSync();
    final path = p.join(source.path, 'client.db');
    await createV2Database(path);
    await validator.validate(path);
    expect(source.listSync().map((e) => p.basename(e.path)), ['client.db']);
  });
}

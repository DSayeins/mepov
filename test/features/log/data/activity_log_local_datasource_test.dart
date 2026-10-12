import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:mepov/features/log/data/datasource/activity_log_local_datasource.dart';
import 'package:mepov/features/log/domain/models/activity_action.dart';
import 'package:mepov/features/log/domain/models/activity_log.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../helpers/sqlite_test_helper.dart';

void main() {
  setUpAll(initSqliteFfi);

  late Directory dir;
  late Database db;
  late ActivityLogLocalDatasource datasource;

  setUp(() async {
    dir = await createTempDir();
    db = await LocalDatabaseService.openAt(dir.path);
    datasource = ActivityLogLocalDatasource(db);
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  ActivityLog entry(String id, DateTime at, {ActivityAction action = ActivityAction.login}) =>
      ActivityLog(id: id, action: action, createdAt: at, username: 'Awa');

  test('du plus récent au plus ancien, dans la limite demandée', () async {
    await datasource.insert(entry('a', DateTime(2026, 10, 1)));
    await datasource.insert(entry('b', DateTime(2026, 10, 3)));
    await datasource.insert(entry('c', DateTime(2026, 10, 2)));

    expect((await datasource.getAll()).map((l) => l.id), ['b', 'c', 'a']);
    expect((await datasource.getAll(limit: 2)).map((l) => l.id), ['b', 'c']);
  });

  test('purge : supprime les entrées antérieures à la limite et renvoie leur nombre', () async {
    await datasource.insert(entry('ancien', DateTime(2025, 10, 11, 23)));
    await datasource.insert(entry('limite', DateTime(2025, 10, 12)));
    await datasource.insert(entry('recent', DateTime(2026, 10, 1)));

    expect(await datasource.deleteOlderThan(DateTime(2025, 10, 12)), 1);
    expect((await datasource.getAll()).map((l) => l.id), ['recent', 'limite']);
  });

  test('une action inconnue en base est lue comme « inconnue » sans bloquer le reste', () async {
    await datasource.insert(entry('a', DateTime(2026, 10, 1)));
    await db.insert('activity_logs', {'id': 'z', 'action': 'actionFuture', 'created_at': '2026-10-02T00:00:00'});

    final logs = await datasource.getAll();
    expect(logs.map((l) => l.action), [ActivityAction.unknown, ActivityAction.login]);
  });
}

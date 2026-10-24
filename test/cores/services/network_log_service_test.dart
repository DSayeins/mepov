import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mepov/cores/services/network_log_service.dart';
import 'package:path/path.dart' as p;

import '../../helpers/sqlite_test_helper.dart';

void main() {
  late Directory dir;

  setUp(() async => dir = await createTempDir());
  tearDown(() async => dir.delete(recursive: true));

  test('anciens journaux (corps de requêtes, données clients) supprimés à l\'ouverture', () async {
    final legacy = File(p.join(dir.path, 'network.log'))..writeAsStringSync('{"clients": [...]}');
    final legacyOld = File(p.join(dir.path, 'network.old.log'))..writeAsStringSync('{"clients": [...]}');

    final service = NetworkLogService(directory: () async => dir);
    await service.readLog();

    expect(legacy.existsSync(), isFalse);
    expect(legacyOld.existsSync(), isFalse);
  });

  test('le nouveau journal est conservé d\'un lancement à l\'autre', () async {
    final first = NetworkLogService(directory: () async => dir);
    first.write('GET /api/ping 200');
    await Future<void>.delayed(const Duration(milliseconds: 100));

    final second = NetworkLogService(directory: () async => dir);
    expect(await second.readLog(), contains('GET /api/ping 200'));
  });

  test('écritures en rafale (une requête = plusieurs lignes) : toutes intactes, dans l\'ordre', () async {
    final service = NetworkLogService(directory: () async => dir);
    final lines = [for (var i = 0; i < 50; i++) 'ligne $i : ${'x' * 40}'];
    for (final line in lines) {
      service.write(line);
    }

    final log = await service.readLog();
    expect(log.trim().split('\n'), lines);
  });
}

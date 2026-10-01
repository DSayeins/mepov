import 'dart:io';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Initialise SQLite FFI pour les tests (à appeler dans `setUpAll`).
void initSqliteFfi() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
}

/// Dossier temporaire propre à un test ; à supprimer dans `tearDown`.
Future<Directory> createTempDir() => Directory.systemTemp.createTemp('mepov_test_');

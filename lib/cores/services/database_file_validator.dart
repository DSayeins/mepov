import 'dart:io';

import 'package:mepov/cores/error/backup_exception.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Vérifie qu'un fichier est une sauvegarde Mepov restaurable.
/// Travaille sur une copie temporaire : le fichier source n'est jamais modifié.
class DatabaseFileValidator {
  const DatabaseFileValidator();

  static const List<String> requiredTables = ['products', 'sales', 'sale_items', 'payments'];

  /// Lève [InvalidBackupException] si [path] ne peut pas être restauré.
  Future<void> validate(String path) async {
    final tempDir = await Directory.systemTemp.createTemp('mepov_validate_');
    Database? db;
    try {
      final copy = await File(path).copy(join(tempDir.path, 'candidate.db'));

      final List<String> tables;
      final int version;
      try {
        db = await databaseFactoryFfi.openDatabase(
          copy.path,
          options: OpenDatabaseOptions(readOnly: true, singleInstance: false),
        );
        final rows = await db.rawQuery("SELECT name FROM sqlite_master WHERE type = 'table'");
        tables = rows.map((row) => row['name'] as String).toList();
        version = await db.getVersion();
      } on DatabaseException {
        throw const InvalidBackupException(InvalidBackupReason.notDatabase);
      }

      if (!requiredTables.every(tables.contains)) {
        throw const InvalidBackupException(InvalidBackupReason.missingTables);
      }
      if (version > LocalDatabaseService.currentVersion) {
        throw const InvalidBackupException(InvalidBackupReason.newerVersion);
      }
    } finally {
      await db?.close();
      await tempDir.delete(recursive: true);
    }
  }
}

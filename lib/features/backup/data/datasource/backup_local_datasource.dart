import 'dart:io';

import 'package:intl/intl.dart';
import 'package:mepov/cores/services/database_file_validator.dart';
import 'package:mepov/cores/services/local_database_service.dart';
import 'package:mepov/features/backup/domain/models/backup_file.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class BackupLocalDatasource {
  const BackupLocalDatasource(this._db, this._validator);

  /// Nombre de sauvegardes automatiques conservées.
  static const int maxAutoBackups = 10;

  final Database _db;
  final DatabaseFileValidator _validator;

  String get _dirPath => dirname(_db.path);
  String get _autoDirPath => join(_dirPath, LocalDatabaseService.backupsDirName, 'auto');

  /// Copie cohérente de la base vers [path], même pendant une écriture.
  /// `VACUUM INTO` refuse d'écrire sur un fichier existant : il est supprimé avant.
  Future<void> exportTo(String path) async {
    final target = File(path);
    if (await target.exists()) await target.delete();
    await _db.execute('VACUUM INTO ?', [path]);
  }

  /// Crée une sauvegarde automatique puis ne garde que les [maxAutoBackups] plus récentes.
  Future<String> createAutoBackup() async {
    final dir = await Directory(_autoDirPath).create(recursive: true);
    final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final path = join(dir.path, 'mepov_$stamp.db');
    await exportTo(path);

    final files = await _autoBackupFiles();
    for (final old in files.skip(maxAutoBackups)) {
      await old.delete();
    }
    return path;
  }

  /// Sauvegardes automatiques, de la plus récente à la plus ancienne.
  Future<List<BackupFile>> getAutoBackups() async {
    final files = await _autoBackupFiles();
    return [
      for (final file in files)
        BackupFile(path: file.path, createdAt: (await file.stat()).modified, sizeBytes: await file.length()),
    ];
  }

  Future<void> validate(String path) => _validator.validate(path);

  /// Place [path] en attente : il remplacera la base au prochain démarrage.
  Future<void> stageRestore(String path) async {
    await File(path).copy(join(_dirPath, LocalDatabaseService.pendingRestoreFileName));
  }

  /// Fichiers `mepov_*.db` du dossier automatique, triés du plus récent au plus ancien
  /// (le nom contient l'horodatage `yyyyMMdd_HHmmss`).
  Future<List<File>> _autoBackupFiles() async {
    final dir = Directory(_autoDirPath);
    if (!await dir.exists()) return [];
    final files = await dir
        .list()
        .where((e) => e is File && basename(e.path).startsWith('mepov_') && e.path.endsWith('.db'))
        .cast<File>()
        .toList();
    files.sort((a, b) => basename(b.path).compareTo(basename(a.path)));
    return files;
  }
}

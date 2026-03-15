import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

// ─────────────────────────────────────────────
//  BACKUP CONFIG
//  Persisté en JSON dans le dossier de support
//  de l'application (AppData\Roaming\... sur Windows).
// ─────────────────────────────────────────────

class BackupConfig {
  const BackupConfig({this.folderPath, this.lastBackupAt});

  final String? folderPath;
  final DateTime? lastBackupAt;

  /// Vrai si la configuration contient un dossier cible et que la dernière
  /// sauvegarde remonte à plus de 24 heures (ou n'a jamais eu lieu).
  bool get needsAutoBackup {
    if (folderPath == null || folderPath!.isEmpty) return false;
    if (lastBackupAt == null) return true;
    return DateTime.now().difference(lastBackupAt!) >= const Duration(hours: 24);
  }

  BackupConfig copyWith({String? folderPath, DateTime? lastBackupAt}) {
    return BackupConfig(
      folderPath: folderPath ?? this.folderPath,
      lastBackupAt: lastBackupAt ?? this.lastBackupAt,
    );
  }

  // ── Sérialisation ─────────────────────────────

  Map<String, dynamic> toMap() => {
    'folderPath': folderPath,
    'lastBackupAt': lastBackupAt?.toIso8601String(),
  };

  factory BackupConfig.fromMap(Map<String, dynamic> map) => BackupConfig(
    folderPath: map['folderPath'] as String?,
    lastBackupAt: map['lastBackupAt'] != null ? DateTime.parse(map['lastBackupAt'] as String) : null,
  );

  // ── Fichier de persistance ─────────────────────

  static Future<File> _configFile() async {
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}/backup_config.json');
  }

  static Future<BackupConfig> load() async {
    try {
      final file = await _configFile();
      if (!file.existsSync()) return const BackupConfig();
      final json = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      return BackupConfig.fromMap(json);
    } catch (e) {
      debugPrint('BackupConfig.load() error: $e');
      return const BackupConfig();
    }
  }

  Future<void> save() async {
    try {
      final file = await _configFile();
      await file.writeAsString(jsonEncode(toMap()));
    } catch (e) {
      debugPrint('BackupConfig.save() error: $e');
    }
  }
}

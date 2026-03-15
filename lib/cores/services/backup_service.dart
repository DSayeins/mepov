import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:mepov/cores/config/database/mysql_utils_config.dart';
import 'package:mepov/cores/services/backup_config.dart';

// ─────────────────────────────────────────────
//  BACKUP SERVICE
//  Génère un dump SQL de toutes les tables MySQL
//  et le compresse dans un fichier ZIP horodaté.
// ─────────────────────────────────────────────

class BackupService {
  /// Lance une sauvegarde complète.
  /// Retourne le chemin absolu du fichier ZIP créé.
  Future<String> runBackup(String folderPath) async {
    final sql = await _generateDump();
    final zipPath = await _compress(sql, folderPath);
    return zipPath;
  }

  /// Vérifie la config et lance la sauvegarde si elle est nécessaire.
  /// Silencieux : ne lance pas d'exception vers l'appelant.
  /// Retourne le chemin du fichier créé, ou null si aucune sauvegarde nécessaire.
  Future<String?> autoBackupIfNeeded() async {
    try {
      final config = await BackupConfig.load();
      if (!config.needsAutoBackup) return null;

      debugPrint('  │  [BackupService] Sauvegarde automatique déclenchée...');
      final path = await runBackup(config.folderPath!);

      final updated = config.copyWith(lastBackupAt: DateTime.now());
      await updated.save();

      debugPrint('  │  [BackupService] Sauvegarde enregistrée : $path');
      return path;
    } catch (e, stack) {
      debugPrint('  │  [BackupService] Erreur auto-backup : $e');
      debugPrint('$stack');
      return null;
    }
  }

  // ── Génération du dump SQL ─────────────────────

  Future<String> _generateDump() async {
    final db = MysqlUtilsConfig.init();
    final buffer = StringBuffer();

    try {
      buffer.writeln('-- Mepov SQL Backup');
      buffer.writeln('-- Date : ${DateTime.now().toIso8601String()}');
      buffer.writeln('-- ─────────────────────────────────────────────');
      buffer.writeln();
      buffer.writeln('SET FOREIGN_KEY_CHECKS=0;');
      buffer.writeln();

      // ── Liste des tables ─────────────────────────
      final tablesResult = await db.query('SHOW TABLES');
      final tableNames = (tablesResult.rows as List).map((row) {
        final m = Map<String, dynamic>.from(row);
        return m.values.first.toString();
      }).toList();

      for (final tableName in tableNames) {
        // DDL — SHOW CREATE TABLE
        final ddlResult = await db.query('SHOW CREATE TABLE `$tableName`');
        final ddlRow = Map<String, dynamic>.from((ddlResult.rows as List).first);
        final createSql = ddlRow['Create Table']?.toString() ?? ddlRow.values.last.toString();

        buffer.writeln('-- Table: $tableName');
        buffer.writeln('DROP TABLE IF EXISTS `$tableName`;');
        buffer.writeln('$createSql;');
        buffer.writeln();

        // Données — SELECT *
        final dataResult = await db.query('SELECT * FROM `$tableName`');
        final rows = dataResult.rows as List;
        if (rows.isNotEmpty) {
          for (final row in rows) {
            final map = Map<String, dynamic>.from(row);
            final cols = map.keys.map((c) => '`$c`').join(', ');
            final vals = map.values.map(_escapeValue).join(', ');
            buffer.writeln('INSERT INTO `$tableName` ($cols) VALUES ($vals);');
          }
          buffer.writeln();
        }
      }

      buffer.writeln('SET FOREIGN_KEY_CHECKS=1;');
      buffer.writeln();
    } finally {
      await db.close();
    }

    return buffer.toString();
  }

  // ── Compression ZIP ───────────────────────────

  Future<String> _compress(String sqlContent, String folderPath) async {
    final timestamp = DateFormat('yyyy-MM-dd_HH-mm-ss').format(DateTime.now());
    final zipName = 'mepov_backup_$timestamp.zip';
    final zipPath = '$folderPath${Platform.pathSeparator}$zipName';

    final archive = Archive();
    final sqlBytes = sqlContent.codeUnits;
    archive.addFile(ArchiveFile('backup.sql', sqlBytes.length, sqlBytes));

    final zipData = ZipEncoder().encode(archive);
    if (zipData == null) throw Exception('Échec de la compression ZIP');

    await File(zipPath).writeAsBytes(zipData);
    return zipPath;
  }

  // ── Échappement des valeurs SQL ────────────────

  String _escapeValue(dynamic value) {
    if (value == null) return 'NULL';
    if (value is num) return value.toString();
    if (value is bool) return value ? '1' : '0';

    // Chaîne : échapper les apostrophes et les backslashes
    final str = value.toString().replaceAll('\\', '\\\\').replaceAll("'", "\\'");
    return "'$str'";
  }
}

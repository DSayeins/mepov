import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Écrit les logs réseau dans un fichier persistant.
/// Rotation automatique à 2 Mo : l'ancien fichier est conservé sous `.old.log`.
class NetworkLogService {
  NetworkLogService({Future<Directory> Function()? directory})
    : _directory = directory ?? getApplicationDocumentsDirectory;

  static const _maxBytes  = 2 * 1024 * 1024; // 2 Mo
  static const _fileName  = 'network-v2.log';
  static const _oldName   = 'network-v2.old.log';

  /// Journaux d'avant la v2 : ils contenaient le corps des requêtes (payload de synchronisation,
  /// données clients). Supprimés à la première ouverture.
  static const _legacyNames = ['network.log', 'network.old.log'];

  final Future<Directory> Function() _directory;
  File? _file;

  /// Écritures en file : lancées en parallèle, elles se recouvraient en fin de fichier et
  /// tronquaient les lignes (une requête en produit plusieurs).
  Future<void> _pending = Future.value();

  Future<File> _getFile() async {
    if (_file != null) return _file!;
    final dir  = await _directory();
    for (final name in _legacyNames) {
      try {
        final legacy = File(p.join(dir.path, name));
        if (await legacy.exists()) await legacy.delete();
      } catch (_) {}
    }
    _file = File(p.join(dir.path, _fileName));
    return _file!;
  }

  void write(Object message) {
    final text = message.toString();
    _pending = _pending.then((_) => _write(text));
    unawaited(_pending);
  }

  Future<void> _write(String message) async {
    try {
      final file = await _getFile();
      if (await file.exists() && await file.length() > _maxBytes) {
        final old = File(p.join(file.parent.path, _oldName));
        if (await old.exists()) await old.delete();
        await file.rename(old.path);
        _file = File(p.join(file.parent.path, _fileName));
      }
      await _file!.writeAsString('$message\n', mode: FileMode.append, flush: false);
    } catch (_) {}
  }

  /// Retourne le contenu du fichier log courant (vide si absent), après les écritures en cours.
  Future<String> readLog() async {
    await _pending;
    try {
      final file = await _getFile();
      if (!await file.exists()) return '';
      return await file.readAsString();
    } catch (_) {
      return '';
    }
  }

  /// Retourne le chemin du fichier log.
  Future<String> logPath() async {
    final file = await _getFile();
    return file.path;
  }
}

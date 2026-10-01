import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Écrit les logs réseau dans un fichier persistant.
/// Rotation automatique à 2 Mo : l'ancien fichier est conservé sous `.old.log`.
class NetworkLogService {
  static const _maxBytes  = 2 * 1024 * 1024; // 2 Mo
  static const _fileName  = 'network.log';
  static const _oldName   = 'network.old.log';

  File? _file;

  Future<File> _getFile() async {
    if (_file != null) return _file!;
    final dir  = await getApplicationDocumentsDirectory();
    _file = File(p.join(dir.path, _fileName));
    return _file!;
  }

  void write(Object message) {
    unawaited(_write(message.toString()));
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

  /// Retourne le contenu du fichier log courant (vide si absent).
  Future<String> readLog() async {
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

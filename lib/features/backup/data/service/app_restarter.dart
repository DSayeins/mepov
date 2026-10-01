import 'dart:io';

import 'package:mepov/cores/sync/sync_worker.dart';
import 'package:mepov/features/transfer/data/service/transfer_worker.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Relance l'application pour appliquer une restauration en attente.
class AppRestarter {
  const AppRestarter({
    required Database db,
    required SyncWorker syncWorker,
    required TransferWorker transferWorker,
  }) : _db = db,
       _syncWorker = syncWorker,
       _transferWorker = transferWorker;

  final Database _db;
  final SyncWorker _syncWorker;
  final TransferWorker _transferWorker;

  /// Arrête les workers et ferme la base (sinon Windows verrouille `mepov.db`
  /// et le remplacement échoue au démarrage), lance une nouvelle instance puis quitte.
  Future<void> restart() async {
    _syncWorker.dispose();
    _transferWorker.dispose();
    await _db.close();
    await Process.start(Platform.resolvedExecutable, const [], mode: ProcessStartMode.detached);
    exit(0);
  }
}

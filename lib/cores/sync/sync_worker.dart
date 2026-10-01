import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mepov/cores/network/api_endpoints.dart';
import 'package:mepov/cores/sync/sync_service.dart';

/// Tâche de fond qui rejoue la file de synchronisation à intervalle régulier.
/// Ne démarre qu'une seule instance — les appels [start] supplémentaires
/// sont ignorés si le timer est déjà actif.
class SyncWorker {
  SyncWorker({required SyncService syncService, required Dio dio}) : _syncService = syncService, _dio = dio;

  final SyncService _syncService;
  final Dio _dio;
  Timer? _timer;

  /// Lance le timer périodique. Sans effet si déjà démarré.
  void start() {
    if (_timer != null) return;
    _timer = Timer.periodic(const Duration(minutes: 5), (_) => _tick());
  }

  /// Arrête le timer et libère les ressources.
  void dispose() {
    _timer?.cancel();
    _timer = null;
  }

  /// Vérifie la connectivité puis déclenche [SyncService.replay].
  /// Les erreurs réseau sont silencieuses — la prochaine tick réessaiera.
  void _tick() {
    _isServerReachable().then((reachable) {
      if (!reachable) return;
      _syncService.replay().then((result) {
        if (result.synced > 0 || result.failed > 0) {
          debugPrint('[SyncWorker] synced=${result.synced} failed=${result.failed} pending=${result.pending}');
        }
      });
    });
  }

  /// Ping le serveur avec un timeout court pour détecter la connectivité.
  /// Retourne `false` si [baseUrl] est vide ou si le ping échoue.
  Future<bool> _isServerReachable() async {
    if (_dio.options.baseUrl.isEmpty) return false;
    try {
      await _dio.get(
        ApiEndpoints.ping,
        options: Options(sendTimeout: const Duration(seconds: 3), receiveTimeout: const Duration(seconds: 3)),
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}

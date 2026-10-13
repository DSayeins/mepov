import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mepov/cores/network/api_endpoints.dart';
import 'package:mepov/cores/services/network_log_service.dart';
import 'package:mepov/cores/services/shop_service.dart';
import 'package:mepov/cores/sync/sync_issue.dart';
import 'package:mepov/cores/sync/sync_status_service.dart';
import 'package:mepov/features/transfer/data/datasource/transfer_local_datasource.dart';
import 'package:mepov/features/transfer/data/datasource/transfer_remote_datasource.dart';

class TransferWorker {
  TransferWorker({
    required TransferLocalDatasource local,
    required TransferRemoteDatasource remote,
    required ShopService shopService,
    required Dio dio,
    required NetworkLogService networkLog,
    required SyncStatusService status,
  }) : _local = local,
       _remote = remote,
       _shopService = shopService,
       _dio = dio,
       _networkLog = networkLog,
       _status = status;

  final TransferLocalDatasource _local;
  final TransferRemoteDatasource _remote;
  final ShopService _shopService;
  final Dio _dio;
  final NetworkLogService _networkLog;
  final SyncStatusService _status;
  Timer? _timer;

  final _pendingController = StreamController<void>.broadcast();
  Stream<void> get onPendingReceived => _pendingController.stream;

  void start() {
    if (_timer != null) return;
    _timer = Timer.periodic(const Duration(minutes: 2), (_) => _tick());
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
    _pendingController.close();
  }

  void _tick() {
    _isServerReachable().then((reachable) {
      if (!reachable) return;
      if (_shopService.shopName == null) return;
      flushQueue();
      _fetchPending();
      refreshDestinations();
    });
  }

  /// Rafraîchit le cache des boutiques de destination ; en cas d'échec, l'ancien cache est conservé.
  Future<void> refreshDestinations() async {
    try {
      await _local.saveDestinations(await _remote.getShops());
    } catch (_) {}
  }

  Future<void> _fetchPending() async {
    try {
      final transfers = await _remote.getPending();
      var hasNew = false;
      for (final t in transfers) {
        if (await _local.isAcknowledged(t.id)) continue;
        await _local.createStockMovement(t.productName, t.quantity, t.fromShop);
        await _local.insertReceived(t.copyWith(status: 'acknowledged'));
        try {
          await _remote.acknowledge(t.id);
        } catch (_) {
          await _local.enqueue('acknowledge', {'id': t.id});
        }
        hasNew = true;
      }
      if (hasNew) _pendingController.add(null);
    } catch (_) {}
  }

  /// Rejoue la file hors ligne. Un élément refusé par le serveur (4xx sauf 401) est retiré : le renvoyer
  /// échouerait indéfiniment. Un envoi refusé est signalé ; un 401 attend la reconnexion.
  Future<void> flushQueue() async {
    final items = await _local.getQueue();
    for (final item in items) {
      final action = item['action'] as String;
      final payload = item['payload'] as Map<String, dynamic>;
      try {
        if (action == 'send') {
          final productName = payload['product_name'] as String;
          final toShop = payload['to_shop'] as String;
          final quantity = payload['quantity'] as int;
          // Un élément mis en file par une version précédente n'a pas d'identifiant : il part par son
          // nom (encore accepté par le serveur), et son éventuel from_shop est ignoré.
          final transfer = await _remote.send(
            toShopId: payload['to_shop_id'] as String?,
            toShopName: toShop,
            productName: productName,
            quantity: quantity,
          );
          await _local.insertSent(transfer);
          await _local.decrementStock(productName, quantity, toShop);
        } else if (action == 'acknowledge') {
          await _remote.acknowledge(payload['id'] as String);
        }
        await _local.dequeue(item['id'] as String);
      } on DioException catch (e) {
        final code = e.response?.statusCode;
        if (code == null || code == 401 || code >= 500) continue; // réseau, reconnexion, serveur : conservé
        await _local.dequeue(item['id'] as String);
        final reason = e.response?.data is Map ? (e.response!.data as Map)['message'] as String? : null;
        _networkLog.write('[Transfer] $action refusé ($code) : ${reason ?? '—'} $payload');
        if (action == 'send') {
          _status.report(
            SyncTransferRejected(
              productName: payload['product_name'] as String,
              toShop: payload['to_shop'] as String,
              reason: reason,
            ),
          );
        }
      } catch (_) {
        // erreur locale : conservé en file, nouvel essai au prochain passage
      }
    }
    debugPrint('[TransferWorker] flush terminé (${items.length} item(s))');
  }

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

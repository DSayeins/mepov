import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mepov/cores/network/api_endpoints.dart';
import 'package:mepov/cores/services/shop_service.dart';
import 'package:mepov/features/transfer/data/datasource/transfer_local_datasource.dart';
import 'package:mepov/features/transfer/data/datasource/transfer_remote_datasource.dart';

class TransferWorker {
  TransferWorker({
    required TransferLocalDatasource local,
    required TransferRemoteDatasource remote,
    required ShopService shopService,
    required Dio dio,
  }) : _local = local,
       _remote = remote,
       _shopService = shopService,
       _dio = dio;

  final TransferLocalDatasource _local;
  final TransferRemoteDatasource _remote;
  final ShopService _shopService;
  final Dio _dio;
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
      final shop = _shopService.shopName;
      if (shop == null) return;
      _flush(shop);
      _fetchPending(shop);
    });
  }

  Future<void> _fetchPending(String shop) async {
    try {
      final transfers = await _remote.getPending(shop);
      var hasNew = false;
      for (final t in transfers) {
        if (await _local.isAcknowledged(t.id)) continue;
        await _local.createStockMovement(t.productName, t.quantity, t.fromShop);
        await _local.insertReceived(t.copyWith(status: 'acknowledged'));
        try {
          await _remote.acknowledge(t.id, shop);
        } catch (_) {
          await _local.enqueue('acknowledge', {'id': t.id, 'shop': shop});
        }
        hasNew = true;
      }
      if (hasNew) _pendingController.add(null);
    } catch (_) {}
  }

  Future<void> _flush(String shop) async {
    final items = await _local.getQueue();
    for (final item in items) {
      final action = item['action'] as String;
      final payload = item['payload'] as Map<String, dynamic>;
      try {
        if (action == 'send') {
          final productName = payload['product_name'] as String;
          final toShop = payload['to_shop'] as String;
          final quantity = payload['quantity'] as int;
          final transfer = await _remote.send(
            fromShop: payload['from_shop'] as String,
            toShop: toShop,
            productName: productName,
            quantity: quantity,
          );
          await _local.insertSent(transfer);
          await _local.decrementStock(productName, quantity, toShop);
        } else if (action == 'acknowledge') {
          await _remote.acknowledge(payload['id'] as String, payload['shop'] as String);
        }
        await _local.dequeue(item['id'] as String);
      } catch (_) {
        // conserve en file si l'envoi échoue à nouveau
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

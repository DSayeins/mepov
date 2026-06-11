import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityWatcher {
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _isOnline = false;

  bool get isOnline => _isOnline;

  Future<void> start() async {
    final initial = await Connectivity().checkConnectivity();
    _isOnline = !_isOffline(initial);

    _subscription = Connectivity().onConnectivityChanged.listen((results) {
      _isOnline = !_isOffline(results);
    });
  }

  void dispose() {
    _subscription?.cancel();
    _subscription = null;
  }

  bool _isOffline(List<ConnectivityResult> results) =>
      results.every((r) => r == ConnectivityResult.none);
}

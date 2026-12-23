import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Barre latérale repliée ou non : choix du poste, conservé d'un lancement à l'autre.
class SidebarSettings {
  SidebarSettings(this._storage);

  final FlutterSecureStorage _storage;

  static const _key = 'sidebar_collapsed';

  final ValueNotifier<bool> collapsed = ValueNotifier(false);

  Future<void> load() async => collapsed.value = (await _storage.read(key: _key)) == 'true';

  Future<void> toggle() {
    collapsed.value = !collapsed.value;
    return _storage.write(key: _key, value: '${collapsed.value}');
  }
}

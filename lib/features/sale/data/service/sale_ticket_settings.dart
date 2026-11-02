import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Préférence « imprimer le ticket après chaque vente », conservée d'un lancement à l'autre.
class SaleTicketSettings {
  const SaleTicketSettings(this._storage);

  final FlutterSecureStorage _storage;

  static const _key = 'sale_print_ticket';

  Future<bool> printAfterSale() async => (await _storage.read(key: _key)) == 'true';

  Future<void> setPrintAfterSale(bool value) => _storage.write(key: _key, value: '$value');
}

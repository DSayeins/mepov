import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorageService {
  const TokenStorageService(this._storage);

  final FlutterSecureStorage _storage;

  static const _key = 'auth_token';

  Future<void> save(String token) => _storage.write(key: _key, value: token);

  Future<String?> get() => _storage.read(key: _key);

  Future<void> delete() => _storage.delete(key: _key);

  Future<bool> exists() async => (await get()) != null;
}

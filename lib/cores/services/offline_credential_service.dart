import 'package:bcrypt/bcrypt.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class OfflineCredentialService {
  const OfflineCredentialService(this._storage);

  final FlutterSecureStorage _storage;

  static const _keyEmail = 'offline_email';
  static const _keyHash  = 'offline_password_hash';
  static const _keyToken = 'offline_token';

  Future<void> saveCredentials(String email, String password) async {
    final hash = BCrypt.hashpw(password, BCrypt.gensalt());
    await _storage.write(key: _keyEmail, value: email);
    await _storage.write(key: _keyHash,  value: hash);
  }

  Future<bool> validate(String email, String password) async {
    final storedEmail = await _storage.read(key: _keyEmail);
    final storedHash  = await _storage.read(key: _keyHash);
    if (storedEmail == null || storedHash == null) return false;
    if (storedEmail != email) return false;
    return BCrypt.checkpw(password, storedHash);
  }

  Future<void> saveToken(String token) =>
      _storage.write(key: _keyToken, value: token);

  Future<String?> getToken() => _storage.read(key: _keyToken);
}

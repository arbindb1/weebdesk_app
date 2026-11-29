import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps the Sanctum bearer token in the platform keystore/keychain.
class TokenStore {
  static const String _key = 'auth_token';
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  Future<String?> read() => _storage.read(key: _key);

  Future<void> write(String token) => _storage.write(key: _key, value: token);

  Future<void> delete() => _storage.delete(key: _key);
}

final tokenStoreProvider = Provider<TokenStore>((ref) => TokenStore());

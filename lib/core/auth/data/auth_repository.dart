import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../network/dio_client.dart';
import '../../network/json.dart';
import '../../network/token_store.dart';
import '../../storage/hive_boxes.dart';
import '../domain/auth_user.dart';

/// Sanctum auth. The token goes to secure storage; the non-secret profile is
/// cached in Hive so the signed-in state is available offline.
class AuthRepository {
  AuthRepository(this._dio, this._tokens);

  static const String _userKey = 'auth_user';

  final Dio _dio;
  final TokenStore _tokens;

  Box<String> get _box => Hive.box<String>(HiveBoxes.identity);

  AuthUser? cachedUser() {
    final raw = _box.get(_userKey);
    return raw == null ? null : AuthUser.fromJson(jsonDecode(raw) as Json);
  }

  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) {
    return _authenticate('/api/v1/auth/register', {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': passwordConfirmation,
    });
  }

  Future<AuthUser> login({required String email, required String password}) {
    return _authenticate('/api/v1/auth/login', {
      'email': email,
      'password': password,
    });
  }

  /// Signs out locally even when the server can't be reached.
  Future<void> logout() async {
    try {
      await _dio.post<void>('/api/v1/auth/logout');
    } on DioException {
      // The local token is dropped below regardless.
    }
    await _tokens.delete();
    await clearUser();
  }

  Future<void> clearUser() => _box.delete(_userKey);

  Future<AuthUser> _authenticate(String path, Json body) async {
    final response = await _dio.post<Json>(path, data: body);
    // Auth responses are unwrapped: {user, token}.
    final user = AuthUser.fromJson(response.data!['user'] as Json);
    await _tokens.write(response.data!['token'] as String);
    await _box.put(_userKey, jsonEncode(user.toJson()));
    return user;
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.watch(dioClientProvider),
    ref.watch(tokenStoreProvider),
  );
});

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../storage/guest_identity_service.dart';

const _authTokenKey = 'auth_token';

final guestIdentityServiceProvider = Provider<GuestIdentityService>((ref) {
  return GuestIdentityService();
});

final dioClientProvider = Provider<Dio>((ref) {
  final guestIdentity = ref.watch(guestIdentityServiceProvider);
  const secureStorage = FlutterSecureStorage();

  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.anirank.app',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await secureStorage.read(key: _authTokenKey);
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        options.headers['X-Guest-UUID'] = guestIdentity.getOrCreateGuestUuid();
        handler.next(options);
      },
    ),
  );

  return dio;
});

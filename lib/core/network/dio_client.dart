import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/guest_identity_service.dart';
import 'token_store.dart';

/// Override with `--dart-define=API_BASE_URL=http://10.0.2.2:8000`.
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://qc7sxwaclnodsjem8hloroxi.130.210.9.192.sslip.io',
);

final guestIdentityServiceProvider = Provider<GuestIdentityService>((ref) {
  return GuestIdentityService();
});

/// Bumped whenever the server rejects the current session.
final sessionExpiryProvider = StateProvider<int>((ref) => 0);

/// Test seam: swaps the transport while keeping the real interceptors.
final httpClientAdapterProvider = Provider<HttpClientAdapter?>((ref) => null);

final dioClientProvider = Provider<Dio>((ref) {
  final guestIdentity = ref.watch(guestIdentityServiceProvider);
  final tokenStore = ref.watch(tokenStoreProvider);
  final adapter = ref.watch(httpClientAdapterProvider);

  final dio = Dio(
    BaseOptions(
      baseUrl: apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {Headers.acceptHeader: Headers.jsonContentType},
    ),
  );
  if (adapter != null) dio.httpClientAdapter = adapter;

  Future<String?> readToken() async {
    try {
      return await tokenStore.read();
    } catch (_) {
      // An unreadable keystore must not block guest requests.
      return null;
    }
  }

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await readToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        options.headers['X-Guest-UUID'] = guestIdentity.getOrCreateGuestUuid();
        handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          final token = await readToken();
          final sent = error.requestOptions.headers['Authorization'];
          // Ignore late 401s from a token that has since been replaced.
          if (sent == (token == null ? null : 'Bearer $token')) {
            await tokenStore.delete();
            ref.read(sessionExpiryProvider.notifier).state++;
          }
        }
        handler.next(error);
      },
    ),
  );

  return dio;
});

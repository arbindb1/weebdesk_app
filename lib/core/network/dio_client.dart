import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/guest_identity_service.dart';
import 'token_store.dart';

/// Override with `--dart-define=API_BASE_URL=http://10.0.2.2:8000`.
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://qc7sxwaclnodsjem8hloroxi.130.210.9.192.sslip.io',
);

/// Laravel Reverb (Pusher protocol) settings. Only the PUBLIC app key belongs
/// here; the app secret must never ship in the client.
///
/// Local: `--dart-define=REVERB_HOST=10.0.2.2 --dart-define=REVERB_PORT=8080
/// --dart-define=REVERB_SCHEME=http --dart-define=REVERB_APP_KEY=...`
/// Prod: `--dart-define=REVERB_HOST=ws.yourdomain.com
/// --dart-define=REVERB_APP_KEY=...` (443 / https by default).
const String _reverbHostDefine = String.fromEnvironment('REVERB_HOST');
const String _reverbPortDefine = String.fromEnvironment('REVERB_PORT');
const String _reverbSchemeDefine = String.fromEnvironment('REVERB_SCHEME');
const String reverbAppKey = String.fromEnvironment('REVERB_APP_KEY');

final Uri _apiUri = Uri.parse(apiBaseUrl);

/// `http` -> `ws`, `https` -> `wss`; defaults from the API scheme.
final String reverbScheme = switch ((_reverbSchemeDefine.isEmpty
        ? _apiUri.scheme
        : _reverbSchemeDefine)
    .toLowerCase()) {
  'http' || 'ws' => 'ws',
  _ => 'wss',
};

final String reverbHost = _reverbHostDefine.isEmpty
    ? _apiUri.host
    : _reverbHostDefine;

final int reverbPort =
    int.tryParse(_reverbPortDefine) ?? (reverbScheme == 'wss' ? 443 : 8080);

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

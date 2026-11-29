import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/core/auth/application/auth_controller.dart';
import 'package:weebdesk_app/core/network/dio_client.dart';

import '../../test_utils/fake_api.dart';
import '../../test_utils/hive_test_setup.dart';

void main() {
  late FakeApi api;
  late ProviderContainer container;

  setUp(() async {
    await initTestHive();
    api = FakeApi();
    container = ProviderContainer(overrides: api.overrides);
  });
  tearDown(() async {
    container.dispose();
    await tearDownTestHive();
  });

  AuthController auth() => container.read(authControllerProvider.notifier);
  AuthState state() => container.read(authControllerProvider);
  Dio dio() => container.read(dioClientProvider);

  Future<void> login() =>
      auth().login(email: 'o@example.com', password: 'password123');

  test('guests send X-Guest-UUID and no Authorization header', () async {
    await dio().get<void>('/api/v1/tier-lists');

    final headers = api.requests.single.headers;
    expect(headers['X-Guest-UUID'], isNotEmpty);
    expect(headers.containsKey('Authorization'), isFalse);
  });

  test('login stores the token and attaches it with the guest id', () async {
    await login();
    await dio().get<void>('/api/v1/tier-lists');

    expect(api.tokens.token, 'secret-token');
    expect(state().username, 'otaku99');
    final headers = api.requests.last.headers;
    expect(headers['Authorization'], 'Bearer secret-token');
    expect(headers['X-Guest-UUID'], isNotEmpty);
  });

  test('register sends the password confirmation', () async {
    await auth().register(
      name: 'otaku99',
      email: 'o@example.com',
      password: 'password123',
      passwordConfirmation: 'password123',
    );

    final sent = api.request('POST /api/v1/auth/register').data as Map;
    expect(sent['password_confirmation'], 'password123');
    expect(state().isAuthenticated, isTrue);
  });

  test('the signed-in user survives a restart', () async {
    await login();
    final restarted = ProviderContainer(overrides: api.overrides);
    addTearDown(restarted.dispose);

    expect(restarted.read(authControllerProvider).username, 'otaku99');
  });

  test('logout calls the API and clears the session', () async {
    await login();
    await auth().logout();

    final sent = api.request('POST /api/v1/auth/logout');
    expect(sent.headers['Authorization'], 'Bearer secret-token');
    expect(api.tokens.token, isNull);
    expect(state().isAuthenticated, isFalse);
  });

  test('logout still signs out locally when the server fails', () async {
    await login();
    api.failures['POST /api/v1/auth/logout'] = 500;
    await auth().logout();

    expect(api.tokens.token, isNull);
    expect(state().isAuthenticated, isFalse);
  });

  test('a failed login leaves the guest signed out', () async {
    api.failures['POST /api/v1/auth/login'] = 422;

    await expectLater(login(), throwsA(isA<DioException>()));
    expect(state().isAuthenticated, isFalse);
    expect(api.tokens.token, isNull);
  });

  test('a rejected token ends the session', () async {
    await login();
    api.failures['GET /api/v1/tier-lists'] = 401;

    await expectLater(
      dio().get<void>('/api/v1/tier-lists'),
      throwsA(isA<DioException>()),
    );
    await Future<void>.delayed(Duration.zero);

    expect(api.tokens.token, isNull);
    expect(state().isAuthenticated, isFalse);
  });
}

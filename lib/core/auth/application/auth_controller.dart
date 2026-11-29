import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../network/dio_client.dart';
import '../data/auth_repository.dart';
import '../domain/auth_user.dart';

class AuthState {
  const AuthState({this.user});

  final AuthUser? user;

  String? get username => user?.name;

  bool get isAuthenticated => user != null;
}

class AuthController extends Notifier<AuthState> {
  AuthRepository get _repository => ref.read(authRepositoryProvider);

  @override
  AuthState build() {
    ref.listen(sessionExpiryProvider, (_, _) async {
      state = const AuthState();
      await _repository.clearUser();
    });
    return AuthState(user: _repository.cachedUser());
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final user = await _repository.register(
      name: name,
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
    state = AuthState(user: user);
  }

  Future<void> login({required String email, required String password}) async {
    final user = await _repository.login(email: email, password: password);
    state = AuthState(user: user);
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AuthState();
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

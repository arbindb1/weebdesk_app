import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';

class AuthState {
  const AuthState({this.username});

  final String? username;

  bool get isAuthenticated => username != null && username!.trim().isNotEmpty;

  AuthState copyWith({String? username}) {
    return AuthState(username: username ?? this.username);
  }
}

class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() {
    return AuthState(username: ref.read(authRepositoryProvider).getUsername());
  }

  Future<void> signIn(String username) async {
    await ref.read(authRepositoryProvider).saveUsername(username);
    state = AuthState(username: username);
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).clearUsername();
    state = const AuthState();
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

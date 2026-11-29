import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../storage/hive_boxes.dart';

/// Persists the lightweight "sign-in" username used to gate Community
/// actions. There is no backend yet, so signing in just records a display
/// name against the existing guest identity.
class AuthRepository {
  static const String _usernameKey = 'username';

  String? getUsername() {
    final box = Hive.box<String>(HiveBoxes.identity);
    return box.get(_usernameKey);
  }

  Future<void> saveUsername(String username) async {
    final box = Hive.box<String>(HiveBoxes.identity);
    await box.put(_usernameKey, username);
  }

  Future<void> clearUsername() async {
    final box = Hive.box<String>(HiveBoxes.identity);
    await box.delete(_usernameKey);
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

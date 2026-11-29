import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/application/auth_controller.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/arcade_state/arcade_state.dart';
import '../domain/passport_stats.dart';

class PassportRepository {
  PassportRepository(this._ref);

  final Ref _ref;

  PassportStats buildStats(ArcadeState arcade, AuthState auth) {
    final guestUuid = _ref
        .read(guestIdentityServiceProvider)
        .getOrCreateGuestUuid();
    final daily = arcade.dailyDrop;

    return PassportStats(
      displayName: auth.username ?? 'Guest',
      guestCode: guestUuid.substring(0, 8).toUpperCase(),
      currentStreak: daily.streak,
      bestStreak: daily.bestStreak,
      rankTitle: rankFor(daily.bestStreak),
      malClashHighScore: arcade.malClash.highScore,
      arenaChampion: _humanize(arcade.arena.championId),
      redFlagArchetype: _humanize(arcade.redFlag.archetypeId),
      stamps: arcade.stamps,
      unlocked: arcade.passport.unlocked,
    );
  }

  static String rankFor(int streak) {
    if (streak >= 30) return 'Otaku Legend';
    if (streak >= 14) return 'Arc Veteran';
    if (streak >= 7) return 'Binge Warrior';
    if (streak >= 1) return 'Fresh Recruit';
    return 'Newcomer';
  }

  /// `toxic-yandere` -> `Toxic Yandere`.
  static String? _humanize(String? id) {
    if (id == null || id.trim().isEmpty) return null;
    return id
        .split(RegExp(r'[-_\s]+'))
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }
}

final passportRepositoryProvider = Provider<PassportRepository>((ref) {
  return PassportRepository(ref);
});

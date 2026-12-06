import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/application/auth_controller.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/arcade_state/arcade_state.dart';
import '../../../core/storage/arcade_state/arcade_state_repository.dart';
import '../../arcade/domain/arcade_mode.dart';
import '../domain/character_matcher.dart';
import '../domain/passport_stats.dart';

class PassportRepository {
  PassportRepository(this._ref);

  final Ref _ref;

  PassportStats buildStats(ArcadeState arcade, AuthState auth) {
    final guestUuid = _ref
        .read(guestIdentityServiceProvider)
        .getOrCreateGuestUuid();
    final signals = _signals(arcade, _ref.read(arcadeStateRepositoryProvider));
    final perks = CharacterMatcher.perks(signals);
    final bestStreak = signals.bestStreak;

    return PassportStats(
      displayName: auth.username ?? 'Guest',
      guestCode: guestUuid.substring(0, 8).toUpperCase(),
      currentStreak: arcade.dailyDrop.streak,
      bestStreak: bestStreak,
      rankTitle: rankFor(bestStreak),
      stampedModes: signals.stampedModes,
      perks: perks,
      twin: CharacterMatcher.match(perks),
      grade: CharacterMatcher.grade(
        stamps: signals.stampedModes.length,
        bestStreak: bestStreak,
      ),
    );
  }

  static PlaystyleSignals _signals(
    ArcadeState arcade,
    ArcadeStateRepository store,
  ) {
    final poster = arcade.bonus('posterSnipe');
    final blitz = arcade.bonus('animeBlitz');
    final wyr = arcade.bonus('wouldYouRather');
    final blind = arcade.bonus('blindRank');
    final redFlagPercent = store.latestRedFlagPercent;

    final stamped = <ArcadeMode>{
      if (poster.plays > 0) ArcadeMode.posterSnipe,
      if (store.auctionWins + store.allInCount > 0) ArcadeMode.squadBuilder,
      if (store.unhingedCount + store.basedCount > 0) ArcadeMode.keepBenchCut,
      if (wyr.plays > 0) ArcadeMode.wouldYouRather,
      if (blitz.plays > 0) ArcadeMode.animeBlitz,
      if (redFlagPercent != null || arcade.redFlag.archetypeId != null)
        ArcadeMode.redFlagScanner,
      if (blind.plays > 0 || store.blindRankPlays > 0) ArcadeMode.blindRank,
    };

    final round = arcade.posterSnipe;
    final best = [
      arcade.dailyDrop.bestStreak,
      for (final b in arcade.bonusModes.values) b.bestStreak,
    ].fold<int>(0, math.max);

    return PlaystyleSignals(
      stampedModes: stamped,
      bestStreak: best,
      posterPlays: poster.plays,
      posterBestStreak: poster.bestStreak,
      posterWinGuesses: round.status == DailyDropStatus.won
          ? round.guesses.length
          : null,
      blitzHighScore: blitz.highScore,
      blitzBestStreak: blitz.bestStreak,
      redFlagPercent: redFlagPercent,
      wyrPlays: wyr.plays,
      unhinged: store.unhingedCount,
      based: store.basedCount,
      auctionWins: store.auctionWins,
      allIn: store.allInCount,
      blindPlays: math.max(blind.plays, store.blindRankPlays),
      blindBoldLocks: store.blindRankBoldLocks,
    );
  }

  static String rankFor(int streak) {
    if (streak >= 30) return 'Otaku Legend';
    if (streak >= 14) return 'Arc Veteran';
    if (streak >= 7) return 'Binge Warrior';
    if (streak >= 1) return 'Fresh Recruit';
    return 'Newcomer';
  }
}

final passportRepositoryProvider = Provider<PassportRepository>((ref) {
  return PassportRepository(ref);
});

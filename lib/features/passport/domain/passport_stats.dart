import '../../arcade/domain/arcade_mode.dart';
import 'character_matcher.dart';

/// Everything the Anime Guild License shows. Pure data.
class PassportStats {
  const PassportStats({
    required this.displayName,
    required this.guestCode,
    required this.currentStreak,
    required this.bestStreak,
    required this.rankTitle,
    required this.stampedModes,
    required this.perks,
    required this.twin,
    required this.grade,
  });

  final String displayName;
  final String guestCode;
  final int currentStreak;
  final int bestStreak;
  final String rankTitle;

  /// Core 7 modes the player has played.
  final Set<ArcadeMode> stampedModes;
  final PerkScores perks;
  final AnimeTwin twin;
  final GuildGrade grade;

  int get stampCount => stampedModes.length;
  int get stampTotal => ArcadeMode.core.length;

  /// True once enough modes are played to reveal the anime twin.
  bool get revealed => stampCount >= CharacterMatcher.revealThreshold;
  int get modesToReveal => CharacterMatcher.revealThreshold - stampCount;

  /// First unplayed core mode, or null when all are stamped.
  ArcadeMode? get nextUnstamped {
    for (final mode in ArcadeMode.core) {
      if (!stampedModes.contains(mode)) return mode;
    }
    return null;
  }
}

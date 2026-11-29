import '../../../core/storage/arcade_state/arcade_state.dart';

/// Everything the Otaku Passport card shows. Pure data.
class PassportStats {
  const PassportStats({
    required this.displayName,
    required this.guestCode,
    required this.currentStreak,
    required this.bestStreak,
    required this.rankTitle,
    required this.malClashHighScore,
    required this.stamps,
    required this.unlocked,
    this.arenaChampion,
    this.redFlagArchetype,
  });

  final String displayName;
  final String guestCode;
  final int currentStreak;
  final int bestStreak;
  final String rankTitle;
  final int malClashHighScore;
  final String? arenaChampion;
  final String? redFlagArchetype;
  final Set<PassportStamp> stamps;
  final bool unlocked;

  int get stampCount => stamps.length;
  int get stampTotal => PassportStamp.values.length;
}

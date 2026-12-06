import 'dart:math' as math;
import 'dart:ui' show Color;

import '../../arcade/domain/arcade_mode.dart';

/// Raw playstyle counters read from `ArcadeStateRepository` + `ArcadeState`.
/// Pure data so the matcher is testable without Hive.
class PlaystyleSignals {
  const PlaystyleSignals({
    this.stampedModes = const {},
    this.bestStreak = 0,
    this.posterPlays = 0,
    this.posterBestStreak = 0,
    this.posterWinGuesses,
    this.blitzHighScore = 0,
    this.blitzBestStreak = 0,
    this.redFlagPercent,
    this.wyrPlays = 0,
    this.unhinged = 0,
    this.based = 0,
    this.auctionWins = 0,
    this.allIn = 0,
    this.blindPlays = 0,
    this.blindBoldLocks = 0,
  });

  final Set<ArcadeMode> stampedModes;

  /// Best run/daily streak across every mode.
  final int bestStreak;
  final int posterPlays;
  final int posterBestStreak;

  /// Guesses used in today's won Poster Snipe round; null if not won today.
  final int? posterWinGuesses;
  final int blitzHighScore;
  final int blitzBestStreak;
  final int? redFlagPercent;

  /// Stand-in for minority picks: WYR keeps no per-vote record on device.
  final int wyrPlays;
  final int unhinged;
  final int based;
  final int auctionWins;
  final int allIn;
  final int blindPlays;
  final int blindBoldLocks;
}

/// Four normalized perk scores, each `0..100`.
class PerkScores {
  const PerkScores({
    required this.iq,
    required this.chaos,
    required this.greed,
    required this.heart,
  });

  final int iq;
  final int chaos;
  final int greed;
  final int heart;

  List<int> get values => [iq, chaos, greed, heart];
}

enum GuildGrade {
  grade4('GRADE 4'),
  grade2('GRADE 2'),
  grade1('GRADE 1'),
  special('SPECIAL GRADE');

  const GuildGrade(this.label);

  final String label;
}

class AnimeTwin {
  const AnimeTwin({
    required this.name,
    required this.title,
    required this.imageUrl,
    required this.roast,
    required this.accent,
    required this.profile,
  });

  final String name;
  final String title;
  final String imageUrl;
  final String roast;
  final Color accent;

  /// Ideal (iq, chaos, greed, heart) this character is matched against.
  final List<int> profile;
}

abstract final class CharacterMatcher {
  /// Roster modes needed before the twin is revealed.
  static const int revealThreshold = 3;

  static const List<AnimeTwin> twins = [
    AnimeTwin(
      name: 'Gojo Satoru',
      title: 'The Strongest',
      imageUrl: 'https://cdn.myanimelist.net/images/characters/15/422168.jpg',
      roast: 'Plays everything with the blindfold on and still wins. Insufferable.',
      accent: Color(0xFF74CBFF),
      profile: [90, 55, 55, 75],
    ),
    AnimeTwin(
      name: 'Lelouch vi Britannia',
      title: 'The Mastermind',
      imageUrl: 'https://cdn.myanimelist.net/images/characters/6/122643.jpg',
      roast: 'Treats a quiz like a coup. Has a plan, a cape, and zero chill.',
      accent: Color(0xFFB09BFF),
      profile: [95, 40, 80, 20],
    ),
    AnimeTwin(
      name: 'Ryomen Sukuna',
      title: 'King of Curses',
      imageUrl: 'https://cdn.myanimelist.net/images/characters/6/467646.jpg',
      roast: 'Bids everything, trusts no one, and calls it "a light stretch".',
      accent: Color(0xFFFF7FA0),
      profile: [60, 90, 95, 5],
    ),
    AnimeTwin(
      name: 'Frieren',
      title: 'The Slow Burner',
      imageUrl: 'https://cdn.myanimelist.net/images/characters/7/537275.jpg',
      roast: 'Calm, calculated, and 1000 years early to everything. Snacks first.',
      accent: Color(0xFF86DDA8),
      profile: [85, 10, 15, 60],
    ),
    AnimeTwin(
      name: 'Monkey D. Luffy',
      title: 'Future Pirate King',
      imageUrl: 'https://cdn.myanimelist.net/images/characters/9/310307.jpg',
      roast: 'Answers on pure vibes and meat. Somehow still on the leaderboard.',
      accent: Color(0xFFFF9E66),
      profile: [15, 85, 40, 95],
    ),
    AnimeTwin(
      name: 'Denji',
      title: 'Chainsaw Gremlin',
      imageUrl: 'https://cdn.myanimelist.net/images/characters/3/492233.jpg',
      roast: 'Goes all-in for a sandwich and a hug. No regrets, big regrets.',
      accent: Color(0xFFFFD25C),
      profile: [10, 70, 90, 45],
    ),
    AnimeTwin(
      name: 'Kakashi Hatake',
      title: 'Copy Ninja',
      imageUrl: 'https://cdn.myanimelist.net/images/characters/7/284129.jpg',
      roast: 'Reads the book, skips the lore, and is late to your streak.',
      accent: Color(0xFF8DB8FF),
      profile: [85, 20, 35, 80],
    ),
    AnimeTwin(
      name: 'Roronoa Zoro',
      title: 'Lost Swordsman',
      imageUrl: 'https://cdn.myanimelist.net/images/characters/3/100534.jpg',
      roast: 'Loyal to the grind, lost in the menu. Took the wrong mode. Again.',
      accent: Color(0xFFCDEA72),
      profile: [35, 30, 60, 70],
    ),
  ];

  static PerkScores perks(PlaystyleSignals s) {
    int clamp(num v) => v.round().clamp(0, 100);
    // Average only the components the player has actually produced, so an
    // unplayed mode does not drag a perk down.
    int avg(List<num?> parts) {
      final used = parts.whereType<num>().toList();
      if (used.isEmpty) return 0;
      return clamp(used.reduce((a, b) => a + b) / used.length);
    }

    final posterIq = s.posterPlays == 0
        ? null
        : math.min(
            100,
            s.posterBestStreak * 15 +
                (s.posterWinGuesses == null
                    ? 0
                    : math.max(0, 6 - s.posterWinGuesses!) * 10) +
                20,
          );
    final blitzIq = s.blitzHighScore == 0 && s.blitzBestStreak == 0
        ? null
        : (math.min(100, s.blitzHighScore * 5) +
                  math.min(100, s.blitzBestStreak * 15)) /
              2;

    final kbcPlayed = s.unhinged + s.based > 0;
    final chaos = avg([
      s.redFlagPercent,
      s.wyrPlays == 0 ? null : math.min(100, s.wyrPlays * 8),
      kbcPlayed ? math.min(100, s.unhinged * 20) : null,
    ]);

    final auctionPlayed = s.auctionWins + s.allIn > 0;
    final greed = avg([
      auctionPlayed ? math.min(100, s.auctionWins * 20 + s.allIn * 15) : null,
      s.blindPlays == 0 ? null : 100 * s.blindBoldLocks / s.blindPlays,
    ]);

    final stampPct = 100 * s.stampedModes.length / ArcadeMode.core.length;
    final heart = clamp(
      stampPct * 0.4 +
          math.min(100, s.bestStreak * 10) * 0.3 +
          math.min(100, s.based * 20) * 0.3,
    );

    return PerkScores(
      iq: avg([posterIq, blitzIq]),
      chaos: chaos,
      greed: greed,
      heart: heart,
    );
  }

  /// Nearest character profile by Euclidean distance; ties go to roster order.
  static AnimeTwin match(PerkScores p) {
    final v = p.values;
    var best = twins.first;
    var bestDist = double.infinity;
    for (final twin in twins) {
      var sum = 0.0;
      for (var i = 0; i < 4; i++) {
        final d = (v[i] - twin.profile[i]).toDouble();
        sum += d * d;
      }
      if (sum < bestDist) {
        bestDist = sum;
        best = twin;
      }
    }
    return best;
  }

  static GuildGrade grade({required int stamps, required int bestStreak}) {
    if (stamps >= 7 && bestStreak >= 7) return GuildGrade.special;
    if (stamps >= 5 && bestStreak >= 4) return GuildGrade.grade1;
    if (stamps >= 3 && bestStreak >= 2) return GuildGrade.grade2;
    return GuildGrade.grade4;
  }
}

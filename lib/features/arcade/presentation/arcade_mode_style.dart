import 'package:flutter/material.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/storage/arcade_state/arcade_state.dart';
import '../domain/arcade_mode.dart';

/// Per-mode accent, copy, and passport mapping.
extension ArcadeModeStyle on ArcadeMode {
  Color accent(ArcadeTokens t) => switch (this) {
    ArcadeMode.dailyDrop => t.dailyDrop,
    ArcadeMode.malClash => t.malClash,
    ArcadeMode.arena1v1 => t.arena,
    ArcadeMode.redFlagScanner => t.redFlag,
    ArcadeMode.tierList => t.tierList,
    ArcadeMode.blindRank => t.blindRank,
    ArcadeMode.chronoDrop => t.chronoDrop,
    ArcadeMode.posterSnipe => t.posterSnipe,
    ArcadeMode.aniGrid => t.aniGrid,
    ArcadeMode.characterWordle => t.characterWordle,
    ArcadeMode.connections => t.connections,
    ArcadeMode.emojiPlot => t.emojiPlot,
    ArcadeMode.realOrFake => t.tierList,
    ArcadeMode.squadBuilder => t.arena,
    ArcadeMode.keepBenchCut => t.chronoDrop,
    ArcadeMode.wouldYouRather => t.redFlag,
    ArcadeMode.animeBlitz => t.posterSnipe,
    ArcadeMode.animeImposter => t.tierList,
    ArcadeMode.guildGatekeeper => t.connections,
    ArcadeMode.truckKunSurvival => t.arena,
    ArcadeMode.animeGuessWho => t.malClash,
    ArcadeMode.passTheBomb => t.connections,
    ArcadeMode.foreheadCharades => t.emojiPlot,
    ArcadeMode.weebFeud => t.aniGrid,
  };

  IconData get icon => switch (this) {
    ArcadeMode.dailyDrop => Icons.music_note_rounded,
    ArcadeMode.malClash => Icons.swap_vert_rounded,
    ArcadeMode.arena1v1 => Icons.emoji_events_rounded,
    ArcadeMode.redFlagScanner => Icons.flag_rounded,
    ArcadeMode.tierList => Icons.leaderboard_rounded,
    ArcadeMode.blindRank => Icons.visibility_off_rounded,
    ArcadeMode.chronoDrop => Icons.timeline_rounded,
    ArcadeMode.posterSnipe => Icons.image_search_rounded,
    ArcadeMode.aniGrid => Icons.grid_on_rounded,
    ArcadeMode.characterWordle => Icons.person_search_rounded,
    ArcadeMode.connections => Icons.hub_rounded,
    ArcadeMode.emojiPlot => Icons.emoji_emotions_rounded,
    ArcadeMode.realOrFake => Icons.quiz_rounded,
    ArcadeMode.squadBuilder => Icons.groups_rounded,
    ArcadeMode.keepBenchCut => Icons.content_cut_rounded,
    ArcadeMode.wouldYouRather => Icons.call_split_rounded,
    ArcadeMode.animeBlitz => Icons.bolt_rounded,
    ArcadeMode.animeImposter => Icons.groups_rounded,
    ArcadeMode.guildGatekeeper => Icons.badge_rounded,
    ArcadeMode.truckKunSurvival => Icons.local_shipping_rounded,
    ArcadeMode.animeGuessWho => Icons.help_center_rounded,
    ArcadeMode.passTheBomb => Icons.whatshot_rounded,
    ArcadeMode.foreheadCharades => Icons.theater_comedy_rounded,
    ArcadeMode.weebFeud => Icons.poll_rounded,
  };

  String get tagline => switch (this) {
    ArcadeMode.dailyDrop => 'Name the opening in 1s, 2s, 4s.',
    ArcadeMode.malClash => 'Higher or lower on MAL score.',
    ArcadeMode.arena1v1 => 'Bracket your faves down to one.',
    ArcadeMode.redFlagScanner => 'Get your anime red flags diagnosed.',
    ArcadeMode.tierList => 'Rank the season, S to F.',
    ArcadeMode.blindRank => 'Lock a top 5 before you see what is next.',
    ArcadeMode.chronoDrop => 'Drop anime onto the timeline in order.',
    ArcadeMode.posterSnipe => 'Name the anime from a blurred poster.',
    ArcadeMode.aniGrid => 'Fill a 3x3 grid. Rarer picks score more.',
    ArcadeMode.characterWordle => 'Find the mystery character in 6 guesses.',
    ArcadeMode.connections => 'Sort 16 anime into 4 secret groups.',
    ArcadeMode.emojiPlot => 'Name the anime from its emoji plot.',
    ArcadeMode.realOrFake => 'Real light novel title, or made up?',
    ArcadeMode.squadBuilder => r'Draft a squad of five on a $15 budget.',
    ArcadeMode.keepBenchCut => 'Three characters. One has to go.',
    ArcadeMode.wouldYouRather => 'Pick a side. See where the world stands.',
    ArcadeMode.animeBlitz =>
      'Quotes and OPs. Ten seconds each. One miss ends it.',
    ArcadeMode.animeImposter => 'Find the player who never watched the show.',
    ArcadeMode.guildGatekeeper => 'Judge adventurers at the guild gate.',
    ArcadeMode.truckKunSurvival => 'Push your luck through five floors.',
    ArcadeMode.animeGuessWho => 'Eliminate the board. Guess their character.',
    ArcadeMode.passTheBomb => 'Answer fast, pass it on. Do not get caught.',
    ArcadeMode.foreheadCharades => 'Friends act it out. You guess.',
    ArcadeMode.weebFeud => 'Survey says! Two teams, one board.',
  };

  String? get route => switch (this) {
    ArcadeMode.dailyDrop => '/arcade/daily-drop',
    ArcadeMode.malClash => '/arcade/mal-clash',
    ArcadeMode.redFlagScanner => '/arcade/red-flag-scanner',
    ArcadeMode.tierList => '/arcade/tier-list',
    ArcadeMode.arena1v1 => '/arcade/arena',
    ArcadeMode.blindRank => '/arcade/blind-rank',
    ArcadeMode.chronoDrop => '/arcade/chrono-drop',
    ArcadeMode.posterSnipe => '/arcade/poster-snipe',
    ArcadeMode.aniGrid => '/arcade/anigrid',
    ArcadeMode.characterWordle => '/arcade/character-wordle',
    ArcadeMode.connections => '/arcade/connections',
    ArcadeMode.emojiPlot => '/arcade/emoji-plot',
    ArcadeMode.realOrFake => '/arcade/real-or-fake',
    ArcadeMode.squadBuilder => '/arcade/squad-builder',
    ArcadeMode.keepBenchCut => '/arcade/keep-bench-cut',
    ArcadeMode.wouldYouRather => '/arcade/would-you-rather',
    ArcadeMode.animeBlitz => '/arcade/blitz',
    ArcadeMode.animeImposter => '/arcade/imposter',
    ArcadeMode.guildGatekeeper => '/arcade/gatekeeper',
    ArcadeMode.truckKunSurvival => '/arcade/truck-kun',
    ArcadeMode.animeGuessWho => '/arcade/guess-who',
    ArcadeMode.passTheBomb => '/arcade/pass-the-bomb',
    ArcadeMode.foreheadCharades => '/arcade/forehead-charades',
    ArcadeMode.weebFeud => '/arcade/weeb-feud',
  };

  PassportStamp? get stamp => switch (this) {
    ArcadeMode.posterSnipe => PassportStamp.posterSnipe,
    ArcadeMode.redFlagScanner => PassportStamp.redFlag,
    ArcadeMode.blindRank => PassportStamp.blindRank,
    ArcadeMode.animeBlitz => PassportStamp.animeBlitz,
    ArcadeMode.wouldYouRather => PassportStamp.wouldYouRather,
    _ => null,
  };
}

extension PassportStampMode on PassportStamp {
  ArcadeMode get mode => switch (this) {
    PassportStamp.posterSnipe => ArcadeMode.posterSnipe,
    PassportStamp.redFlag => ArcadeMode.redFlagScanner,
    PassportStamp.blindRank => ArcadeMode.blindRank,
    PassportStamp.animeBlitz => ArcadeMode.animeBlitz,
    PassportStamp.wouldYouRather => ArcadeMode.wouldYouRather,
  };
}

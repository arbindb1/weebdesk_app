enum ArcadeMode {
  // Retired from the Home Hub, router and Passport; code kept on disk.
  dailyDrop(label: 'Daily Drop', isAvailable: false),
  malClash(label: 'MAL Clash', isAvailable: false),
  arena1v1(label: '1v1 Arena', isAvailable: false),
  tierList(label: 'Tier List', isAvailable: false),
  chronoDrop(label: 'ChronoDrop', isAvailable: false),
  aniGrid(label: 'AniGrid', isAvailable: false),
  characterWordle(label: 'Character Wordle', isAvailable: false),
  connections(label: 'AniConnections', isAvailable: false),
  emojiPlot(label: 'Emoji Plot', isAvailable: false),
  realOrFake(label: 'Real or Fake', isAvailable: false),

  // Core 7.
  /// Today's round is `ArcadeState.posterSnipe`, its streak a `bonusModes`
  /// entry.
  posterSnipe(label: 'Poster Snipe', isAvailable: true),

  /// A sandbox draft; nothing is persisted.
  squadBuilder(label: 'Squad Auction', isAvailable: true),

  /// Votes go to the API; nothing is persisted.
  keepBenchCut(label: 'Keep Bench Cut', isAvailable: true),

  /// Votes go to the API; nothing is persisted.
  wouldYouRather(label: 'Would You Rather', isAvailable: true),

  /// Best run streak is its `bonusModes` high score.
  animeBlitz(label: '4-Button Blitz', isAvailable: true),
  redFlagScanner(label: 'Red Flag Scanner', isAvailable: true),

  /// Progress lives in `ArcadeState.bonusModes[name]`.
  blindRank(label: 'Blind Rank 5', isAvailable: true);

  const ArcadeMode({required this.label, required this.isAvailable});

  final String label;

  /// False for retired modes: their code stays on disk but is unreachable.
  final bool isAvailable;

  /// The Core 7 roster in Home Hub order. The first is the daily hero.
  static const List<ArcadeMode> core = [
    posterSnipe,
    squadBuilder,
    keepBenchCut,
    wouldYouRather,
    animeBlitz,
    redFlagScanner,
    blindRank,
  ];
}

enum ArcadeMode {
  dailyDrop(label: 'Daily Drop', isAvailable: true),
  malClash(label: 'MAL Clash', isAvailable: true),
  arena1v1(label: '1v1 Arena', isAvailable: true),
  redFlagScanner(label: 'Red Flag Scanner', isAvailable: true),
  tierList(label: 'Tier List', isAvailable: true),

  /// Post-v1 mode: progress lives in `ArcadeState.bonusModes[name]`.
  blindRank(label: 'Blind Rank 5', isAvailable: true),

  /// Post-v1 mode: best run streak is its `bonusModes` high score.
  chronoDrop(label: 'ChronoDrop', isAvailable: true),

  /// Post-v1 mode: today's round is `ArcadeState.posterSnipe`, its streak a
  /// `bonusModes` entry.
  posterSnipe(label: 'Poster Snipe', isAvailable: true),

  /// Post-v1 mode: daily completion, streak, and best Rarity Score are its
  /// `bonusModes` entry.
  aniGrid(label: 'AniGrid', isAvailable: true),

  /// Post-v1 mode: daily completion, streak, and best score (7 minus guesses
  /// used on a win) are its `bonusModes` entry.
  characterWordle(label: 'Character Wordle', isAvailable: true),

  /// Post-v1 mode: daily completion, streak, and best score (mistakes left
  /// plus one on a win) are its `bonusModes` entry.
  connections(label: 'AniConnections', isAvailable: true),

  /// Post-v1 mode: today's round is `ArcadeState.emojiPlot`, its streak a
  /// `bonusModes` entry.
  emojiPlot(label: 'Emoji Plot', isAvailable: true),

  /// Post-v1 mode: best run streak is its `bonusModes` high score.
  realOrFake(label: 'Real or Fake', isAvailable: true),

  /// Post-v1 mode: a sandbox draft; nothing is persisted.
  squadBuilder(label: 'Squad Builder', isAvailable: true),

  /// Post-v1 mode: votes go to the API; nothing is persisted.
  keepBenchCut(label: 'Keep Bench Cut', isAvailable: true),

  /// Post-v1 mode: votes go to the API; nothing is persisted.
  wouldYouRather(label: 'Would You Rather', isAvailable: true),

  /// Post-v1 mode: best run streak is its `bonusModes` high score.
  animeBlitz(label: 'Anime Blitz', isAvailable: true);

  const ArcadeMode({required this.label, required this.isAvailable});

  final String label;
  final bool isAvailable;
}

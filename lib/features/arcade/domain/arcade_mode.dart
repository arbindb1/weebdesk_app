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
  blindRank(label: 'Blind Rank 5', isAvailable: true),

  // Newer modes, outside the Passport Core 7.
  animeImposter(
    label: 'Anime Imposter',
    isAvailable: true,
    isMultiplayerOrParty: true,
  ),
  guildGatekeeper(label: 'Guild Gatekeeper', isAvailable: true),
  truckKunSurvival(label: 'Truck-kun Survival', isAvailable: true),
  animeGuessWho(
    label: 'Anime Guess Who?',
    isAvailable: true,
    isMultiplayerOrParty: true,
  ),

  /// One phone, passed around the room; nothing is persisted.
  passTheBomb(label: 'Pass the Bomb', isAvailable: true),

  /// One phone on the guesser's forehead; nothing is persisted.
  foreheadCharades(label: 'Anime Forehead Charades', isAvailable: true),

  /// Two teams, one host-held phone; nothing is persisted.
  weebFeud(label: 'Weeb Feud', isAvailable: true);

  const ArcadeMode({
    required this.label,
    required this.isAvailable,
    this.isMultiplayerOrParty = false,
  });

  final String label;

  /// False for retired modes: their code stays on disk but is unreachable.
  final bool isAvailable;

  /// Listed under the `Party & 1v1` tab of the Home Hub instead of `Solo`.
  /// Squad Auction is also 1v1 but keeps its Core 7 declaration, so it is
  /// placed through [party].
  final bool isMultiplayerOrParty;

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

  /// Solo tab: the hero first, then the grid.
  static const List<ArcadeMode> solo = [
    posterSnipe,
    keepBenchCut,
    wouldYouRather,
    animeBlitz,
    redFlagScanner,
    blindRank,
    guildGatekeeper,
    truckKunSurvival,
  ];

  /// Party & 1v1 tab: the hero first, then the cards.
  static const List<ArcadeMode> party = [
    squadBuilder,
    animeImposter,
    animeGuessWho,
  ];

  /// Pass & Play tab. Needs a group, so Next Game leaves it out.
  static const List<ArcadeMode> passAndPlay = [
    passTheBomb,
    foreheadCharades,
    weebFeud,
  ];

  /// The modes Next Game cycles through, in order.
  static const List<ArcadeMode> active = [...solo, ...party];
}

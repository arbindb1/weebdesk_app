enum ArcadeMode {
  // Retired from the Home Hub, router and Passport; code kept on disk.
  dailyDrop(label: 'Daily Drop', isAvailable: false),
  malClash(label: 'MAL Clash', isAvailable: false),
  arena1v1(label: '1v1 Arena', isAvailable: false),
  chronoDrop(label: 'ChronoDrop', isAvailable: false),
  aniGrid(label: 'AniGrid', isAvailable: false),
  characterWordle(label: 'Character Wordle', isAvailable: false),
  connections(label: 'AniConnections', isAvailable: false),
  emojiPlot(label: 'Emoji Plot', isAvailable: false),
  realOrFake(label: 'Real or Fake', isAvailable: false),

  /// A free-form ranking; nothing is persisted and it earns no XP.
  tierList(label: 'Tier List', isAvailable: true),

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

  /// Progress lives in `ArcadeState.bonusModes[name]`.
  blindRank(label: 'Blind Rank 5', isAvailable: true),

  // Newer modes, outside the Passport Core 7.
  animeImposter(
    label: 'Anime Imposter',
    isAvailable: true,
    isMultiplayerOrParty: true,
  ),
  guildGatekeeper(label: 'Guild Gatekeeper', isAvailable: true),

  /// Fully offline; best score is its `bonusModes` high score.
  sealClash(label: 'Seal Clash', isAvailable: true),
  animeGuessWho(
    label: 'Anime Guess Who?',
    isAvailable: true,
    isMultiplayerOrParty: true,
  ),

  /// One phone, passed around the room; nothing is persisted.
  passTheBomb(label: 'Pass the Bomb', isAvailable: true),

  /// One phone on the guesser's forehead; nothing is persisted.
  foreheadCharades(label: 'Anime Forehead Charades', isAvailable: true),

  /// Removed from the hub and router; code kept on disk.
  weebFeud(label: 'Weeb Feud', isAvailable: false);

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
    blindRank,
  ];

  /// Solo games whose finished rounds earn level XP; the hero first.
  static const List<ArcadeMode> levelUp = [
    posterSnipe,
    animeBlitz,
    blindRank,
    guildGatekeeper,
    sealClash,
  ];

  /// Rank-and-debate games, which never earn level XP.
  static const List<ArcadeMode> justForFun = [
    keepBenchCut,
    wouldYouRather,
    tierList,
  ];

  /// Solo tab, in Home Hub order.
  static const List<ArcadeMode> solo = [...levelUp, ...justForFun];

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
  ];

  /// The modes Next Game cycles through, in order.
  static const List<ArcadeMode> active = [...solo, ...party];
}

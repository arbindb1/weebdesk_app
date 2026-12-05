enum KbcRole {
  keep(label: 'Keep', pastTense: 'Kept'),
  bench(label: 'Bench', pastTense: 'Benched'),
  cut(label: 'Cut', pastTense: 'Cut');

  const KbcRole({required this.label, required this.pastTense});

  final String label;
  final String pastTense;
}

/// Share of players (whole percent) who gave a character each role.
class RoleSplit {
  const RoleSplit({required this.keep, required this.bench, required this.cut});

  factory RoleSplit.fromJson(Map<String, dynamic> json) => RoleSplit(
    keep: (json['keep'] as num).round(),
    bench: (json['bench'] as num).round(),
    cut: (json['cut'] as num).round(),
  );

  final int keep;
  final int bench;
  final int cut;

  int percentFor(KbcRole role) => switch (role) {
    KbcRole.keep => keep,
    KbcRole.bench => bench,
    KbcRole.cut => cut,
  };
}

class KbcCharacter {
  const KbcCharacter({
    required this.id,
    required this.name,
    required this.anime,
    this.imageUrl,
  });

  factory KbcCharacter.fromJson(Map<String, dynamic> json) => KbcCharacter(
    id: '${json['id']}',
    name: json['name'] as String,
    anime: json['anime'] as String,
    imageUrl: json['image_url'] as String?,
  );

  final String id;
  final String name;
  final String anime;
  final String? imageUrl;

  String get initials => name
      .split(' ')
      .where((word) => word.isNotEmpty)
      .take(2)
      .map((word) => word[0])
      .join()
      .toUpperCase();
}

class KbcTrio {
  const KbcTrio({
    required this.id,
    required this.characters,
    this.themeTitle = defaultTitle,
    this.stats,
    this.isSample = false,
  });

  /// Throws on a malformed payload so the caller can fall back.
  factory KbcTrio.fromJson(Map<String, dynamic> json) {
    final raw = (json['characters'] as List).cast<Map<String, dynamic>>();
    if (raw.length != 3) throw const FormatException('Expected 3 characters');
    final characters = raw.map(KbcCharacter.fromJson).toList();
    final hasStats = raw.every((c) => c['stats'] != null);
    return KbcTrio(
      id: '${json['id']}',
      // The API sends `title`.
      themeTitle:
          (json['title'] ?? json['theme_title']) as String? ?? defaultTitle,
      characters: characters,
      stats: hasStats
          ? {
              for (final c in raw)
                '${c['id']}': RoleSplit.fromJson(
                  c['stats'] as Map<String, dynamic>,
                ),
            }
          : null,
    );
  }

  static const String defaultTitle = 'Mystery Trio';

  final String id;
  final String themeTitle;
  final List<KbcCharacter> characters;

  /// Splits keyed by character id, if known before voting.
  final Map<String, RoleSplit>? stats;

  /// True for the bundled offline trios, whose splits are made up.
  final bool isSample;
}

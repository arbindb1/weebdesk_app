enum DilemmaChoice { a, b }

enum DilemmaCategory {
  powerTrade('POWER TRADE'),
  villainArc('VILLAIN ARC'),
  cursedFate('CURSED FATE'),
  isekaiRule('ISEKAI RULE');

  const DilemmaCategory(this.label);

  final String label;

  /// Parses an API value like `power_trade`; null when unknown.
  static DilemmaCategory? tryParse(Object? raw) {
    if (raw is! String) return null;
    final key = raw.replaceAll(RegExp(r'[^a-zA-Z]'), '').toLowerCase();
    for (final c in values) {
      if (c.name.toLowerCase() == key) return c;
    }
    return null;
  }
}

/// How the player's pick compares with the global split.
enum DilemmaVerdict {
  unpopular('🔥 UNPOPULAR PICK'),
  split('⚖️ SPLIT ROOM'),
  hiveMind('🤝 HIVE MIND');

  const DilemmaVerdict(this.label);

  final String label;

  /// [agreePercent] is the share of players who chose the same side.
  static DilemmaVerdict fromAgreement(int agreePercent) {
    if (agreePercent < 35) return unpopular;
    if (agreePercent > 65) return hiveMind;
    return split;
  }
}

class Dilemma {
  const Dilemma({
    required this.id,
    required this.optionA,
    required this.optionB,
    required this.percentA,
    this.category,
    this.imageA,
    this.imageB,
  });

  /// Throws on a malformed payload, which sends the deck to the mock fallback.
  factory Dilemma.fromJson(Map<String, dynamic> json) => Dilemma(
    id: json['id'] as int,
    optionA: json['option_a'] as String,
    optionB: json['option_b'] as String,
    percentA: (json['percent_a'] as num).round().clamp(0, 100),
    category: DilemmaCategory.tryParse(json['category']),
    imageA: (json['image_a_url'] ?? json['option_a_image_url']) as String?,
    imageB: (json['image_b_url'] ?? json['option_b_image_url']) as String?,
  );

  final int id;
  final String optionA;
  final String optionB;

  /// Null when the API sends none; see [displayCategory].
  final DilemmaCategory? category;

  /// Art for each option; null in the offline deck.
  final String? imageA;
  final String? imageB;

  /// Global share of votes for option A, 0-100.
  final int percentA;

  int get percentB => 100 - percentA;

  DilemmaCategory get displayCategory =>
      category ??
      DilemmaCategory.values[id.abs() % DilemmaCategory.values.length];

  /// Share of players who agree with [choice].
  int agreement(DilemmaChoice choice) =>
      choice == DilemmaChoice.a ? percentA : percentB;

  DilemmaVerdict verdictFor(DilemmaChoice choice) =>
      DilemmaVerdict.fromAgreement(agreement(choice));

  Dilemma withPercentA(int value) => Dilemma(
    id: id,
    optionA: optionA,
    optionB: optionB,
    percentA: value.clamp(0, 100),
    category: category,
    imageA: imageA,
    imageB: imageB,
  );
}

class DilemmaDeck {
  const DilemmaDeck(this.dilemmas, {this.isMock = false});

  final List<Dilemma> dilemmas;

  /// Mock votes stay on-device: their ids mean nothing to the server.
  final bool isMock;
}

enum DilemmaChoice { a, b }

class Dilemma {
  const Dilemma({
    required this.id,
    required this.optionA,
    required this.optionB,
    required this.percentA,
    this.imageA,
    this.imageB,
  });

  /// Throws on a malformed payload, which sends the deck to the mock fallback.
  factory Dilemma.fromJson(Map<String, dynamic> json) => Dilemma(
    id: json['id'] as int,
    optionA: json['option_a'] as String,
    optionB: json['option_b'] as String,
    percentA: (json['percent_a'] as num).round().clamp(0, 100),
    imageA: json['image_a_url'] as String?,
    imageB: json['image_b_url'] as String?,
  );

  final int id;
  final String optionA;
  final String optionB;

  /// Art for each option; null in the offline deck.
  final String? imageA;
  final String? imageB;

  /// Global share of votes for option A, 0-100.
  final int percentA;

  int get percentB => 100 - percentA;

  Dilemma withPercentA(int value) => Dilemma(
    id: id,
    optionA: optionA,
    optionB: optionB,
    percentA: value.clamp(0, 100),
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

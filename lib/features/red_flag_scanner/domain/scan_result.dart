import 'package:flutter/foundation.dart';

import 'scan_character.dart';

@immutable
class ScannedCharacter {
  const ScannedCharacter({
    required this.character,
    required this.score,
    required this.flags,
  });

  factory ScannedCharacter.fromJson(Map<String, dynamic> json) {
    final flags = json['flags'];
    return ScannedCharacter(
      character: ScanCharacter.fromJson(
        json['character'] as Map<String, dynamic>,
      ),
      score: (json['score'] as num).toInt(),
      // PHP encodes an empty map as `[]`.
      flags: flags is Map
          ? {
              for (final e in flags.entries)
                '${e.key}': (e.value as num).toInt(),
            }
          : const {},
    );
  }

  final ScanCharacter character;

  /// 0-100.
  final int score;

  /// Tag to weight.
  final Map<String, int> flags;
}

@immutable
class ScanResult {
  const ScanResult({required this.average, required this.results});

  factory ScanResult.fromJson(Map<String, dynamic> json) => ScanResult(
    average: (json['average'] as num).toDouble(),
    results: [
      for (final r in json['results'] as List)
        ScannedCharacter.fromJson(r as Map<String, dynamic>),
    ],
  );

  /// Mean character score, 0-100.
  final double average;

  /// Worst offender first.
  final List<ScannedCharacter> results;

  int get meter => average.round().clamp(0, 100);

  /// Panic zone: red-flag SFX and a panicking mascot.
  bool get isDanger => meter >= 70;

  /// Green-flag zone: win SFX and a celebrating mascot.
  bool get isWholesome => meter < 40;
}

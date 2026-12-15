import 'package:flutter/foundation.dart';

import 'red_flag_archetype.dart';
import 'scan_result.dart';

/// One itemised line on the receipt, e.g. "Villain Apologist +22%".
@immutable
class RedFlagCharge {
  const RedFlagCharge(this.label, this.weight);

  final String label;

  /// Percentage points of the final score this charge accounts for.
  final int weight;
}

/// Everything the "Anime Crush Red Flag Receipt" prints, derived from a
/// [ScanResult]. Pure, so it is testable without widgets.
@immutable
class RedFlagReceipt {
  const RedFlagReceipt({
    required this.score,
    required this.verdict,
    required this.roast,
    required this.charges,
    required this.archetype,
  });

  factory RedFlagReceipt.from(ScanResult result) {
    final archetype = RedFlagArchetype.of(result);
    return RedFlagReceipt(
      score: result.meter,
      verdict: verdictFor(result.meter),
      roast: archetype.roast,
      charges: chargesFor(result),
      archetype: archetype,
    );
  }

  static const Map<String, String> _chargeNames = {
    'yandere': 'Yandere Enabler',
    'manipulative': 'Chess-Piece Willingness',
    'violent': 'Body Count Apologist',
    'stalker': 'Open Curtain Romance',
    'obsessive': 'Intensity Addiction',
    'pathological_liar': 'Plot Twist Gullibility',
    'sadistic': 'Villain Smirk Weakness',
    'betrayer': 'Backstab Tolerance',
    'jealous': 'Drama Subscription',
    'reckless': 'No-Plan Devotion',
  };

  static const int maxCharges = 4;

  final int score;
  final String verdict;
  final String roast;
  final List<RedFlagCharge> charges;

  /// The tag-driven archetype, kept for the passport and the share image.
  final RedFlagArchetype archetype;

  static String verdictFor(int score) {
    if (score < 25) return 'Wholesome Green Flag NPC';
    if (score < 50) return 'Mildly Sus Side Character';
    if (score < 70) return 'Certified "I Can Fix Them" Menace';
    if (score < 85) return 'Villain Arc Enthusiast';
    return 'Needs Immediate Isekai Intervention';
  }

  /// The heaviest tags, scaled so the charges add up to the score.
  static List<RedFlagCharge> chargesFor(ScanResult result) {
    final totals = <String, int>{};
    for (final scanned in result.results) {
      for (final flag in scanned.flags.entries) {
        if (!_chargeNames.containsKey(flag.key) || flag.value <= 0) continue;
        totals[flag.key] = (totals[flag.key] ?? 0) + flag.value;
      }
    }
    if (totals.isEmpty) {
      return [RedFlagCharge('Emotional Baggage Check', result.meter)];
    }
    final top = totals.keys.toList()
      ..sort((a, b) {
        final byWeight = totals[b]!.compareTo(totals[a]!);
        return byWeight != 0 ? byWeight : a.compareTo(b);
      });
    final shown = top.take(maxCharges).toList();
    final sum = shown.fold<int>(0, (a, k) => a + totals[k]!);
    // The last line takes the remainder so the receipt adds up exactly.
    var left = result.meter;
    return [
      for (final (i, tag) in shown.indexed)
        RedFlagCharge(_chargeNames[tag]!, () {
          final weight = i == shown.length - 1
              ? left
              : (result.meter * totals[tag]! / sum).round().clamp(0, left);
          left -= weight;
          return weight;
        }()),
    ];
  }

  /// Payload for a Community post.
  Map<String, dynamic> toMetadata(ScanResult result) => {
    'score': score,
    'verdict': verdict,
    'roast': roast,
    'charges': [
      for (final c in charges) {'label': c.label, 'weight': c.weight},
    ],
    'characters': [for (final r in result.results) r.character.name],
  };
}

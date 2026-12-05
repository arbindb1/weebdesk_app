import 'dart:math' as math;

import 'kbc_trio.dart';

/// How the player's take compares with the global split.
enum KbcVerdict {
  unhinged('🔥 UNHINGED TAKE'),
  based('🤝 CERTIFIED BASED'),
  spicy('⚔️ SPICY PICK');

  const KbcVerdict(this.label);

  final String label;

  /// Null until all three roles and splits are known. Unhinged: most players
  /// kept the character you cut. Based: your Keep and your Cut are the ones
  /// the crowd keeps and cuts most (Bench follows).
  static KbcVerdict? judge(
    Map<KbcRole, String> picks,
    Map<String, RoleSplit>? stats,
  ) {
    final keep = stats?[picks[KbcRole.keep]];
    final cut = stats?[picks[KbcRole.cut]];
    if (stats == null || keep == null || cut == null) return null;
    if (cut.keep > 50) return unhinged;

    int top(KbcRole role) =>
        stats.values.map((s) => s.percentFor(role)).reduce(math.max);
    final agrees =
        keep.keep == top(KbcRole.keep) && cut.cut == top(KbcRole.cut);
    return agrees ? based : spicy;
  }
}

import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/mascot_models.dart';

extension MascotRarityStyle on MascotRarity {
  /// Slate, blue, violet, gold. A fill or border, never text.
  Color color(ArcadeTokens t) => switch (this) {
    MascotRarity.common => t.inkMuted,
    MascotRarity.rare => t.malClash,
    MascotRarity.epic => t.tierList,
    MascotRarity.legendary => t.dailyDrop,
  };
}

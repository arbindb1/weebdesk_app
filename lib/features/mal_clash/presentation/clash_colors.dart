import 'package:flutter/material.dart';

import '../../../app/theme/arcade_theme.dart';

/// Right/wrong colors, mapped onto existing theme tokens (no hex in widgets).
/// Always paired with an icon and label.
extension ClashColors on ArcadeTokens {
  Color get clashCorrect => dailyDrop;
  Color get clashWrong => redFlag;
}

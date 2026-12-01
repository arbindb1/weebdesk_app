import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/kbc_trio.dart';

extension KbcRoleStyle on KbcRole {
  Color fill(ArcadeTokens t) => switch (this) {
    KbcRole.keep => t.blindRank,
    KbcRole.bench => t.dailyDrop,
    KbcRole.cut => t.redFlag,
  };

  IconData get icon => switch (this) {
    KbcRole.keep => Icons.favorite_rounded,
    KbcRole.bench => Icons.chair_rounded,
    KbcRole.cut => Icons.content_cut_rounded,
  };
}

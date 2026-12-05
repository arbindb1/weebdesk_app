import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/audio/arcade_sfx_service.dart';
import '../../domain/kbc_trio.dart';

extension KbcRoleStyle on KbcRole {
  Color fill(ArcadeTokens t) => switch (this) {
    KbcRole.keep => t.blindRank,
    KbcRole.bench => t.dailyDrop,
    KbcRole.cut => t.redFlag,
  };

  String get emoji => switch (this) {
    KbcRole.keep => '👑',
    KbcRole.bench => '🪑',
    KbcRole.cut => '✂️',
  };

  ArcadeSound get sound => switch (this) {
    KbcRole.keep => ArcadeSound.win,
    KbcRole.bench => ArcadeSound.tap,
    KbcRole.cut => ArcadeSound.lose,
  };
}

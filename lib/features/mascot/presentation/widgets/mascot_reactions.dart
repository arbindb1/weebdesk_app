import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/audio/arcade_sfx_service.dart';
import '../../domain/mascot_models.dart';

/// Lets a widget's mascot pull a passing face when it is tapped. The faces
/// come round in order, and the chosen expression returns by itself.
mixin MascotReactions<T extends StatefulWidget> on State<T> {
  static const faces = [
    'expr_joy',
    'expr_wink',
    'expr_shocked',
    'expr_squee',
    'expr_smug',
    'expr_starry',
  ];

  /// The gesture that goes with each face.
  static const _gestures = [
    'pose_cheer',
    'pose_peace',
    'pose_hug',
    'pose_heart',
    'pose_folded',
    'pose_double_peace',
  ];
  static const hold = Duration(milliseconds: 1100);

  Timer? _reactionTimer;
  int _next = 0;
  String? _face;
  String? _gesture;

  /// Counts taps, for `AnimatedMascot.plays`.
  int plays = 0;

  bool get isReacting => _face != null;

  /// A mascot with a special move performs that instead.
  MascotLoadout reacting(MascotLoadout own) =>
      _face == null ||
          (own[MascotSlot.move] != null &&
              !MediaQuery.disableAnimationsOf(context))
      ? own
      : own.feeling(_face!, _gesture);

  void react() {
    playArcadeSfx(context, ArcadeSound.tap);
    HapticFeedback.lightImpact();
    _reactionTimer?.cancel();
    setState(() {
      plays++;
      final i = _next++ % faces.length;
      _face = faces[i];
      _gesture = _gestures[i];
    });
    _reactionTimer = Timer(hold, () {
      if (mounted) setState(clearReaction);
    });
  }

  /// Drops the face without a rebuild of its own.
  void clearReaction() {
    _reactionTimer?.cancel();
    _face = null;
  }

  @override
  void dispose() {
    _reactionTimer?.cancel();
    super.dispose();
  }
}

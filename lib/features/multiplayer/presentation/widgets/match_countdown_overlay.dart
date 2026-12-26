import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/arcade_theme.dart';

/// Full-screen `3 → 2 → 1 → DUEL!`, then calls [onDone].
class MatchCountdownOverlay extends StatefulWidget {
  const MatchCountdownOverlay({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<MatchCountdownOverlay> createState() => _MatchCountdownOverlayState();
}

class _MatchCountdownOverlayState extends State<MatchCountdownOverlay> {
  static const _steps = ['3', '2', '1', 'DUEL!'];
  int _i = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    HapticFeedback.mediumImpact();
    _timer = Timer.periodic(const Duration(milliseconds: 900), (timer) {
      if (_i >= _steps.length - 1) {
        timer.cancel();
        Timer(const Duration(milliseconds: 600), () {
          if (mounted) widget.onDone();
        });
        return;
      }
      HapticFeedback.selectionClick();
      setState(() => _i++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final last = _i == _steps.length - 1;
    return Material(
      color: t.ink.withValues(alpha: 0.88),
      child: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (child, anim) => ScaleTransition(
            scale: Tween(begin: 1.6, end: 1.0).animate(anim),
            child: FadeTransition(opacity: anim, child: child),
          ),
          child: Text(
            _steps[_i],
            key: ValueKey(_i),
            semanticsLabel: last ? 'Duel!' : _steps[_i],
            style: context.arcadeText.displayLarge!.copyWith(
              color: last ? t.dailyDrop : t.surface,
              fontWeight: FontWeight.w900,
              fontSize: last ? 72 : 120,
            ),
          ),
        ),
      ),
    );
  }
}

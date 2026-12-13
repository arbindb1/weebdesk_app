import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';

/// Full-screen red X, replayed each time [serial] grows. It swallows taps while
/// it shows, so a double tap cannot give two strikes.
class FeudStrikeOverlay extends StatefulWidget {
  const FeudStrikeOverlay({super.key, required this.serial});

  final int serial;

  static const Duration duration = Duration(milliseconds: 650);

  @override
  State<FeudStrikeOverlay> createState() => _FeudStrikeOverlayState();
}

class _FeudStrikeOverlayState extends State<FeudStrikeOverlay>
    with SingleTickerProviderStateMixin {
  // Keeps its full length with animations off: the X is information.
  late final AnimationController _flash = AnimationController(
    vsync: this,
    duration: FeudStrikeOverlay.duration,
    animationBehavior: AnimationBehavior.preserve,
  );

  @override
  void didUpdateWidget(FeudStrikeOverlay old) {
    super.didUpdateWidget(old);
    if (widget.serial > old.serial) _flash.forward(from: 0);
  }

  @override
  void dispose() {
    _flash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final still = MediaQuery.disableAnimationsOf(context);

    return AnimatedBuilder(
      animation: _flash,
      builder: (context, _) {
        if (!_flash.isAnimating) return const SizedBox.shrink();
        final v = _flash.value;
        // Slams in, holds, then fades.
        final scale = still || v > 0.25 ? 1.0 : 1.6 - v * 2.4;
        final opacity = still || v < 0.7 ? 1.0 : (1 - v) / 0.3;
        return AbsorbPointer(
          child: Semantics(
            label: 'Strike',
            liveRegion: true,
            child: Opacity(
              opacity: opacity.clamp(0.0, 1.0),
              child: ColoredBox(
                color: t.slashRed.withValues(alpha: 0.9),
                child: Center(
                  child: Transform.scale(
                    scale: scale,
                    child: FractionallySizedBox(
                      widthFactor: 0.8,
                      child: FittedBox(
                        child: Icon(
                          Icons.close_rounded,
                          key: const Key('feud-strike-overlay'),
                          color: t.surface,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

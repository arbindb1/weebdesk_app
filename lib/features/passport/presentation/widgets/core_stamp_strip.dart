import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../arcade/domain/arcade_mode.dart';
import '../../../arcade/presentation/arcade_mode_style.dart';

/// One compact stamp per Core 7 mode. Tapping an unstamped one calls [onPlay].
class CoreStampStrip extends StatelessWidget {
  const CoreStampStrip({
    super.key,
    required this.stamped,
    this.onPlay,
    this.interactive = true,
  });

  final Set<ArcadeMode> stamped;
  final void Function(ArcadeMode mode)? onPlay;

  /// False for the export card: no lock icons hint, no tap targets.
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final (i, mode) in ArcadeMode.core.indexed) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: _Stamp(
              mode: mode,
              earned: stamped.contains(mode),
              onTap: interactive && !stamped.contains(mode) && onPlay != null
                  ? () => onPlay!(mode)
                  : null,
            ),
          ),
        ],
      ],
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp({required this.mode, required this.earned, this.onTap});

  final ArcadeMode mode;
  final bool earned;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final ink = earned ? t.ink : t.inkMuted;

    return Semantics(
      button: onTap != null,
      label: '${mode.label} stamp, ${earned ? 'earned' : 'tap to play'}',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AspectRatio(
          aspectRatio: 1,
          child: Container(
            decoration: BoxDecoration(
              color: earned ? mode.accent(t) : t.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: earned ? t.ink : t.divider,
                width: t.borderWidth,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(mode.icon, size: 20, color: ink),
                if (earned)
                  Positioned(
                    right: 1,
                    bottom: 1,
                    child: Icon(Icons.check_circle, size: 11, color: t.ink),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

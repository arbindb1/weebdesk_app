import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/storage/arcade_state/arcade_state.dart';
import '../../../arcade/presentation/arcade_mode_style.dart';

/// Four mode stamps. Earned = accent fill + check; locked = outline + lock.
class PassportStampRow extends StatelessWidget {
  const PassportStampRow({super.key, required this.earned});

  final Set<PassportStamp> earned;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final stamp in PassportStamp.values) ...[
          if (stamp.index > 0) const SizedBox(width: 8),
          Expanded(
            child: _Stamp(stamp: stamp, earned: earned.contains(stamp)),
          ),
        ],
      ],
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp({required this.stamp, required this.earned});

  final PassportStamp stamp;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final accent = stamp.mode.accent(t);
    final foreground = earned ? t.ink : t.inkMuted;
    final label = stamp.mode.label;

    return Semantics(
      label: '$label stamp, ${earned ? 'earned' : 'locked'}',
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            color: earned ? accent : t.surface,
            borderRadius: t.borderRadius,
            border: Border.all(
              color: earned ? t.ink : t.divider,
              width: t.borderWidth,
            ),
          ),
          padding: const EdgeInsets.all(4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                earned ? Icons.check_rounded : Icons.lock_outline,
                size: 18,
                color: foreground,
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  style: context.arcadeText.labelSmall!.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

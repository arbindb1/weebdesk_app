import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/kbc_trio.dart';
import 'kbc_role_style.dart';

/// "Step 1 👑 TAP TO KEEP", then Bench, then the automatic Cut.
class KbcStepPill extends StatelessWidget {
  const KbcStepPill({super.key, required this.next});

  /// Null once only the Cut is left.
  final KbcRole? next;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final role = next ?? KbcRole.cut;
    final label = next == null
        ? '✂️ CUT'
        : 'STEP ${role.index + 1} · ${role.emoji} TAP TO '
              '${role.label.toUpperCase()}';

    return Center(
      child: Semantics(
        liveRegion: true,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: role.fill(t),
            border: t.outline,
            borderRadius: t.pillRadius,
            boxShadow: t.hardShadow,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, style: context.arcadeText.titleLarge),
          ),
        ),
      ),
    );
  }
}

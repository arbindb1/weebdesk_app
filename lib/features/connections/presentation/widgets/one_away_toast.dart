import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

/// Small ink pill that fades over the board, e.g. "One away...". Keeps the
/// last [message] while fading out.
class OneAwayToast extends StatelessWidget {
  const OneAwayToast({super.key, required this.message, required this.visible});

  final String? message;
  final bool visible;

  static const Duration fade = Duration(milliseconds: 180);

  /// How long the play view keeps it up.
  static const Duration visibleFor = Duration(milliseconds: 1600);

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final message = this.message;
    if (message == null) return const SizedBox.shrink();
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : fade,
        child: Semantics(
          liveRegion: visible,
          child: Container(
            key: visible ? const Key('connections-toast') : null,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: t.ink,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              message,
              maxLines: 1,
              style: context.arcadeText.labelLarge!.copyWith(color: t.surface),
            ),
          ),
        ),
      ),
    );
  }
}

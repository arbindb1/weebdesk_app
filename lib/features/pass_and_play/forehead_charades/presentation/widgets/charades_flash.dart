import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../domain/tilt_detector.dart';

/// Full-screen verdict. Covers the tap halves while it shows.
class CharadesFlash extends StatelessWidget {
  const CharadesFlash(this.action, {super.key});

  final CharadesAction action;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final correct = action == CharadesAction.correct;

    return AbsorbPointer(
      child: ColoredBox(
        // Matcha green or tangerine amber; the icon and word carry it too.
        color: correct ? t.blindRank : t.arena,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  correct
                      ? Icons.check_circle_rounded
                      : Icons.skip_next_rounded,
                  size: 96,
                  color: t.ink,
                ),
                Text(
                  correct ? 'CORRECT!' : 'PASS',
                  style: context.arcadeText.displayLarge!.copyWith(
                    fontSize: 80,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../domain/tilt_detector.dart';

/// Half-screen tap target with an edge hint. Place inside a [Row].
class CharadesTapHalf extends StatelessWidget {
  const CharadesTapHalf({
    super.key,
    required this.action,
    required this.onMark,
  });

  final CharadesAction action;
  final ValueChanged<CharadesAction> onMark;

  @override
  Widget build(BuildContext context) {
    final correct = action == CharadesAction.correct;

    return Expanded(
      child: Semantics(
        button: true,
        label: correct ? 'Correct' : 'Pass',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onMark(action),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Align(
                alignment: correct
                    ? Alignment.bottomRight
                    : Alignment.bottomLeft,
                child: ExcludeSemantics(
                  child: Text(
                    correct ? 'CORRECT ›' : '‹ PASS',
                    style: context.arcadeText.titleMedium!.copyWith(
                      color: context.arcade.inkMuted,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

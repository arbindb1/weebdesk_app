import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/blitz_controller.dart';
import '../../application/blitz_state.dart';
import 'blitz_choice_button.dart';

class BlitzChoiceList extends ConsumerWidget {
  const BlitzChoiceList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(
      blitzControllerProvider.select(
        (s) => (q: s.current, phase: s.phase, selected: s.selected),
      ),
    );
    final q = s.q;
    if (q == null) return const SizedBox.shrink();
    final revealing = s.phase == BlitzPhase.reveal;

    BlitzChoiceTone toneFor(int i) {
      if (!revealing) return BlitzChoiceTone.idle;
      if (i == q.correctIndex) return BlitzChoiceTone.correct;
      if (i == s.selected) return BlitzChoiceTone.wrong;
      return BlitzChoiceTone.dimmed;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < q.choices.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: BlitzChoiceButton(
              key: ValueKey('${q.id}-$i'),
              index: i,
              label: q.choices[i],
              tone: toneFor(i),
              onTap: s.phase == BlitzPhase.playing
                  ? () => ref.read(blitzControllerProvider.notifier).answer(i)
                  : null,
            ),
          ),
      ],
    );
  }
}

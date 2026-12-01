import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../application/real_or_fake_controller.dart';
import 'title_card.dart';

/// Title card, fact line, and the two answer buttons.
class PlayView extends ConsumerWidget {
  const PlayView({super.key, required this.run});

  final RealOrFakeState run;

  void _guess(WidgetRef ref, {required bool real}) {
    final correct = ref
        .read(realOrFakeControllerProvider.notifier)
        .guess(real: real);
    // Not `ArcadeFx`: its yellow flash would cover the green/red card flash.
    if (correct == true) HapticFeedback.mediumImpact();
    if (correct == false) HapticFeedback.heavyImpact();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final text = context.arcadeText;
    final answering = run.correct != null;
    final fact = answering ? run.current.fact : run.previous?.fact;

    return Padding(
      padding: EdgeInsets.all(t.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: TitleCard(title: run.current.title, correct: run.correct),
          ),
          const SizedBox(height: 12),
          // Fixed slot so the buttons never move under a thumb.
          SizedBox(
            height: MediaQuery.textScalerOf(context).scale(36),
            child: Text(
              fact == null
                  ? 'Real light novel, or did we invent it?'
                  : '${answering ? '' : 'Last one: '}$fact',
              key: const Key('real-or-fake-fact'),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.labelMedium,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ArcadeButton(
                  key: const Key('real-or-fake-real'),
                  label: 'Real',
                  icon: Icons.menu_book_rounded,
                  accent: t.blindRank,
                  onPressed: () => _guess(ref, real: true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ArcadeButton(
                  key: const Key('real-or-fake-fake'),
                  label: 'Fake',
                  icon: Icons.auto_fix_high_rounded,
                  accent: t.redFlag,
                  onPressed: () => _guess(ref, real: false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

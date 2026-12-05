import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/image_sharer.dart';
import '../../../../core/sharing/share_card_renderer.dart';
import '../../../../core/storage/arcade_state/date_key.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../application/real_or_fake_controller.dart';
import 'real_or_fake_result_card.dart';

/// Final streak, the title that ended the run, Replay and Share.
class GameOverView extends ConsumerStatefulWidget {
  const GameOverView({super.key, required this.run});

  final RealOrFakeState run;

  @override
  ConsumerState<GameOverView> createState() => _GameOverViewState();
}

class _GameOverViewState extends ConsumerState<GameOverView> {
  bool _sharing = false;

  Future<void> _share(BuildContext buttonContext) async {
    if (_sharing) return;
    // iPad anchors the share sheet to this rect.
    final box = buttonContext.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(Offset.zero) & box.size;
    final messenger = ScaffoldMessenger.of(context);
    final sharer = ref.read(imageSharerProvider);
    final fileName = datedPngName('real_or_fake', ref.read(clockProvider)());

    setState(() => _sharing = true);
    try {
      final bytes = await ref
          .read(shareCardRendererProvider)
          .renderPng(context, RealOrFakeResultCard(run: widget.run));
      await sharer.shareImage(bytes, fileName: fileName, origin: origin);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not create the image. Try again.')),
      );
    }
    if (mounted) setState(() => _sharing = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final run = widget.run;
    final last = run.current;

    return SingleChildScrollView(
      padding: EdgeInsets.all(t.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            run.cleared ? 'DECK CLEARED' : 'GAME OVER',
            textAlign: TextAlign.center,
            style: text.headlineLarge,
          ),
          const SizedBox(height: 4),
          Text(
            'Streak ${run.streak}${run.isNewBest ? ' · New best!' : ''}',
            key: const Key('real-or-fake-final-streak'),
            textAlign: TextAlign.center,
            style: text.titleMedium!.tabular,
          ),
          const SizedBox(height: 16),
          ArcadeTile(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${last.isReal ? 'REAL' : 'FAKE'}: ${last.title}',
                  style: text.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(last.fact, style: text.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ArcadeButton(
            key: const Key('real-or-fake-replay'),
            label: run.cleared ? 'Next' : 'Try again',
            icon: run.cleared ? Icons.arrow_forward_rounded : Icons.replay,
            accent: t.tierList,
            onPressed: ref.read(realOrFakeControllerProvider.notifier).replay,
          ),
          const SizedBox(height: 12),
          Builder(
            builder: (buttonContext) => ArcadeButton(
              key: const Key('real-or-fake-share'),
              label: 'Share',
              icon: Icons.ios_share,
              accent: t.tierList,
              variant: ArcadeButtonVariant.outline,
              loading: _sharing,
              onPressed: () => _share(buttonContext),
            ),
          ),
        ],
      ),
    );
  }
}

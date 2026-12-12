import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/image_sharer.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../../../core/sharing/share_card_renderer.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/mascot_avatar.dart';
import '../../../../core/ui/next_game_button.dart';
import '../../../arcade/domain/arcade_mode.dart';
import '../../application/survival_controller.dart';
import '../../domain/survival_run.dart';
import 'survival_share_card.dart';

/// Epitaph, actions, then the 9:16 share card preview.
class SurvivalEndView extends ConsumerWidget {
  const SurvivalEndView({
    super.key,
    required this.run,
    required this.accent,
    required this.onRunItBack,
  });

  final SurvivalState run;
  final Color accent;
  final VoidCallback onRunItBack;

  Future<void> _share(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final bytes = await ref
          .read(shareCardRendererProvider)
          .renderPng(context, SurvivalShareCard(run: run));
      await ref
          .read(imageSharerProvider)
          .shareImage(
            bytes,
            fileName: datedPngName('isekai_log', DateTime.now()),
          );
    } catch (_) {
      messenger?.showSnackBar(
        const SnackBar(content: Text('Could not share the card. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final text = context.arcadeText;
    final defeated = run.end == RunEnd.defeated;
    final title = switch (run.end) {
      RunEnd.cleared => 'ALL 5 FLOORS CLEARED!',
      RunEnd.cashedOut => 'SMART CASH OUT',
      _ => 'ISEKAI\'D AGAIN',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            MascotAvatar(
              size: 64,
              mood: defeated ? MascotMood.panic : MascotMood.celebrate,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleLarge),
                  Text(
                    '${run.score} pts · Floor ${run.cleared}/5'
                    '${run.isNewBest ? ' · NEW BEST' : ''}',
                    style: text.labelMedium,
                  ),
                  Text(
                    'Best ${run.prevBestScore > run.score ? run.prevBestScore : run.score} pts · '
                    'Floor ${run.prevBestFloor > run.cleared ? run.prevBestFloor : run.cleared}',
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ArcadeButton(
          key: const Key('run-it-back'),
          label: 'Run It Back',
          icon: Icons.replay_rounded,
          accent: accent,
          onPressed: onRunItBack,
        ),
        const SizedBox(height: 14),
        // Truck-kun is not a core daily mode, so "next" starts at the top.
        NextGameButton(current: ArcadeMode.dailyDrop, accent: t.malClash),
        const SizedBox(height: 20),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 260),
            child: AspectRatio(
              aspectRatio: 9 / 16,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: t.outline,
                  boxShadow: t.hardShadow,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: ShareCardFrame(child: SurvivalShareCard(run: run)),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        ArcadeButton(
          key: const Key('share-log'),
          label: 'Share Survival Log',
          icon: Icons.ios_share_rounded,
          variant: ArcadeButtonVariant.outline,
          accent: accent,
          onPressed: () => _share(context, ref),
        ),
      ],
    );
  }
}

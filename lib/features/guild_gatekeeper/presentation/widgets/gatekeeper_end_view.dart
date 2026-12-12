import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/image_sharer.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../../../core/sharing/share_card_renderer.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/mascot_avatar.dart';
import 'shift_report_card.dart';

/// Results: stats, Play Again / Next Game directly above the share card.
class GatekeeperEndView extends ConsumerStatefulWidget {
  const GatekeeperEndView({
    super.key,
    required this.stats,
    required this.newBest,
    required this.onPlayAgain,
    required this.onNextGame,
  });

  final ShiftStats stats;
  final bool newBest;
  final VoidCallback onPlayAgain;
  final VoidCallback onNextGame;

  @override
  ConsumerState<GatekeeperEndView> createState() => _GatekeeperEndViewState();
}

class _GatekeeperEndViewState extends ConsumerState<GatekeeperEndView> {
  bool _sharing = false;

  Future<void> _share() async {
    if (_sharing) return;
    setState(() => _sharing = true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final bytes = await ref
          .read(shareCardRendererProvider)
          .renderPng(context, ShiftReportCard(stats: widget.stats));
      await ref
          .read(imageSharerProvider)
          .shareImage(
            bytes,
            fileName: datedPngName('guild_gatekeeper', DateTime.now()),
          );
    } catch (_) {
      messenger?.showSnackBar(
        const SnackBar(content: Text('Could not share the report')),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final s = widget.stats;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(t.gutter, 8, t.gutter, 24),
      child: Column(
        children: [
          MascotAvatar(
            size: 64,
            mood: s.survived ? MascotMood.celebrate : MascotMood.panic,
          ),
          const SizedBox(height: 10),
          Text(
            s.survived ? 'SHIFT COMPLETE' : 'OUT OF HEARTS',
            style: text.headlineMedium,
          ),
          if (widget.newBest)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('NEW BEST!', style: text.labelLarge),
            ),
          const SizedBox(height: 12),
          Row(
            spacing: 8,
            children: [
              _Tile(label: 'CLEARED', value: '${s.cleared}'),
              _Tile(label: 'ACCURACY', value: '${s.accuracy}%'),
              _Tile(label: 'BEST', value: '${s.best}'),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: ArcadeButton(
                  key: const Key('play-again'),
                  label: 'Play Again',
                  icon: Icons.replay_rounded,
                  accent: t.blindRank,
                  onPressed: widget.onPlayAgain,
                ),
              ),
              Expanded(
                child: ArcadeButton(
                  key: const Key('next-game'),
                  label: 'Next Game',
                  icon: Icons.arrow_forward_rounded,
                  accent: t.dailyDrop,
                  onPressed: widget.onNextGame,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: 180,
            height: 320,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: t.outline,
              boxShadow: t.hardShadow,
            ),
            clipBehavior: Clip.antiAlias,
            child: FittedBox(
              child: ShareCardFrame(child: ShiftReportCard(stats: s)),
            ),
          ),
          const SizedBox(height: 16),
          ArcadeButton(
            label: 'Share Report',
            icon: Icons.ios_share_rounded,
            accent: t.aniGrid,
            variant: ArcadeButtonVariant.outline,
            loading: _sharing,
            onPressed: _share,
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(12),
          border: t.outline,
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: text.headlineSmall!.tabular),
            ),
            Text(label, style: text.labelSmall),
          ],
        ),
      ),
    );
  }
}

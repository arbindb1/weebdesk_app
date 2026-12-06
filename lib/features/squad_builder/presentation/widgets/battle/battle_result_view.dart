import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/sharing/image_saver.dart';
import '../../../../../core/sharing/image_sharer.dart';
import '../../../../../core/sharing/share_card_renderer.dart';
import '../../../../../core/ui/arcade_button.dart';
import '../../../../../core/ui/arcade_dotted_rule.dart';
import '../../../../../core/ui/arcade_tile.dart';
import '../../../../../core/ui/mascot_avatar.dart';
import '../../../../../core/ui/next_game_button.dart';
import '../../../../arcade/domain/arcade_mode.dart';
import '../../../domain/battle_duel.dart';
import 'battle_share_card.dart';
import 'matchup_row.dart';

/// Overall winner and all matchups, with Next/Try again, Save, and Share
/// pinned below.
class BattleResultView extends ConsumerStatefulWidget {
  const BattleResultView({
    super.key,
    required this.duels,
    required this.onRematch,
  });

  final List<BattleDuel> duels;
  final VoidCallback onRematch;

  @override
  ConsumerState<BattleResultView> createState() => _BattleResultViewState();
}

class _BattleResultViewState extends ConsumerState<BattleResultView> {
  bool _busy = false;

  Future<void> _export({required bool share}) async {
    if (_busy) return;
    setState(() => _busy = true);

    final renderer = ref.read(shareCardRendererProvider);
    final saver = ref.read(imageSaverProvider);
    final sharer = ref.read(imageSharerProvider);
    final messenger = ScaffoldMessenger.of(context);
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    String? message;

    try {
      final bytes = await renderer.renderPng(
        context,
        BattleShareCard(duels: widget.duels),
        precache: [
          for (final duel in widget.duels)
            for (final c in [duel.you, duel.rival])
              if (c.imageUrl != null) CachedNetworkImageProvider(c.imageUrl!),
        ],
      );
      final fileName = datedPngName('squad_battle', DateTime.now());
      if (share) {
        await sharer.shareImage(bytes, fileName: fileName, origin: origin);
      } else {
        final result = await saver.saveImage(
          bytes,
          name: fileName.replaceAll('.png', ''),
        );
        message = switch (result) {
          SaveImageResult.saved => 'Saved to your gallery',
          SaveImageResult.accessDenied => 'Allow photo access to save',
          SaveImageResult.noSpace => 'Not enough storage to save',
          SaveImageResult.failed => 'Could not save the card',
        };
      }
    } catch (_) {
      message = 'Could not export the card';
    }

    if (!mounted) return;
    setState(() => _busy = false);
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final outcome = matchOutcome(widget.duels);

    Widget exportButton(String label, {required bool share}) => Expanded(
      child: ArcadeButton(
        label: label,
        accent: t.arena,
        variant: ArcadeButtonVariant.outline,
        onPressed: _busy ? null : () => _export(share: share),
      ),
    );

    final won = outcome == DuelOutcome.you;
    final lost = outcome == DuelOutcome.rival;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.all(t.gutter),
            children: [
              Center(
                child: MascotAvatar(
                  size: 88,
                  mood: switch (outcome) {
                    DuelOutcome.you => MascotMood.celebrate,
                    DuelOutcome.rival => MascotMood.panic,
                    DuelOutcome.draw => MascotMood.idle,
                  },
                ),
              ),
              const SizedBox(height: 8),
              Text(
                battleHeadline(outcome),
                textAlign: TextAlign.center,
                style: text.displaySmall,
              ),
              Text(
                'YOU  ${duelWins(widget.duels, DuelOutcome.you)} — '
                '${duelWins(widget.duels, DuelOutcome.rival)}  RIVAL',
                textAlign: TextAlign.center,
                style: text.titleLarge!.tabular,
              ),
              const SizedBox(height: 12),
              ArcadeTile(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    for (final (i, duel) in widget.duels.indexed) ...[
                      if (i > 0)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: ArcadeDottedRule(),
                        ),
                      MatchupRow(duel: duel),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(t.gutter, 8, t.gutter, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              ArcadeButton(
                label: won
                    ? 'Next match'
                    : lost
                    ? 'Try again'
                    : 'Rematch',
                icon: won ? Icons.arrow_forward_rounded : Icons.replay_rounded,
                accent: t.arena,
                onPressed: widget.onRematch,
              ),
              NextGameButton(
                current: ArcadeMode.squadBuilder,
                accent: t.arena,
                // The battle is a raw route above the auction screen.
                beforeNavigate: () => Navigator.of(context).pop(),
              ),
              Row(
                spacing: 8,
                children: [
                  exportButton('Save', share: false),
                  exportButton('Share', share: true),
                ],
              ),
              ArcadeButton(
                label: 'Back to Lobby',
                accent: t.arena,
                variant: ArcadeButtonVariant.outline,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

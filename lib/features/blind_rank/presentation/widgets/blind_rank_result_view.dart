import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/next_game_button.dart';
import '../../../arcade/domain/arcade_mode.dart';
import '../../domain/blind_rank_item.dart';
import 'blind_top5_card.dart';
import 'card_export_buttons.dart';

/// End state: 1-tap Next, card preview (same widget as the export),
/// Save + Share.
class BlindRankResultView extends StatelessWidget {
  const BlindRankResultView({
    super.key,
    required this.kind,
    required this.ranking,
    required this.onReplay,
  });

  final BlindRankKind kind;
  final List<BlindRankItem> ranking;
  final VoidCallback onReplay;

  static const double previewHeight = 320;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final card = BlindTop5Card(kind: kind, ranking: ranking);

    return ListView(
      key: const Key('blind-rank-result'),
      padding: EdgeInsets.fromLTRB(t.gutter, 8, t.gutter, t.gutter),
      children: [
        Text('LOCKED IN!', style: context.arcadeText.headlineMedium),
        const SizedBox(height: 12),
        ArcadeButton(
          key: const Key('blind-rank-replay'),
          label: 'Play Again',
          icon: Icons.refresh_rounded,
          accent: t.blindRank,
          onPressed: onReplay,
        ),
        const SizedBox(height: 12),
        NextGameButton(current: ArcadeMode.blindRank, accent: t.blindRank),
        const SizedBox(height: 16),
        SizedBox(
          height: previewHeight,
          child: Center(
            child: Container(
              // Padding keeps the card from painting over its outline.
              padding: EdgeInsets.all(t.borderWidth),
              decoration: BoxDecoration(
                color: t.canvas,
                border: t.outline,
                boxShadow: t.hardShadow,
              ),
              child: FittedBox(child: ShareCardFrame(child: card)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        CardExportButtons(
          card: card,
          filePrefix: 'blind_top5',
          accent: t.blindRank,
        ),
      ],
    );
  }
}

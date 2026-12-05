import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/next_game_button.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../../core/ui/arcade_section_title.dart';
import '../../../arcade/domain/arcade_mode.dart';
import '../../../blind_rank/presentation/widgets/card_export_buttons.dart';
import '../../application/connections_controller.dart';
import 'connections_result_hero.dart';
import 'connections_share_card.dart';
import 'group_banner.dart';

/// End state: result, every group (missed ones marked), then the share card
/// with Save + Share.
class ConnectionsResultView extends ConsumerWidget {
  const ConnectionsResultView({super.key, required this.session});

  final ConnectionsSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final board = session.board;
    final streak = ref
        .watch(arcadeStateControllerProvider)
        .bonus(ArcadeMode.connections.name)
        .streak;
    final card = ConnectionsShareCard(
      rows: board.shareRows(session.solution ?? board.solved),
      won: board.won,
      mistakes: board.mistakes,
      puzzleNumber: session.puzzle!.number,
      dateKey: session.dateKey,
      streak: streak,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, t.gutter),
            children: [
              ConnectionsResultHero(board: board),
              const SizedBox(height: 16),
              GroupBannerList(
                puzzle: session.puzzle!,
                groups: board.solved,
                missed: session.missedGroups,
              ),
              const SizedBox(height: 18),
              const ArcadeSectionTitle('Share card'),
              const SizedBox(height: 16),
              Center(
                child: SizedBox(
                  height: 420,
                  child: AspectRatio(
                    aspectRatio: 9 / 16,
                    child: Container(
                      foregroundDecoration: BoxDecoration(
                        borderRadius: t.borderRadius,
                        border: t.outline,
                      ),
                      decoration: BoxDecoration(borderRadius: t.borderRadius),
                      clipBehavior: Clip.antiAlias,
                      child: FittedBox(child: ShareCardFrame(child: card)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              CardExportButtons(
                card: card,
                filePrefix: 'connections',
                accent: t.connections,
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(t.gutter, 8, t.gutter, 12),
          child: NextGameButton(
            current: ArcadeMode.connections,
            accent: t.connections,
          ),
        ),
      ],
    );
  }
}

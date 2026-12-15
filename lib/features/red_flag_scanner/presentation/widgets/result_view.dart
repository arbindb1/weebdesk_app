import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/next_game_button.dart';
import '../../../arcade/domain/arcade_mode.dart';
import '../../../community/domain/share_post_type.dart';
import '../../../community/presentation/share/share_to_community_sheet.dart';
import '../../domain/red_flag_archetype.dart';
import '../../domain/red_flag_receipt.dart';
import '../../domain/scan_result.dart';
import 'passport_unlock_banner.dart';
import 'receipt_card.dart';
import 'red_flag_card.dart';
import 'red_flag_card_preview.dart';
import 'result_actions.dart';

/// The receipt, then Scan Again + Share to Community, with the image card
/// (Save / Share) underneath.
class ResultView extends ConsumerWidget {
  const ResultView({
    super.key,
    required this.result,
    required this.archetype,
    required this.onRestart,
  });

  final ScanResult result;
  final RedFlagArchetype archetype;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final unlocked = ref.watch(
      arcadeStateControllerProvider.select((s) => s.passport.unlocked),
    );
    final receipt = RedFlagReceipt.from(result);
    final card = RedFlagCard(result: result, archetype: archetype);

    return ListView(
      key: const Key('red-flag-result'),
      padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, 16),
      children: [
        if (unlocked) ...[
          const PassportUnlockBanner(),
          const SizedBox(height: 16),
        ],
        ReceiptCard(result: result, receipt: receipt),
        const SizedBox(height: 16),
        ArcadeButton(
          key: const Key('red-flag-restart'),
          label: 'Scan Again',
          icon: Icons.refresh_rounded,
          accent: t.redFlag,
          onPressed: onRestart,
        ),
        const SizedBox(height: 12),
        ArcadeButton(
          key: const Key('red-flag-community'),
          label: 'Share to Community',
          icon: Icons.groups_rounded,
          accent: t.redFlag,
          variant: ArcadeButtonVariant.outline,
          onPressed: () => showShareToCommunitySheet(
            context,
            postType: SharePostType.redFlagReport,
            title: 'Red Flag Receipt: ${receipt.score}%',
            defaultCaption:
                'My Red Flag score is ${receipt.score}%... send help',
            metadata: receipt.toMetadata(result),
          ),
        ),
        const SizedBox(height: 12),
        NextGameButton(current: ArcadeMode.redFlagScanner, accent: t.redFlag),
        const SizedBox(height: 16),
        RedFlagCardPreview(card: card),
        const SizedBox(height: 12),
        ResultActions(
          card: card,
          characters: [for (final r in result.results) r.character],
        ),
      ],
    );
  }
}

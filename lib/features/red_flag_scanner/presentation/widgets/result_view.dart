import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../domain/red_flag_archetype.dart';
import '../../domain/scan_result.dart';
import 'character_strip.dart';
import 'passport_unlock_banner.dart';
import 'red_flag_card.dart';
import 'red_flag_meter.dart';
import 'result_actions.dart';

/// The diagnosis, with Save and Share pinned under it.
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
    final text = context.arcadeText;
    final unlocked = ref.watch(
      arcadeStateControllerProvider.select((s) => s.passport.unlocked),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (unlocked) ...[
                  const PassportUnlockBanner(),
                  const SizedBox(height: 16),
                ],
                AnimatedRedFlagMeter(value: result.meter),
                const SizedBox(height: 16),
                Text(
                  archetype.title.toUpperCase(),
                  key: const Key('red-flag-title'),
                  style: text.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(archetype.roast, style: text.bodyMedium),
                const SizedBox(height: 16),
                CharacterStrip(results: result.results),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(t.gutter, 8, t.gutter, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ResultActions(
                card: RedFlagCard(result: result, archetype: archetype),
                characters: [for (final r in result.results) r.character],
              ),
              const SizedBox(height: 12),
              ArcadeButton(
                key: const Key('red-flag-restart'),
                label: 'Scan again',
                icon: Icons.replay,
                accent: t.redFlag,
                variant: ArcadeButtonVariant.outline,
                onPressed: onRestart,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

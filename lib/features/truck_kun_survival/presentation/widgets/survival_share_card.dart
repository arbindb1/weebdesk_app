import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../../../core/ui/mascot_avatar.dart';
import '../../application/survival_controller.dart';
import '../../data/survival_pool.dart';
import '../../domain/survival_run.dart';

/// 9:16 "My Isekai Survival Log". Content is laid out for the 360x640
/// [ShareCardFrame]; wrap it there to preview or export.
class SurvivalShareCard extends StatelessWidget {
  const SurvivalShareCard({super.key, required this.run});

  final SurvivalState run;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final survived = run.end != RunEnd.defeated;
    final floorShown = run.end == RunEnd.defeated ? run.floor : run.cleared;

    return Padding(
      padding: ShareCardFrame.contentPadding,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 312,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'MY ISEKAI\nSURVIVAL LOG',
                textAlign: TextAlign.center,
                style: text.headlineMedium,
              ),
              const SizedBox(height: 12),
              MascotAvatar(
                size: 84,
                mood: survived ? MascotMood.celebrate : MascotMood.panic,
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: survived ? t.dailyDrop : t.redFlag,
                  borderRadius: t.borderRadius,
                  border: t.outline,
                  boxShadow: t.hardShadow,
                ),
                child: Text(
                  '"${run.epitaph}"',
                  textAlign: TextAlign.center,
                  style: text.titleLarge!.copyWith(fontSize: 16, height: 1.2),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _Stat(
                      label: 'FLOOR',
                      value: '$floorShown/${SurvivalPool.floors}',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Stat(label: 'SCORE', value: '${run.score}'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final c in run.loadout)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: t.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: t.ink, width: 1.5),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(c.icon, size: 14, color: t.ink),
                          const SizedBox(width: 4),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 120),
                            child: Text(
                              c.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.labelMedium!.copyWith(fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: t.borderRadius,
        border: t.outline,
      ),
      child: Column(
        children: [
          Text(label, style: text.labelSmall),
          Text(value, style: text.headlineSmall),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../domain/red_flag_archetype.dart';
import '../../domain/scan_result.dart';
import 'character_strip.dart';
import 'red_flag_meter.dart';

/// 9:16 share card. Pure: precache the avatars before export. Designed for the
/// 360x640 [ShareCardFrame].
class RedFlagCard extends StatelessWidget {
  const RedFlagCard({super.key, required this.result, required this.archetype});

  final ScanResult result;
  final RedFlagArchetype archetype;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return Padding(
      key: const Key('red-flag-card'),
      padding: ShareCardFrame.contentPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'RED FLAG SCAN',
            style: text.labelMedium!.copyWith(
              color: t.redFlag,
              letterSpacing: 1.6,
            ),
          ),
          const SizedBox(height: 12),
          RedFlagMeter(value: result.meter.toDouble()),
          const SizedBox(height: 16),
          Text(
            archetype.title.toUpperCase(),
            style: text.headlineMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Text(
              archetype.roast,
              style: text.bodyMedium,
              maxLines: 5,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          CharacterStrip(results: result.results),
        ],
      ),
    );
  }
}

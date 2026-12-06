import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/mascot_avatar.dart';
import '../../domain/red_flag_archetype.dart';
import '../../domain/scan_result.dart';
import 'red_flag_meter.dart';

/// Mascot reacting to the score, the meter, and the roast.
class RedFlagVerdict extends StatelessWidget {
  const RedFlagVerdict({
    super.key,
    required this.result,
    required this.archetype,
  });

  final ScanResult result;
  final RedFlagArchetype archetype;

  MascotMood get _mood => result.isDanger
      ? MascotMood.panic
      : result.isWholesome
      ? MascotMood.celebrate
      : MascotMood.idle;

  @override
  Widget build(BuildContext context) {
    final text = context.arcadeText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: AnimatedRedFlagMeter(value: result.meter)),
            const SizedBox(width: 12),
            MascotAvatar(
              key: const Key('red-flag-mascot'),
              mood: _mood,
              size: 64,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          archetype.title.toUpperCase(),
          key: const Key('red-flag-title'),
          style: text.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(archetype.roast, style: text.bodyMedium),
      ],
    );
  }
}

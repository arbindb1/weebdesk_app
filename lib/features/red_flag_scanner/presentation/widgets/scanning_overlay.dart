import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../application/red_flag_controller.dart';

/// The dramatic "Scanning..." beat: a bar that fills over
/// [RedFlagController.scanReveal] with a witty status line.
class ScanningOverlay extends StatelessWidget {
  const ScanningOverlay({super.key});

  static const List<String> lines = [
    'Cross-referencing villain arc...',
    'Measuring therapy budget...',
    'Counting basement doors...',
    'Consulting the council of exes...',
    'Calculating plot-armor tolerance...',
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final still = MediaQuery.disableAnimationsOf(context);

    return ColoredBox(
      key: const Key('red-flag-scanning'),
      color: t.canvas,
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(t.gutter * 1.5),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: still ? Duration.zero : RedFlagController.scanReveal,
            curve: Curves.easeInOut,
            builder: (context, progress, _) {
              final index = (progress * lines.length).floor().clamp(
                0,
                lines.length - 1,
              );
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.radar, size: 56, color: t.redFlag),
                  const SizedBox(height: 12),
                  Text(
                    'SCANNING...',
                    textAlign: TextAlign.center,
                    style: text.headlineMedium,
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: t.pillRadius,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: t.outline,
                        borderRadius: t.pillRadius,
                      ),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 18,
                        color: t.redFlag,
                        backgroundColor: t.surface,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      lines[index],
                      textAlign: TextAlign.center,
                      style: text.bodyMedium,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_button.dart';
import '../../../../../core/ui/arcade_icon_tile.dart';
import '../../../../../core/ui/arcade_pill_tag.dart';

/// "Phone on your forehead", then 3-2-1.
class CharadesReadyView extends StatelessWidget {
  const CharadesReadyView({
    super.key,
    required this.count,
    required this.offline,
    required this.accent,
    required this.onStart,
  });

  /// Null until the countdown starts.
  final int? count;
  final bool offline;
  final Color accent;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return Padding(
      padding: EdgeInsets.all(t.gutter),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ArcadeIconTile(
                icon: Icons.close_rounded,
                label: 'Quit round',
                accent: accent,
                onTap: () => Navigator.of(context).maybePop(),
              ),
              if (offline) const ArcadePillTag('Offline deck'),
            ],
          ),
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: 460,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 16,
                    children: [
                      Text(
                        'Hold phone on your forehead facing your friends!',
                        textAlign: TextAlign.center,
                        style: text.headlineLarge,
                      ),
                      if (count == null)
                        ArcadeButton(
                          key: const Key('charades-tap-start'),
                          label: 'Tap to Start',
                          icon: Icons.play_arrow_rounded,
                          accent: accent,
                          onPressed: onStart,
                        )
                      else
                        Text(
                          '$count',
                          style: text.displayLarge!.copyWith(fontSize: 120),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

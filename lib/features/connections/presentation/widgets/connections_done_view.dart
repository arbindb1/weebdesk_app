import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/next_game_button.dart';
import '../../../arcade/domain/arcade_mode.dart';
import '../../../../core/fx/combo_flame.dart';
import '../../../../core/ui/arcade_tile.dart';

/// Today's round was finished in an earlier app run.
class ConnectionsDoneView extends StatelessWidget {
  const ConnectionsDoneView({
    super.key,
    required this.streak,
    required this.bestStreak,
  });

  final int streak;
  final int bestStreak;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(t.gutter),
        child: ArcadeTile(
          key: const Key('connections-done-today'),
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: t.connections,
                    shape: BoxShape.circle,
                    border: Border.all(color: t.ink, width: t.borderWidth),
                  ),
                  child: Icon(Icons.check_rounded, size: 36, color: t.ink),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'DONE TODAY',
                textAlign: TextAlign.center,
                style: text.headlineMedium,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      'Streak $streak  ·  Best $bestStreak',
                      key: const Key('connections-done-streak'),
                      textAlign: TextAlign.center,
                      style: text.titleMedium!.tabular,
                    ),
                  ),
                  ComboFlame(combo: streak),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Sixteen new tiles drop at midnight.',
                textAlign: TextAlign.center,
                style: text.bodySmall,
              ),
              const SizedBox(height: 16),
              NextGameButton(
                current: ArcadeMode.connections,
                accent: t.connections,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

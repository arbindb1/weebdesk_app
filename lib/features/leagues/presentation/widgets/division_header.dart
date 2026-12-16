import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/league_models.dart';
import '../league_tier_style.dart';
import 'league_countdown_pill.dart';

/// Six-emblem division strip, the current division and the week countdown.
class DivisionHeader extends StatelessWidget {
  const DivisionHeader({
    super.key,
    required this.tier,
    required this.endsAt,
    required this.clock,
    this.onEnded,
  });

  final LeagueTierInfo tier;
  final DateTime endsAt;
  final DateTime Function() clock;
  final VoidCallback? onEnded;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            for (var level = 1; level <= leagueTierNames.length; level++)
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: LeagueEmblem(
                    level: level,
                    size: level == tier.level ? 54 : 38,
                    locked: level > tier.level,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          tier.name,
          style: context.arcadeText.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        LeagueCountdownPill(endsAt: endsAt, clock: clock, onEnded: onEnded),
      ],
    );
  }
}

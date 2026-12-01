import 'package:flutter/material.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/ui/arcade_button.dart';
import '../../../core/ui/arcade_screen_header.dart';
import '../../../core/ui/arcade_section_title.dart';
import '../domain/auction_models.dart';
import 'widgets/auction/auction_hud.dart';

/// Stub: shows both drafted squads. The 5v5 battle is not built yet;
/// [AuctionRoom.battleResult] holds the server's result for online matches.
class SquadBattleScreen extends StatelessWidget {
  const SquadBattleScreen({super.key, required this.room});

  final AuctionRoom room;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ArcadeScreenHeader(
              title: 'Squad Battle',
              eyebrow: 'Draft complete',
              accent: t.arena,
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.all(t.gutter),
                children: [
                  const ArcadeSectionTitle('Your squad'),
                  const SizedBox(height: 8),
                  SquadStrip(
                    label: 'Your squad',
                    picks: room.me.squad,
                    size: 44,
                  ),
                  const SizedBox(height: 16),
                  const ArcadeSectionTitle('Rival squad'),
                  const SizedBox(height: 8),
                  SquadStrip(
                    label: 'Rival squad',
                    picks: room.rival.squad,
                    size: 44,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Battle coming soon.',
                    textAlign: TextAlign.center,
                    style: context.arcadeText.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  ArcadeButton(
                    label: 'Back to Lobby',
                    accent: t.arena,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

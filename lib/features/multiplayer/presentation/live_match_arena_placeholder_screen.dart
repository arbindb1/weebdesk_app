import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/ui/arcade_button.dart';
import '../application/room_controller.dart';
import '../domain/multiplayer_models.dart';
import 'widgets/room_player_layouts.dart';

/// Phase 3B drops the real game (Poster Snipe 1v1) into this route. The room
/// stays subscribed through [roomControllerProvider], so the game can read
/// the live room from here.
class LiveMatchArenaPlaceholderScreen extends ConsumerWidget {
  const LiveMatchArenaPlaceholderScreen({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final text = context.arcadeText;
    final room = ref.watch(roomControllerProvider(code)).room;

    Future<void> leave() async {
      await ref.read(roomControllerProvider(code).notifier).leaveRoom();
      if (context.mounted) {
        context.canPop() ? context.pop() : context.go('/arcade/multiplayer');
      }
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) leave();
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(t.gutter),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 8,
                  children: [
                    Icon(Icons.sports_esports_rounded, color: t.ink),
                    Text(
                      room == null
                          ? 'LIVE MATCH'
                          : MultiplayerGame.label(room.gameType).toUpperCase(),
                      style: text.titleLarge!.copyWith(color: t.ink),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Room $code',
                  style: text.labelLarge!.copyWith(
                    color: t.inkMuted,
                    letterSpacing: 3,
                  ),
                ),
                const Spacer(),
                if (room != null) DuelLayout(room: room),
                const SizedBox(height: 24),
                Text(
                  'The match begins here soon.',
                  style: text.bodyMedium!.copyWith(color: t.inkMuted),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ArcadeButton(
                    label: 'Leave Match',
                    icon: Icons.logout_rounded,
                    accent: t.redFlag,
                    variant: ArcadeButtonVariant.outline,
                    onPressed: leave,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../mascot/presentation/widgets/mascot_avatar.dart';
import '../../domain/multiplayer_models.dart';

/// One seat: mascot, name, level / rank, Elo, host crown and ready state.
class ArenaPlayerCard extends StatelessWidget {
  const ArenaPlayerCard({
    super.key,
    required this.player,
    this.avatarSize = 84,
    this.compact = false,
  });

  final GameRoomPlayer player;
  final double avatarSize;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final ready = player.isReady;
    final glow = ready ? t.blindRank : t.divider;
    return Semantics(
      label:
          '${player.displayName}, level ${player.level}, '
          '${ready ? 'ready' : 'not ready'}${player.isHost ? ', host' : ''}',
      child: Container(
        padding: EdgeInsets.all(compact ? 8 : 12),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(t.radius),
          border: Border.all(color: t.ink, width: t.borderWidth),
          boxShadow: ready
              ? [BoxShadow(color: glow, blurRadius: 14, spreadRadius: 1)]
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                MascotAvatar(
                  loadout: player.mascotLoadout,
                  size: avatarSize,
                  circular: true,
                ),
                if (player.isHost)
                  Positioned(
                    top: -8,
                    right: -4,
                    child: Icon(
                      Icons.workspace_premium_rounded,
                      color: t.dailyDrop,
                      size: 24,
                      semanticLabel: 'Host',
                    ),
                  ),
                if (!player.isConnected)
                  Positioned(
                    bottom: 0,
                    child: Icon(
                      Icons.wifi_off_rounded,
                      size: 18,
                      color: t.inkMuted,
                    ),
                  ),
              ],
            ),
            Text(
              player.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: (compact ? text.labelLarge : text.titleMedium)!.copyWith(
                color: t.ink,
              ),
            ),
            if (!compact)
              Text(
                'Lv. ${player.level} • ${player.rankTier}',
                style: text.bodySmall!.copyWith(color: t.inkMuted),
              ),
            Text(
              '${player.eloRating} Elo',
              style: text.labelMedium!.copyWith(color: t.ink),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                Icon(
                  ready
                      ? Icons.check_circle_rounded
                      : Icons.hourglass_empty_rounded,
                  size: 16,
                  color: ready ? t.ink : t.inkMuted,
                ),
                Text(
                  ready ? 'READY' : 'WAITING',
                  style: text.labelSmall!.copyWith(
                    color: ready ? t.ink : t.inkMuted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Empty seat that gently pulses until someone joins.
class WaitingSlot extends StatefulWidget {
  const WaitingSlot({super.key, this.label = 'Waiting for player…'});

  final String label;

  @override
  State<WaitingSlot> createState() => _WaitingSlotState();
}

class _WaitingSlotState extends State<WaitingSlot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Opacity(
        opacity: 0.5 + 0.5 * _c.value,
        child: Container(
          padding: const EdgeInsets.all(12),
          constraints: const BoxConstraints(minHeight: 150),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(t.radius),
            border: Border.all(color: t.inkMuted, width: t.borderWidth),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              Icon(Icons.person_add_alt_1_rounded, color: t.inkMuted, size: 36),
              Text(
                widget.label,
                textAlign: TextAlign.center,
                style: text.labelMedium!.copyWith(color: t.inkMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

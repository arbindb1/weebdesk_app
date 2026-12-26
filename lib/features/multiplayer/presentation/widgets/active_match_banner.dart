import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../application/active_room_provider.dart';
import '../../data/multiplayer_repository.dart';
import '../../domain/multiplayer_models.dart';
import '../room_routes.dart';

/// Hub banner for an unfinished room, with Rejoin (and Leave while waiting).
class ActiveMatchBanner extends ConsumerStatefulWidget {
  const ActiveMatchBanner({super.key});

  @override
  ConsumerState<ActiveMatchBanner> createState() => _ActiveMatchBannerState();
}

class _ActiveMatchBannerState extends ConsumerState<ActiveMatchBanner> {
  bool _leaving = false;

  Future<void> _rejoin(GameRoom room) async {
    await context.push(routeForRoom(room));
    if (mounted) ref.invalidate(activeRoomProvider);
  }

  Future<void> _leave(GameRoom room) async {
    setState(() => _leaving = true);
    try {
      await ref.read(multiplayerRepositoryProvider).leaveRoom(room.code);
      ref.invalidate(activeRoomProvider);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
    }
    if (mounted) setState(() => _leaving = false);
  }

  @override
  Widget build(BuildContext context) {
    final room = ref.watch(activeRoomProvider).valueOrNull;
    if (room == null) return const SizedBox.shrink();
    final t = context.arcade;
    final text = context.arcadeText;
    final waiting = room.status == RoomStatus.waiting;
    return Padding(
      padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, 14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: t.dailyDrop,
          borderRadius: t.borderRadius,
          border: t.outline,
          boxShadow: t.hardShadow,
        ),
        child: Row(
          spacing: 10,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    MultiplayerGame.label(room.gameType),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall!.copyWith(
                      color: t.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        '#${room.code}',
                        style: text.labelLarge!.copyWith(
                          color: t.ink,
                          letterSpacing: 2,
                        ),
                      ),
                      _StatusChip(
                        label: waiting
                            ? 'Waiting in Lobby'
                            : 'Match In Progress',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (waiting)
              ArcadeButton(
                label: 'Leave',
                accent: t.surface,
                variant: ArcadeButtonVariant.outline,
                loading: _leaving,
                onPressed: _leaving ? null : () => _leave(room),
              ),
            ArcadeButton(
              label: 'Rejoin',
              accent: t.blindRank,
              onPressed: _leaving ? null : () => _rejoin(room),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: t.pillRadius,
        border: Border.all(color: t.ink, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          label,
          style: context.arcadeText.labelMedium!.copyWith(color: t.ink),
        ),
      ),
    );
  }
}

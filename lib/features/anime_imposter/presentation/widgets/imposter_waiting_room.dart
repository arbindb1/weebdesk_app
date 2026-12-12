import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../application/imposter_room_controller.dart';
import '../../domain/imposter_models.dart';
import 'imposter_widgets.dart';

/// Lobby of an online room: big copyable code, live player chips, host start.
class ImposterWaitingRoom extends ConsumerWidget {
  const ImposterWaitingRoom({super.key, required this.room});

  final ImposterRoom room;

  static const int minPlayers = 3;
  static const int maxPlayers = 8;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final text = context.arcadeText;
    final state = ref.watch(imposterRoomControllerProvider);
    final count = room.players.length;
    final canStart = room.isHost && count >= minPlayers && count <= maxPlayers;

    return ListView(
      padding: EdgeInsets.fromLTRB(t.gutter, 12, t.gutter, 32),
      children: [
        ArcadeTile(
          filled: true,
          accent: imposterAccent(context),
          onTap: () {
            Clipboard.setData(ClipboardData(text: room.code));
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Room code copied')),
            );
          },
          semanticLabel: 'Copy room code ${room.code}',
          child: Column(
            children: [
              Text('ROOM CODE · TAP TO COPY', style: text.labelMedium),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  room.code,
                  style: text.displayMedium!.copyWith(letterSpacing: 8),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${room.clueRounds} clue round${room.clueRounds == 1 ? '' : 's'}'
                '${room.hasHint ? ' · hint on' : ''}',
                style: text.bodySmall!.copyWith(color: t.ink),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text('PLAYERS $count/$maxPlayers', style: text.labelSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in room.players)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: p.id == room.meId ? t.dailyDrop : t.surface,
                  borderRadius: t.pillRadius,
                  border: t.outline,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 130),
                  child: Text(
                    p.id == room.hostId ? '👑 ${p.name}' : p.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelLarge,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        if (room.isHost)
          ArcadeButton(
            label: 'Start Game ($minPlayers–$maxPlayers players)',
            accent: t.blindRank,
            icon: Icons.play_arrow_rounded,
            loading: state.busy,
            onPressed: canStart
                ? () => ref.read(imposterRoomControllerProvider.notifier).start()
                : null,
          )
        else
          Center(
            child: Text('Waiting for the host to start…', style: text.titleMedium),
          ),
        if (room.isHost && count < minPlayers)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Need ${minPlayers - count} more player${minPlayers - count == 1 ? '' : 's'}.',
              textAlign: TextAlign.center,
              style: text.bodySmall,
            ),
          ),
        if (state.error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              state.error!,
              textAlign: TextAlign.center,
              style: text.titleMedium!.copyWith(color: t.slashRed),
            ),
          ),
      ],
    );
  }
}

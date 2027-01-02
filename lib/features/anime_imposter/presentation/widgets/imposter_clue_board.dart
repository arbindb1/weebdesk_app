import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/imposter_models.dart';
import 'imposter_widgets.dart';

/// Players in speaking order with their 1-word bubbles per cycle.
class ImposterClueBoard extends StatelessWidget {
  const ImposterClueBoard({super.key, required this.room});

  final ImposterRoom room;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 8,
      children: [
        for (final p in room.players)
          _PlayerRow(
            room: room,
            player: p,
            active:
                room.phase == ImposterPhase.clues && room.turnPlayerId == p.id,
          ),
      ],
    );
  }
}

class _PlayerRow extends StatelessWidget {
  const _PlayerRow({
    required this.room,
    required this.player,
    required this.active,
  });

  final ImposterRoom room;
  final ImposterPlayer player;
  final bool active;

  String? _word(int cycle) {
    for (final c in room.clues) {
      if (c.playerId == player.id && c.cycle == cycle) return c.word;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: BoxDecoration(
        color: active ? t.dailyDrop : t.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: t.ink, width: active ? 3 : t.borderWidth),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  player.id == room.meId ? '${player.name} (you)' : player.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium,
                ),
              ),
              for (var cycle = 1; cycle <= room.clueRounds; cycle++) ...[
                const SizedBox(width: 6),
                _slot(context, _word(cycle)),
              ],
            ],
          ),
          if (active && room.turnEndsAt != null) ...[
            const SizedBox(height: 6),
            ImposterTurnBar(endsAt: room.turnEndsAt!),
          ],
        ],
      ),
    );
  }

  Widget _slot(BuildContext context, String? word) {
    if (word != null) return WordBubble(word: word);
    final t = context.arcade;
    return Container(
      width: 44,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: t.divider, width: t.borderWidth),
      ),
      child: Text('…', style: context.arcadeText.labelSmall),
    );
  }
}

/// Countdown bar driven by the server's `turn_ends_at`.
class ImposterTurnBar extends StatefulWidget {
  const ImposterTurnBar({
    super.key,
    required this.endsAt,
    this.seconds = turnSeconds,
  });

  final DateTime endsAt;

  /// Full length of the bar.
  final int seconds;

  static const int turnSeconds = 25;
  static const int voteSeconds = 30;

  @override
  State<ImposterTurnBar> createState() => _ImposterTurnBarState();
}

class _ImposterTurnBarState extends State<ImposterTurnBar> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(milliseconds: 200),
      (_) => mounted ? setState(() {}) : null,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final left = widget.endsAt.difference(DateTime.now()).inMilliseconds / 1000;
    final fraction = (left / widget.seconds).clamp(0.0, 1.0);
    final urgent = left <= 5;
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 8,
              backgroundColor: t.surface,
              color: urgent ? t.slashRed : t.ink,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${left.clamp(0, 99).ceil()}s',
          style: context.arcadeText.labelMedium!.tabular,
        ),
      ],
    );
  }
}

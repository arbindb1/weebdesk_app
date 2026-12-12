import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../domain/imposter_models.dart';

/// 2-column suspect grid. Own card is disabled; a tap locks the vote in.
class ImposterVoteGrid extends StatefulWidget {
  const ImposterVoteGrid({super.key, required this.room, required this.onVote});

  final ImposterRoom room;
  final ValueChanged<int> onVote;

  @override
  State<ImposterVoteGrid> createState() => _ImposterVoteGridState();
}

class _ImposterVoteGridState extends State<ImposterVoteGrid> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final room = widget.room;
    final locked = _picked != null || room.iVoted;
    return ListView(
      padding: EdgeInsets.fromLTRB(t.gutter, 8, t.gutter, 32),
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: t.dailyDrop,
              borderRadius: t.pillRadius,
              border: t.outline,
            ),
            child: Text(
              '${room.votesIn}/${room.players.length} voted',
              style: text.labelLarge!.tabular,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          locked ? 'Vote locked in. Waiting for the rest…' : 'Who is the Imposter?',
          textAlign: TextAlign.center,
          style: text.titleMedium,
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.7,
          children: [
            for (final p in room.players)
              ArcadeTile(
                filled: _picked == p.id,
                accent: t.redFlag,
                enabled: p.id != room.meId && !locked,
                semanticLabel: 'Vote ${p.name}',
                padding: const EdgeInsets.all(8),
                onTap: () {
                  setState(() => _picked = p.id);
                  widget.onVote(p.id);
                },
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        p.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: text.titleMedium,
                      ),
                      if (p.id == room.meId) Text('(you)', style: text.bodySmall),
                      if (_picked == p.id) const Icon(Icons.lock_rounded, size: 16),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

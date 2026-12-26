import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../mascot/presentation/widgets/mascot_avatar.dart';
import '../../../domain/multiplayer_models.dart';
import '../../domain/poster_snipe_models.dart';

/// 2x2 option grid. Locks on tap; on reveal marks the answer and both picks.
class AnswerPanel extends StatelessWidget {
  const AnswerPanel({super.key, required this.s, required this.onPick});

  final PosterSnipeMatchState s;
  final void Function(Object? optionId) onPick;

  @override
  Widget build(BuildContext context) {
    final options = s.activeRound?.options ?? const <PosterSnipeOption>[];
    final reveal = s.phase == PosterSnipePhase.roundReveal
        ? s.lastReveal
        : null;
    final room = s.room!;
    final opp = room.opponent;
    final oppPick = reveal?.answers[opp?.progressionId]?.optionId;
    final canTap =
        s.phase == PosterSnipePhase.roundActive && s.mySelectedOptionId == null;

    Widget tile(PosterSnipeOption o) {
      final mine = sameOption(s.mySelectedOptionId, o.id);
      final correct =
          reveal != null && sameOption(reveal.correctOptionId, o.id);
      final wrongMine = reveal != null && mine && !correct;
      return _OptionTile(
        title: o.title,
        state: correct
            ? _TileState.correct
            : wrongMine
            ? _TileState.wrong
            : mine
            ? _TileState.locked
            : _TileState.idle,
        dimmed: (!canTap && !mine && !correct) && reveal == null,
        opponent: sameOption(oppPick, o.id) ? opp : null,
        onTap: canTap
            ? () {
                HapticFeedback.selectionClick();
                onPick(o.id);
              }
            : null,
      );
    }

    final rows = <Widget>[];
    for (var i = 0; i < options.length; i += 2) {
      rows.add(
        Row(
          spacing: 8,
          children: [
            Expanded(child: tile(options[i])),
            Expanded(
              child: i + 1 < options.length
                  ? tile(options[i + 1])
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );
    }
    return Column(spacing: 8, mainAxisSize: MainAxisSize.min, children: rows);
  }
}

enum _TileState { idle, locked, correct, wrong }

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.title,
    required this.state,
    required this.dimmed,
    required this.opponent,
    required this.onTap,
  });

  final String title;
  final _TileState state;
  final bool dimmed;
  final GameRoomPlayer? opponent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final fill = switch (state) {
      _TileState.correct => ArcadePalette.blindRank,
      _TileState.wrong => ArcadePalette.redFlag,
      _TileState.locked => t.malClash,
      _TileState.idle => t.surface,
    };
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 150),
      opacity: dimmed ? 0.55 : 1,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: t.borderRadius,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: t.borderRadius,
                  border: Border.all(
                    color: state == _TileState.wrong
                        ? ArcadePalette.slashRed
                        : t.ink,
                    width: state == _TileState.locked ? 3 : t.borderWidth,
                  ),
                  boxShadow: state == _TileState.locked
                      ? [
                          BoxShadow(
                            color: t.malClash.withValues(alpha: 0.6),
                            blurRadius: 10,
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  spacing: 6,
                  children: [
                    if (state == _TileState.correct)
                      Icon(Icons.check_circle_rounded, size: 18, color: t.ink),
                    if (state == _TileState.wrong)
                      const Icon(
                        Icons.cancel_rounded,
                        size: 18,
                        color: ArcadePalette.slashRed,
                      ),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: text.labelLarge!.copyWith(
                              color: t.ink,
                              fontWeight: FontWeight.w700,
                              height: 1.15,
                            ),
                          ),
                          if (state == _TileState.locked)
                            Text(
                              'Locked In',
                              style: text.labelSmall!.copyWith(
                                color: t.ink,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (opponent != null)
            Positioned(
              top: -8,
              right: -4,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: t.ink, width: 1.5),
                ),
                child: MascotAvatar(
                  loadout: opponent!.mascotLoadout,
                  size: 20,
                  circular: true,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

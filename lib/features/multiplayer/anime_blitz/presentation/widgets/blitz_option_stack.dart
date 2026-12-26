import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../mascot/presentation/widgets/mascot_avatar.dart';
import '../../../domain/multiplayer_models.dart';
import '../../../poster_snipe/domain/poster_snipe_models.dart';
import '../../domain/anime_blitz_models.dart';

/// Four fast-tap option cards. Locks on tap; on reveal marks the correct
/// answer, a wrong pick, and the opponent's pick.
class BlitzOptionStack extends StatelessWidget {
  const BlitzOptionStack({super.key, required this.s, required this.onPick});

  final AnimeBlitzMatchState s;
  final void Function(Object? optionId) onPick;

  @override
  Widget build(BuildContext context) {
    final options = s.activeRound?.options ?? const <AnimeBlitzOption>[];
    final reveal = s.phase == PosterSnipePhase.roundReveal
        ? s.lastReveal
        : null;
    final opp = s.room?.opponent;
    final oppPick = reveal?.answers[opp?.progressionId]?.optionId;
    final canTap =
        s.phase == PosterSnipePhase.roundActive && s.mySelectedOptionId == null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        for (final o in options)
          _tile(
            o,
            canTap: canTap,
            reveal: reveal,
            opponent: sameOption(oppPick, o.id) ? opp : null,
          ),
      ],
    );
  }

  Widget _tile(
    AnimeBlitzOption o, {
    required bool canTap,
    required AnimeBlitzReveal? reveal,
    required GameRoomPlayer? opponent,
  }) {
    final mine = sameOption(s.mySelectedOptionId, o.id);
    final correct = reveal != null && sameOption(reveal.correctOptionId, o.id);
    final wrongMine = reveal != null && mine && !correct;
    return _OptionCard(
      label: o.label,
      state: correct
          ? _State.correct
          : wrongMine
          ? _State.wrong
          : mine
          ? _State.locked
          : _State.idle,
      dimmed: reveal == null && !canTap && !mine,
      opponent: opponent,
      onTap: canTap
          ? () {
              HapticFeedback.selectionClick();
              onPick(o.id);
            }
          : null,
    );
  }
}

enum _State { idle, locked, correct, wrong }

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.label,
    required this.state,
    required this.dimmed,
    required this.opponent,
    required this.onTap,
  });

  final String label;
  final _State state;
  final bool dimmed;
  final GameRoomPlayer? opponent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final fill = switch (state) {
      _State.correct => ArcadePalette.blindRank,
      _State.wrong => ArcadePalette.redFlag,
      _State.locked => t.malClash,
      _State.idle => t.surface,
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
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 50),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: t.borderRadius,
                  border: Border.all(
                    color: state == _State.wrong
                        ? ArcadePalette.slashRed
                        : t.ink,
                    width: state == _State.locked ? 3 : t.borderWidth,
                  ),
                  boxShadow: state == _State.locked
                      ? [
                          BoxShadow(
                            color: t.malClash.withValues(alpha: 0.6),
                            blurRadius: 10,
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  spacing: 8,
                  children: [
                    if (state == _State.correct)
                      Icon(Icons.check_circle_rounded, size: 20, color: t.ink),
                    if (state == _State.wrong)
                      const Icon(
                        Icons.cancel_rounded,
                        size: 20,
                        color: ArcadePalette.slashRed,
                      ),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall!.copyWith(
                          color: t.ink,
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                        ),
                      ),
                    ),
                    if (state == _State.locked)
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

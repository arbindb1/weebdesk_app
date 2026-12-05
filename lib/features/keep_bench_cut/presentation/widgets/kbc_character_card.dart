import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../application/kbc_controller.dart';
import '../../domain/kbc_trio.dart';
import 'kbc_portrait.dart';
import 'kbc_role_style.dart';
import 'kbc_split_bar.dart';

/// One tappable character. Keep zooms and glows, Bench settles back, Cut
/// shakes while the slash is drawn.
class KbcCharacterCard extends StatefulWidget {
  const KbcCharacterCard({
    super.key,
    required this.character,
    required this.round,
    required this.accent,
    required this.height,
    required this.portraitWidth,
    required this.onTap,
  });

  final KbcCharacter character;
  final KbcRound round;
  final Color accent;

  /// Minimum card height; larger text may grow it.
  final double height;
  final double portraitWidth;
  final VoidCallback onTap;

  static const double padding = 8;
  static const double emphasisBorder = 2.5;

  @override
  State<KbcCharacterCard> createState() => _KbcCharacterCardState();
}

class _KbcCharacterCardState extends State<KbcCharacterCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _cut = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
  );

  KbcRole? get _role => widget.round.roleOf(widget.character.id);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncCut();
  }

  @override
  void didUpdateWidget(KbcCharacterCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncCut();
  }

  void _syncCut() {
    if (_role != KbcRole.cut) {
      _cut.reset();
    } else if (MediaQuery.disableAnimationsOf(context)) {
      _cut.value = 1;
    } else if (_cut.isDismissed) {
      _cut.forward();
    }
  }

  @override
  void dispose() {
    _cut.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final role = _role;
    final round = widget.round;
    final tappable =
        !round.isRevealed && (role != null || round.nextRole != null);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);
    final emphasised = role == KbcRole.keep;

    return AnimatedScale(
      scale: switch (role) {
        KbcRole.keep => 1.04,
        KbcRole.bench => 0.97,
        _ => 1,
      },
      duration: duration,
      curve: Curves.easeOutBack,
      child: AnimatedBuilder(
        animation: _cut,
        builder: (context, _) => Transform.translate(
          // Three quick swings that die out; at rest at both ends.
          offset: Offset(
            7 * (1 - _cut.value) * math.sin(_cut.value * math.pi * 6),
            0,
          ),
          child: ArcadePressable(
            semanticLabel: _semanticLabel(role),
            onTap: tappable ? widget.onTap : null,
            dimWhenDisabled: false,
            child: AnimatedContainer(
              duration: duration,
              constraints: BoxConstraints(minHeight: widget.height),
              padding: const EdgeInsets.all(KbcCharacterCard.padding),
              decoration: BoxDecoration(
                color: switch (role) {
                  KbcRole.keep => Color.lerp(t.surface, t.blindRank, 0.28),
                  KbcRole.bench => Color.lerp(t.surface, t.arena, 0.3),
                  KbcRole.cut => t.divider,
                  null => t.surface,
                },
                border: Border.all(
                  color: t.ink,
                  width: emphasised
                      ? KbcCharacterCard.emphasisBorder
                      : t.borderWidth,
                ),
                borderRadius: t.borderRadius,
                // Gold glow outside an emerald ring marks the keeper.
                boxShadow: emphasised
                    ? [
                        BoxShadow(
                          color: t.dailyDrop,
                          blurRadius: 12,
                          spreadRadius: 6,
                        ),
                        BoxShadow(color: t.blindRank, spreadRadius: 3),
                      ]
                    : t.hardShadow,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: widget.portraitWidth,
                    height:
                        widget.height -
                        2 *
                            (KbcCharacterCard.padding +
                                KbcCharacterCard.emphasisBorder),
                    child: KbcPortrait(
                      character: widget.character,
                      accent: widget.accent,
                      role: role,
                      slashProgress: Curves.easeOut.transform(_cut.value),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Info(card: widget, role: role),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _semanticLabel(KbcRole? role) {
    final name = widget.character.name;
    final round = widget.round;
    if (round.isRevealed && role != null) {
      final split = round.stats?[widget.character.id];
      final shares = split == null
          ? ''
          : KbcRole.values
                .map((r) => ', ${split.percentFor(r)}% ${r.pastTense}')
                .join();
      return '$name, you chose ${role.label}$shares';
    }
    if (role != null) return '$name, ${role.pastTense}. Tap to undo';
    final next = round.nextRole;
    return next == null ? name : '${next.label} $name';
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.card, required this.role});

  final KbcCharacterCard card;
  final KbcRole? role;

  @override
  Widget build(BuildContext context) {
    final text = context.arcadeText;
    final round = card.round;
    final next = round.nextRole;
    final hint = role != null
        ? 'Tap to undo'
        : next != null
        ? '${next.emoji} Tap to ${next.label.toLowerCase()}'
        : '✂️ On the chopping block';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          card.character.name,
          maxLines: round.isRevealed ? 1 : 2,
          overflow: TextOverflow.ellipsis,
          style: text.titleLarge,
        ),
        Text(
          card.character.anime,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.bodySmall,
        ),
        if (round.isRevealed)
          KbcSplitBars(split: round.stats?[card.character.id], picked: role)
        else ...[
          const SizedBox(height: 8),
          Text(
            hint,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.labelMedium,
          ),
        ],
      ],
    );
  }
}

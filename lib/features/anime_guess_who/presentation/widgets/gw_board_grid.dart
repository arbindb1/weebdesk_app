import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../domain/guess_who_models.dart';
import 'gw_portrait.dart';

/// 4-column portrait grid that fills whatever space it is given.
class GwBoardGrid extends StatelessWidget {
  const GwBoardGrid({
    super.key,
    required this.board,
    required this.crossed,
    required this.delays,
    required this.mySecretId,
    required this.guessMode,
    required this.onTap,
  });

  static const int columns = 4;
  static const double gap = 6;

  final List<GwCharacter> board;
  final Set<int> crossed;
  final Map<int, int> delays;
  final int? mySecretId;
  final bool guessMode;
  final ValueChanged<GwCharacter>? onTap;

  @override
  Widget build(BuildContext context) {
    final rows = (board.length / columns).ceil();
    return Column(
      children: [
        for (var r = 0; r < rows; r++) ...[
          if (r > 0) const SizedBox(height: gap),
          Expanded(
            child: Row(
              children: [
                for (var c = 0; c < columns; c++) ...[
                  if (c > 0) const SizedBox(width: gap),
                  Expanded(child: _cell(r * columns + c)),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _cell(int i) {
    if (i >= board.length) return const SizedBox.shrink();
    final ch = board[i];
    final isCrossed = crossed.contains(ch.id);
    return GwCard(
      key: ValueKey(ch.id),
      character: ch,
      crossed: isCrossed,
      delayMs: delays[ch.id] ?? 0,
      isMine: ch.id == mySecretId,
      glow: guessMode && !isCrossed,
      onTap: onTap == null ? null : () => onTap!(ch),
    );
  }
}

/// One suspect. Crossing it plays a short flip-down then dims it.
class GwCard extends StatefulWidget {
  const GwCard({
    super.key,
    required this.character,
    required this.crossed,
    required this.delayMs,
    required this.isMine,
    required this.glow,
    required this.onTap,
  });

  final GwCharacter character;
  final bool crossed;
  final int delayMs;
  final bool isMine;
  final bool glow;
  final VoidCallback? onTap;

  @override
  State<GwCard> createState() => _GwCardState();
}

class _GwCardState extends State<GwCard> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 340),
    value: widget.crossed ? 1 : 0,
  );
  Timer? _delay;

  @override
  void didUpdateWidget(GwCard old) {
    super.didUpdateWidget(old);
    if (old.crossed == widget.crossed) return;
    _delay?.cancel();
    if (!widget.crossed) {
      _c.reverse();
    } else if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1;
    } else if (widget.delayMs > 0) {
      _delay = Timer(Duration(milliseconds: widget.delayMs), () {
        if (mounted) _c.forward();
      });
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final ch = widget.character;
    final border = widget.isMine
        ? t.dailyDrop
        : (widget.glow ? t.redFlag : null);

    return ArcadePressable(
      semanticLabel: widget.crossed ? '${ch.name}, crossed out' : ch.name,
      onTap: widget.onTap,
      dimWhenDisabled: false,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final p = _c.value;
          return Transform(
            alignment: Alignment.bottomCenter,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.004)
              ..rotateX(-0.7 * math.sin(p * math.pi)),
            child: Stack(
              fit: StackFit.expand,
              children: [
                GwPortrait(
                  url: ch.imageUrl,
                  name: ch.name,
                  radius: 8,
                  borderColor: border,
                  borderWidth: border == null ? null : 3,
                ),
                if (p > 0)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: ColoredBox(
                      color: t.ink.withValues(alpha: 0.72 * p),
                      child: Opacity(
                        opacity: p,
                        child: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: 2,
                  right: 2,
                  bottom: 2,
                  child: _NameStrip(name: ch.name),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _NameStrip extends StatelessWidget {
  const _NameStrip({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
      decoration: BoxDecoration(
        color: t.ink.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        name.split(' ').first,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: context.arcadeText.labelMedium!.copyWith(
          color: t.surface,
          fontSize: 10,
          height: 1.2,
        ),
      ),
    );
  }
}

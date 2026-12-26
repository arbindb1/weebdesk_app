import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../domain/tic_tac_toe_models.dart';
import 'ttt_mark_badge.dart';

/// Immaculate-Grid style 4x4 layout: legend corner, 3 column criteria on top,
/// 3 row criteria on the left and the 3x3 squares inside. Always fits the
/// space it is given, so the board never scrolls.
class TttBoard extends StatelessWidget {
  const TttBoard({super.key, required this.s, this.onCellTap});

  final TicTacToeMatchState s;

  /// Null makes the board read-only (final-board review).
  final ValueChanged<int>? onCellTap;

  static const double _gap = 4;
  static const double _rowHeaderW = 60;
  static const double _colHeaderH = 54;

  @override
  Widget build(BuildContext context) {
    if (!s.hasGrid) {
      return const Center(child: CircularProgressIndicator());
    }
    return LayoutBuilder(
      builder: (context, box) {
        final byW = (box.maxWidth - _rowHeaderW - 4 * _gap) / 3;
        final byH = box.maxHeight.isFinite
            ? (box.maxHeight - _colHeaderH - 4 * _gap) / 3
            : byW;
        final c = math.max(40.0, math.min(byW, byH));
        return Center(
          child: SizedBox(
            width: _rowHeaderW + 3 * c + 3 * _gap,
            height: _colHeaderH + 3 * c + 3 * _gap,
            child: Column(
              spacing: _gap,
              children: [
                SizedBox(
                  height: _colHeaderH,
                  child: Row(
                    spacing: _gap,
                    children: [
                      const SizedBox(width: _rowHeaderW, child: _Legend()),
                      for (final col in s.cols)
                        SizedBox(
                          width: c,
                          child: _CriterionChip(criterion: col),
                        ),
                    ],
                  ),
                ),
                for (var r = 0; r < 3; r++)
                  SizedBox(
                    height: c,
                    child: Row(
                      spacing: _gap,
                      children: [
                        SizedBox(
                          width: _rowHeaderW,
                          child: _CriterionChip(criterion: s.rows[r]),
                        ),
                        for (var k = 0; k < 3; k++)
                          SizedBox(
                            width: c,
                            child: TttCellTile(
                              s: s,
                              index: r * 3 + k,
                              onTap: onCellTap,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 3,
        children: [
          TttMarkBadge(mark: 'X', size: 18),
          Text('/', style: TextStyle(fontWeight: FontWeight.w900)),
          TttMarkBadge(mark: 'O', size: 18),
        ],
      ),
    );
  }
}

/// Criterion card; tap shows the full label.
class _CriterionChip extends StatelessWidget {
  const _CriterionChip({required this.criterion});

  final TicTacToeCriterion criterion;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Tooltip(
      message: criterion.label,
      triggerMode: TooltipTriggerMode.tap,
      showDuration: const Duration(seconds: 3),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: t.ink,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: t.ink, width: 2),
        ),
        child: Text(
          criterion.shortLabel,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: context.arcadeText.labelSmall!.copyWith(
            color: t.surface,
            fontWeight: FontWeight.w800,
            height: 1.1,
            fontSize: 10.5,
          ),
        ),
      ),
    );
  }
}

class TttCellTile extends StatelessWidget {
  const TttCellTile({
    super.key,
    required this.s,
    required this.index,
    this.onTap,
  });

  final TicTacToeMatchState s;
  final int index;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    final cell = s.board[index];
    final win = s.winningLine?.contains(index) ?? false;
    final missed = s.missedCellIndex == index;
    final Widget tile = cell != null
        ? _Claimed(cell: cell, win: win)
        : _Open(
            enabled: onTap != null && s.isMyTurn && !s.isSubmitting,
            muted: !s.isMyTurn || onTap == null,
            onTap: () => onTap?.call(index),
          );
    // Re-keyed per miss so each wrong guess replays the flash and shake.
    return _MissFlash(
      key: ValueKey('$index:${missed ? s.missedCellNonce : 0}'),
      active: missed && cell == null,
      child: tile,
    );
  }
}

class _Open extends StatelessWidget {
  const _Open({
    required this.enabled,
    required this.muted,
    required this.onTap,
  });

  final bool enabled;
  final bool muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final glow = enabled ? ArcadePalette.malClash : t.ink;
    return Material(
      color: muted ? t.ink.withValues(alpha: 0.07) : t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: enabled ? glow : t.ink.withValues(alpha: 0.25),
          width: enabled ? 2.5 : 1.5,
        ),
      ),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: enabled ? onTap : null,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: enabled
                ? [
                    BoxShadow(
                      color: glow.withValues(alpha: 0.55),
                      blurRadius: 8,
                    ),
                  ]
                : const [],
          ),
          child: Center(
            child: Icon(
              enabled ? Icons.add_rounded : Icons.lock_outline_rounded,
              size: enabled ? 30 : 18,
              color: enabled ? t.ink : t.ink.withValues(alpha: 0.3),
            ),
          ),
        ),
      ),
    );
  }
}

class _Claimed extends StatelessWidget {
  const _Claimed({required this.cell, required this.win});

  final TicTacToeCell cell;
  final bool win;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final color = tttMarkColor(cell.mark);
    final poster = cell.posterUrl;
    final tile = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 3),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 6)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: Stack(
          fit: StackFit.expand,
          children: [
            poster == null
                ? ColoredBox(color: t.inkMuted.withValues(alpha: 0.25))
                : CachedNetworkImage(
                    imageUrl: poster,
                    fit: BoxFit.cover,
                    errorWidget: (_, _, _) =>
                        ColoredBox(color: t.inkMuted.withValues(alpha: 0.25)),
                  ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.center,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xCC000000)],
                ),
              ),
            ),
            Positioned(
              left: 4,
              right: 4,
              bottom: 3,
              child: Text(
                cell.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.arcadeText.labelSmall!.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  height: 1.05,
                  fontSize: 9.5,
                ),
              ),
            ),
            Positioned(
              top: 3,
              left: 3,
              child: TttMarkBadge(mark: cell.mark, size: 22),
            ),
          ],
        ),
      ),
    );
    return win ? _WinGlow(child: tile) : tile;
  }
}

/// Pulsing emerald/gold ring over a winning square.
class _WinGlow extends StatefulWidget {
  const _WinGlow({required this.child});

  final Widget child;

  @override
  State<_WinGlow> createState() => _WinGlowState();
}

class _WinGlowState extends State<_WinGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final color = Color.lerp(
          ArcadePalette.blindRank,
          ArcadePalette.connections,
          _c.value,
        )!;
        return DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color, width: 4),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.6 + 0.3 * _c.value),
                blurRadius: 14,
                spreadRadius: 1,
              ),
            ],
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// Brief crimson border flash plus horizontal shake.
class _MissFlash extends StatelessWidget {
  const _MissFlash({super.key, required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!active) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 650),
      builder: (_, v, child) {
        final dx = math.sin(v * math.pi * 7) * (1 - v) * 7;
        return Transform.translate(
          offset: Offset(dx, 0),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: ArcadePalette.slashRed.withValues(alpha: 1 - v),
                width: 4,
              ),
            ),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/wordle_puzzle.dart';
import 'hint_tile.dart';

/// Gap between tiles and rows.
const double kWordleGap = 6;

/// Four tiles in a row: filled hints, or empty slots when [row] is null.
/// [animate] flips the tiles in one after another.
class GuessTiles extends StatefulWidget {
  const GuessTiles({
    super.key,
    required this.row,
    required this.height,
    this.animate = false,
    this.compact = false,
  });

  final WordleRow? row;
  final double height;
  final bool animate;
  final bool compact;

  static const Duration revealDuration = Duration(milliseconds: 720);

  @override
  State<GuessTiles> createState() => _GuessTilesState();
}

class _GuessTilesState extends State<GuessTiles>
    with SingleTickerProviderStateMixin {
  late final AnimationController _reveal;

  /// Tile i turns from edge-on to flat during its slice of the reveal.
  late final List<CurvedAnimation> _flips;

  bool _checkedReveal = false;

  @override
  void initState() {
    super.initState();
    _reveal = AnimationController(
      vsync: this,
      duration: GuessTiles.revealDuration,
      value: 1,
    );
    _flips = [
      for (var i = 0; i < 4; i++)
        CurvedAnimation(
          parent: _reveal,
          curve: Interval(i * 0.2, i * 0.2 + 0.4, curve: Curves.easeOutBack),
        ),
    ];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_checkedReveal) return;
    _checkedReveal = true;
    final motion = !MediaQuery.disableAnimationsOf(context);
    if (widget.animate && widget.row != null && motion) {
      _reveal.forward(from: 0);
    }
  }

  @override
  void dispose() {
    for (final f in _flips) {
      f.dispose();
    }
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final row = widget.row;
    return SizedBox(
      height: widget.height,
      child: Row(
        spacing: kWordleGap,
        children: [
          for (var i = 0; i < 4; i++)
            Expanded(
              child: row == null
                  ? const EmptyHintTile()
                  : _flip(
                      i,
                      HintTile(hint: row.hints[i], compact: widget.compact),
                    ),
            ),
        ],
      ),
    );
  }

  Widget _flip(int i, Widget tile) {
    final curve = _flips[i];
    return AnimatedBuilder(
      animation: curve,
      builder: (context, child) {
        final v = curve.value.clamp(0.0, 1.0);
        if (v == 1) return child!;
        return Opacity(
          opacity: v == 0 ? 0 : 1,
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.002)
              ..rotateX((1 - v) * math.pi / 2),
            child: child,
          ),
        );
      },
      child: tile,
    );
  }
}

/// Guess name over its tiles; a numbered placeholder for an unused row.
class GuessRow extends StatelessWidget {
  const GuessRow({
    super.key,
    required this.index,
    required this.row,
    required this.tileHeight,
    this.animate = false,
  });

  final int index;
  final WordleRow? row;
  final double tileHeight;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final row = this.row;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Text('${index + 1}', style: text.labelSmall!.tabular),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                row?.guess.name ?? '—',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: row == null ? text.labelSmall : text.labelMedium,
              ),
            ),
            if (row?.isCorrect ?? false)
              Icon(Icons.verified_rounded, size: 14, color: t.ink),
          ],
        ),
        const SizedBox(height: 2),
        GuessTiles(
          key: ValueKey(row?.guess.id ?? 'empty-$index'),
          row: row,
          height: tileHeight,
          animate: animate,
        ),
      ],
    );
  }
}

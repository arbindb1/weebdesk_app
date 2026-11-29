import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/connections_puzzle.dart';
import 'connections_tile_view.dart';

/// Unsolved tiles, four per row. Bumping [shakeToken] shakes [shakeIds].
class TileGrid extends StatefulWidget {
  const TileGrid({
    super.key,
    required this.puzzle,
    required this.order,
    required this.selected,
    required this.onTap,
    this.shakeIds = const {},
    this.shakeToken = 0,
  });

  final ConnectionsPuzzle puzzle;
  final List<String> order;
  final List<String> selected;

  /// Null disables every tile (busy or finished).
  final ValueChanged<String>? onTap;
  final Set<String> shakeIds;
  final int shakeToken;

  static const double gap = 6;

  /// Tile height as a share of its width.
  static const double aspect = 0.9;

  static const Duration shakeDuration = Duration(milliseconds: 420);

  @override
  State<TileGrid> createState() => _TileGridState();
}

class _TileGridState extends State<TileGrid>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shake;

  @override
  void initState() {
    super.initState();
    _shake = AnimationController(vsync: this, duration: TileGrid.shakeDuration);
  }

  @override
  void didUpdateWidget(TileGrid old) {
    super.didUpdateWidget(old);
    if (widget.shakeToken != old.shakeToken &&
        !MediaQuery.disableAnimationsOf(context)) {
      _shake.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        const gap = TileGrid.gap;
        final width = (c.maxWidth - gap * (kGroupSize - 1)) / kGroupSize;
        final height = width * TileGrid.aspect;
        final rows = (widget.order.length / kGroupSize).ceil();
        return Column(
          key: const Key('connections-grid'),
          mainAxisSize: MainAxisSize.min,
          spacing: gap,
          children: [
            for (var r = 0; r < rows; r++)
              SizedBox(
                height: height,
                child: Row(
                  spacing: gap,
                  children: [
                    for (var i = r * kGroupSize; i < (r + 1) * kGroupSize; i++)
                      Expanded(
                        child: i < widget.order.length
                            ? _tile(widget.order[i])
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _tile(String id) {
    final onTap = widget.onTap;
    final tile = ConnectionsTileView(
      key: Key('connections-tile-$id'),
      title: widget.puzzle.tile(id).title,
      selected: widget.selected.contains(id),
      onTap: onTap == null ? null : () => onTap(id),
    );
    final shakes = widget.shakeIds.contains(id);
    return AnimatedBuilder(
      animation: _shake,
      builder: (context, child) {
        final v = _shake.value;
        if (!shakes || v == 0 || v == 1) return child!;
        final dx = math.sin(v * math.pi * 6) * 6 * (1 - v);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: tile,
    );
  }
}

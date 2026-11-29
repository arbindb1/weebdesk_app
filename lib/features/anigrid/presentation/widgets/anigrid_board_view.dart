import 'dart:math';

import 'package:flutter/material.dart';

import '../../domain/anigrid_board.dart';
import '../../domain/anigrid_puzzle.dart';
import 'constraint_header.dart';
import 'grid_cell_tile.dart';

/// Column headers on top, row headers on the left, 3x3 cells. Sizes itself
/// from the space it gets: cells shrink (and the board narrows) before
/// anything can overflow. Unbounded height uses a poster-like 7:10 cell.
class AniGridBoardView extends StatelessWidget {
  const AniGridBoardView({
    super.key,
    required this.puzzle,
    required this.board,
    required this.accent,
    required this.corner,
    this.busyCell,
    this.onCellTap,
  });

  final AniGridPuzzle puzzle;
  final AniGridBoard board;
  final Color accent;

  /// Fills the top-left slot, e.g. the guesses-left counter.
  final Widget corner;
  final int? busyCell;

  /// Null makes the board read-only.
  final void Function(int row, int col)? onCellTap;

  static const double gap = 6;
  static const double columnHeaderHeight = 40;

  /// Cell height / width bounds.
  static const double minAspect = 0.8;
  static const double maxAspect = 1.4;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final rowHeaderWidth = (width * 0.2).clamp(52.0, 88.0);
        var cellWidth = (width - rowHeaderWidth - gap * kGridSize) / kGridSize;
        double cellHeight;
        if (constraints.hasBoundedHeight) {
          final room =
              (constraints.maxHeight - columnHeaderHeight - gap * kGridSize) /
              kGridSize;
          cellWidth = max(24, min(cellWidth, room / minAspect));
          cellHeight = max(24, min(room, cellWidth * maxAspect));
        } else {
          cellHeight = cellWidth * maxAspect;
        }

        final rows = <Widget>[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: rowHeaderWidth,
                height: columnHeaderHeight,
                child: corner,
              ),
              for (final column in puzzle.columns) ...[
                const SizedBox(width: gap),
                SizedBox(
                  width: cellWidth,
                  height: columnHeaderHeight,
                  child: ConstraintHeader(label: column.label, accent: accent),
                ),
              ],
            ],
          ),
          for (var r = 0; r < kGridSize; r++) ...[
            const SizedBox(height: gap),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: rowHeaderWidth,
                  height: cellHeight,
                  child: ConstraintHeader(
                    label: puzzle.rows[r].label,
                    accent: accent,
                  ),
                ),
                for (var c = 0; c < kGridSize; c++) ...[
                  const SizedBox(width: gap),
                  SizedBox(
                    width: cellWidth,
                    height: cellHeight,
                    child: _cell(r, c),
                  ),
                ],
              ],
            ),
          ],
        ];

        return Column(
          key: const Key('anigrid-board'),
          mainAxisSize: MainAxisSize.min,
          children: rows,
        );
      },
    );
  }

  Widget _cell(int r, int c) {
    final index = AniGridBoard.indexOf(r, c);
    final tap = onCellTap;
    return GridCellTile(
      key: Key('anigrid-cell-$r-$c'),
      label: puzzle.cellLabel(r, c),
      placement: board.cells[index],
      busy: busyCell == index,
      closed: board.isFinished,
      onTap: tap == null || busyCell != null ? null : () => tap(r, c),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/arena_contender.dart';

/// Left-to-right knockout tree. [columns] comes from `arenaTreeColumns`:
/// each column is half the size of the one before it.
class BracketTree extends StatelessWidget {
  const BracketTree({super.key, required this.columns});

  final List<List<ArenaContender>> columns;

  static const double _joint = 12;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            (constraints.maxWidth - _joint * (columns.length - 1)) /
            columns.length;
        final leafHeight = constraints.maxHeight / columns.first.length;

        return CustomPaint(
          painter: _ConnectorPainter(
            sizes: [for (final c in columns) c.length],
            nodeWidth: width,
            joint: _joint,
            color: t.paperMuted,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _joint,
            children: [
              for (final (c, column) in columns.indexed)
                SizedBox(
                  width: width,
                  child: Column(
                    children: [
                      for (final contender in column)
                        Expanded(
                          child: Center(
                            child: SizedBox(
                              height: leafHeight - 2,
                              child: _Node(
                                title: contender.title,
                                champion: c == columns.length - 1,
                                advanced:
                                    c + 1 < columns.length &&
                                    columns[c + 1].any(
                                      (w) => w.id == contender.id,
                                    ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Node extends StatelessWidget {
  const _Node({
    required this.title,
    required this.advanced,
    required this.champion,
  });

  final String title;
  final bool advanced;
  final bool champion;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: champion ? t.arena : t.inkRaised,
        borderRadius: t.borderRadius,
        border: Border.all(
          color: advanced || champion ? t.arena : t.paperMuted,
          width: t.borderWidth,
        ),
      ),
      child: Text(
        title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: context.arcadeText.labelSmall!.copyWith(
          height: 1.1,
          color: champion ? t.ink : (advanced ? t.paper : t.paperMuted),
        ),
      ),
    );
  }
}

/// Elbow lines from each pair of slots to the slot they feed.
class _ConnectorPainter extends CustomPainter {
  const _ConnectorPainter({
    required this.sizes,
    required this.nodeWidth,
    required this.joint,
    required this.color,
  });

  final List<int> sizes;
  final double nodeWidth;
  final double joint;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    double centerY(int column, int slot) =>
        size.height * (slot + 0.5) / sizes[column];

    for (var c = 0; c + 1 < sizes.length; c++) {
      final from = c * (nodeWidth + joint) + nodeWidth;
      final middle = from + joint / 2;
      for (var slot = 0; slot < sizes[c + 1]; slot++) {
        final top = centerY(c, slot * 2);
        final bottom = centerY(c, slot * 2 + 1);
        final out = centerY(c + 1, slot);
        canvas.drawPath(
          Path()
            ..moveTo(from, top)
            ..lineTo(middle, top)
            ..lineTo(middle, bottom)
            ..lineTo(from, bottom)
            ..moveTo(middle, out)
            ..lineTo(from + joint, out),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_ConnectorPainter old) =>
      old.nodeWidth != nodeWidth || old.sizes.length != sizes.length;
}

import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_sticker.dart';
import '../../../../core/ui/arcade_tile.dart';

/// Full-width ticket for the Daily Drop: title on the left, tear-off stub on
/// the right.
class DailyTicket extends StatelessWidget {
  const DailyTicket({
    super.key,
    required this.status,
    required this.stamped,
    required this.onTap,
  });

  final String status;
  final bool stamped;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return ArcadeTile(
      accent: t.dailyDrop,
      filled: true,
      padding: EdgeInsets.zero,
      semanticLabel: "Today's Daily Drop, $status",
      enabled: onTap != null,
      onTap: onTap,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "TODAY'S\nDAILY DROP",
                        style: text.displaySmall,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: t.ink,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        status.toUpperCase(),
                        style: text.labelMedium!.copyWith(color: t.surface),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 2,
              child: CustomPaint(painter: _Perforation(t.ink)),
            ),
            SizedBox(
              width: 76,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 8,
                children: [
                  const ArcadeSticker(ArcadeStickerKind.headphones, size: 52),
                  if (stamped) Icon(Icons.check_circle, size: 20, color: t.ink),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Perforation extends CustomPainter {
  const _Perforation(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var y = 6.0; y < size.height - 6; y += 10) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 5), paint);
    }
  }

  @override
  bool shouldRepaint(_Perforation oldDelegate) => oldDelegate.color != color;
}

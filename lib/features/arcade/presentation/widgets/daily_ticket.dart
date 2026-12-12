import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_icon_frame.dart';
import '../../../../core/ui/arcade_pill_tag.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../domain/arcade_mode.dart';
import '../arcade_mode_style.dart';

/// Full-width hero ticket for today's daily mode: kicker and title on the
/// left, tear-off stub with the mode badge on the right.
class DailyTicket extends StatelessWidget {
  const DailyTicket({
    super.key,
    required this.mode,
    required this.kicker,
    required this.status,
    required this.stamped,
    required this.onTap,
    this.badge = 'DAILY',
  });

  /// Pill under the mode icon on the tear-off stub.
  final String badge;

  final ArcadeMode mode;
  final String kicker;
  final String status;
  final bool stamped;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return ArcadeTile(
      accent: mode.accent(t),
      filled: true,
      padding: EdgeInsets.zero,
      semanticLabel: '$kicker, ${mode.label}, $status',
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
                    Text(kicker, style: text.labelMedium),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        mode.label.replaceFirst(' ', '\n').toUpperCase(),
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
                  ArcadeIconFrame(
                    color: t.surface,
                    size: 52,
                    child: Icon(mode.icon, size: 28, color: t.ink),
                  ),
                  ArcadePillTag(badge),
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

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/kbc_trio.dart';
import 'kbc_slash_painter.dart';
import 'kbc_stamp.dart';

/// Ink-framed character art with the role's tint, slash, and stamp.
class KbcPortrait extends StatelessWidget {
  const KbcPortrait({
    super.key,
    required this.character,
    required this.accent,
    this.role,
    this.slashProgress = 1,
    this.forExport = false,
  });

  final KbcCharacter character;
  final Color accent;
  final KbcRole? role;
  final double slashProgress;

  /// Paints precached art in the first frame, with no fade, for PNG capture.
  final bool forExport;

  static const ColorFilter _none = ColorFilter.matrix([
    1, 0, 0, 0, 0, //
    0, 1, 0, 0, 0,
    0, 0, 1, 0, 0,
    0, 0, 0, 1, 0,
  ]);
  static const ColorFilter _sepia = ColorFilter.matrix([
    0.62, 0.35, 0.09, 0, 10, //
    0.18, 0.72, 0.08, 0, 2,
    0.14, 0.28, 0.46, 0, -8,
    0, 0, 0, 1, 0,
  ]);
  static const ColorFilter _grayscale = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, -12, //
    0.2126, 0.7152, 0.0722, 0, -12,
    0.2126, 0.7152, 0.0722, 0, -12,
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final radius = BorderRadius.circular(t.radius / 2);
    final role = this.role;

    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: accent, borderRadius: radius),
          foregroundDecoration: BoxDecoration(
            border: t.outline,
            borderRadius: radius,
          ),
          // Always filtered, so a role change never reloads the image.
          child: ColorFiltered(
            colorFilter: switch (role) {
              KbcRole.bench => _sepia,
              KbcRole.cut => _grayscale,
              _ => _none,
            },
            child: _art(context),
          ),
        ),
        if (role == KbcRole.cut)
          CustomPaint(
            painter: KbcSlashPainter(
              progress: slashProgress,
              color: t.slashRed,
              edge: t.ink,
            ),
          ),
        if (role != null)
          Positioned(
            left: 3,
            right: 3,
            bottom: 6,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: KbcStamp(role: role),
              ),
            ),
          ),
      ],
    );
  }

  Widget _art(BuildContext context) {
    final fallback = _Fallback(initials: character.initials);
    final url = character.imageUrl;
    if (url == null) return fallback;

    if (forExport) {
      return Image(
        image: CachedNetworkImageProvider(url),
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        frameBuilder: (_, child, frame, sync) =>
            sync || frame != null ? child : fallback,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      filterQuality: FilterQuality.medium,
      placeholder: (_, _) => fallback,
      errorWidget: (_, _, _) => fallback,
    );
  }
}

/// Silhouette over initials, for missing or unreachable art.
class _Fallback extends StatelessWidget {
  const _Fallback({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          children: [
            Icon(Icons.person_rounded, size: 48, color: context.arcade.ink),
            Text(initials, style: context.arcadeText.headlineMedium),
          ],
        ),
      ),
    );
  }
}

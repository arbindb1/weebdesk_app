import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

/// Top-aligned character portrait with an ink frame.
class GwPortrait extends StatelessWidget {
  const GwPortrait({
    super.key,
    required this.url,
    required this.name,
    this.radius = 10,
    this.borderColor,
    this.borderWidth,
    this.cacheWidth = 240,
  });

  final String url;
  final String name;
  final double radius;
  final Color? borderColor;
  final double? borderWidth;
  final int cacheWidth;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final r = BorderRadius.circular(radius);
    final initial = name.isEmpty ? '?' : name.characters.first.toUpperCase();
    Widget fallback() => ColoredBox(
      color: t.divider,
      child: Center(
        child: Text(initial, style: context.arcadeText.headlineSmall),
      ),
    );

    return Container(
      decoration: BoxDecoration(color: t.divider, borderRadius: r),
      foregroundDecoration: BoxDecoration(
        borderRadius: r,
        border: Border.all(
          color: borderColor ?? t.ink,
          width: borderWidth ?? t.borderWidth,
        ),
      ),
      child: ClipRRect(
        borderRadius: r,
        child: url.isEmpty
            ? fallback()
            : CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                width: double.infinity,
                height: double.infinity,
                memCacheWidth: cacheWidth,
                fadeInDuration: const Duration(milliseconds: 120),
                placeholder: (_, _) => ColoredBox(color: t.divider),
                errorWidget: (_, _, _) => fallback(),
              ),
      ),
    );
  }
}

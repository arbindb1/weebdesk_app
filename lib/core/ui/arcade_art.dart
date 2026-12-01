import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';

/// Outlined, rounded artwork with a quiet fallback when there is no image.
class ArcadeArt extends StatelessWidget {
  const ArcadeArt({super.key, required this.url, this.width, this.height});

  final String? url;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final radius = BorderRadius.circular(t.radius / 2);
    final fallback = Center(
      child: Icon(Icons.image_outlined, color: t.inkMuted),
    );

    return Container(
      width: width,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: t.surface, borderRadius: radius),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: t.outline,
      ),
      child: url == null
          ? fallback
          : CachedNetworkImage(
              imageUrl: url!,
              fit: BoxFit.cover,
              // Portraits: keep faces in frame when cropping.
              alignment: Alignment.topCenter,
              errorWidget: (_, _, _) => fallback,
            ),
    );
  }
}

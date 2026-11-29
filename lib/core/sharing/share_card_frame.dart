import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';
import 'share_watermark.dart';

/// Fixed 360x640 logical canvas for exported cards (1080x1920 at 3x).
/// Isolates the card from device text scale, direction, and theme, and
/// draws the watermark just above the story-UI bottom band.
class ShareCardFrame extends StatelessWidget {
  const ShareCardFrame({super.key, required this.child});

  final Widget child;

  static const Size logicalSize = Size(360, 640);
  static const double pixelRatio = 3.0;

  /// Story UI overlaps roughly the top and bottom 80px.
  static const double storyBand = 80;

  /// Padding a card should apply so key content clears bands and watermark.
  static const EdgeInsets contentPadding = EdgeInsets.fromLTRB(24, 88, 24, 120);

  @override
  Widget build(BuildContext context) {
    final theme = ArcadeTheme.light;
    final tokens = theme.extension<ArcadeTokens>()!;

    return MediaQuery(
      data: const MediaQueryData(
        size: logicalSize,
        devicePixelRatio: pixelRatio,
        textScaler: TextScaler.noScaling,
        disableAnimations: true,
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Theme(
          data: theme,
          child: DefaultTextStyle(
            style: theme.textTheme.bodyMedium!,
            child: SizedBox.fromSize(
              size: logicalSize,
              child: ColoredBox(
                color: tokens.canvas,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    child,
                    Positioned(
                      left: 24,
                      right: 24,
                      bottom: storyBand + 4,
                      child: Text(
                        kShareWatermarkUrl,
                        key: const Key('share-watermark'),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        style: theme.textTheme.labelMedium!.copyWith(
                          color: tokens.inkMuted,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

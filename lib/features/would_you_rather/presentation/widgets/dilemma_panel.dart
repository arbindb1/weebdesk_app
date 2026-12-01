import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_art.dart';

/// One full-bleed half of the split: art, option text, and its share once
/// revealed.
class DilemmaPanel extends StatelessWidget {
  const DilemmaPanel({
    super.key,
    required this.text,
    required this.color,
    required this.padding,
    this.imageUrl,
    this.percent,
    this.isPicked = false,
    this.onTap,
  });

  /// Below this height there is no room for art next to the text.
  static const double _minArtHeight = 200;

  final String text;
  final Color color;
  final EdgeInsets padding;
  final String? imageUrl;

  /// Null until the split is revealed.
  final int? percent;
  final bool isPicked;

  /// Null once a vote is in, so taps fall through to "next".
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final styles = context.arcadeText;

    return Semantics(
      button: onTap != null,
      selected: isPicked,
      child: Material(
        color: color,
        child: InkWell(
          onTap: onTap,
          // Without a handler, let the screen-wide detector take the tap.
          canRequestFocus: onTap != null,
          child: Padding(
            padding: padding,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final showArt =
                    imageUrl != null && constraints.maxHeight >= _minArtHeight;
                final caption = Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (percent != null)
                      Text(
                        '$percent%',
                        style: styles.displayLarge!.tabular.copyWith(
                          fontSize: showArt ? 40 : 72,
                        ),
                      ),
                    Text(
                      text.toUpperCase(),
                      textAlign: TextAlign.center,
                      maxLines: showArt ? 3 : null,
                      overflow: showArt ? TextOverflow.ellipsis : null,
                      style: showArt
                          ? styles.headlineSmall
                          : styles.headlineLarge,
                    ),
                    if (isPicked)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle, color: context.arcade.ink),
                          const SizedBox(width: 4),
                          Text('YOUR PICK', style: styles.labelLarge),
                        ],
                      ),
                  ],
                );

                if (showArt) {
                  return Column(
                    children: [
                      Expanded(
                        child: AspectRatio(
                          aspectRatio: 3 / 4,
                          child: ArcadeArt(url: imageUrl),
                        ),
                      ),
                      const SizedBox(height: 8),
                      caption,
                    ],
                  );
                }
                return Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                      width: constraints.maxWidth,
                      child: caption,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

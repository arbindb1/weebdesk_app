import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/poster_puzzle.dart';
import 'poster_art.dart';

/// 2:3 outlined poster blurred on-device. Sigma changes animate; [fromSigma]
/// sets where the first animation starts (the end-state reveal).
class BlurredPoster extends StatelessWidget {
  const BlurredPoster({
    super.key,
    required this.puzzle,
    required this.sigma,
    this.fromSigma,
    this.duration = const Duration(milliseconds: 450),
    this.onLoadError,
    this.semanticLabel = 'Blurred anime poster',
  });

  final PosterPuzzle puzzle;
  final double sigma;
  final double? fromSigma;
  final Duration duration;

  /// Called with true when the image fails, false when a retry starts.
  final ValueChanged<bool>? onLoadError;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final still = MediaQuery.disableAnimationsOf(context);

    return AspectRatio(
      aspectRatio: 2 / 3,
      child: Semantics(
        image: true,
        label: semanticLabel,
        child: Container(
          foregroundDecoration: BoxDecoration(
            borderRadius: t.borderRadius,
            border: t.outline,
          ),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: t.borderRadius,
          ),
          clipBehavior: Clip.antiAlias,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: fromSigma ?? sigma, end: sigma),
            duration: still ? Duration.zero : duration,
            curve: Curves.easeOutCubic,
            child: _PosterImage(puzzle: puzzle, onLoadError: onLoadError),
            builder: (context, value, child) => ImageFiltered(
              key: const Key('poster-blur'),
              enabled: value > 0.01,
              imageFilter: ImageFilter.blur(
                sigmaX: value,
                sigmaY: value,
                tileMode: TileMode.clamp,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _PosterImage extends StatefulWidget {
  const _PosterImage({required this.puzzle, this.onLoadError});

  final PosterPuzzle puzzle;
  final ValueChanged<bool>? onLoadError;

  @override
  State<_PosterImage> createState() => _PosterImageState();
}

class _PosterImageState extends State<_PosterImage> {
  int _attempt = 0;

  Future<void> _retry(String url) async {
    await CachedNetworkImage.evictFromCache(url);
    if (!mounted) return;
    widget.onLoadError?.call(false);
    setState(() => _attempt++);
  }

  @override
  Widget build(BuildContext context) {
    final url = widget.puzzle.imageUrl;
    if (url == null) {
      // The lettering would otherwise read out the answer.
      return ExcludeSemantics(child: PosterArt(puzzleId: widget.puzzle.id));
    }

    return CachedNetworkImage(
      key: ValueKey(_attempt),
      imageUrl: url,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      fadeInDuration: const Duration(milliseconds: 150),
      errorListener: (_) {
        if (mounted) widget.onLoadError?.call(true);
      },
      placeholder: (context, _) =>
          const Center(child: CircularProgressIndicator()),
      // Sits under the blur, so it is only a large icon and hit area.
      errorWidget: (context, _, _) => GestureDetector(
        key: const Key('poster-image-retry'),
        behavior: HitTestBehavior.opaque,
        onTap: () => _retry(url),
        child: Center(
          child: Icon(
            Icons.refresh_rounded,
            size: 96,
            color: context.arcade.ink,
          ),
        ),
      ),
    );
  }
}

import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/poster_puzzle.dart';
import 'poster_load_error.dart';

/// 2:3 manga panel holding the real poster, zoomed and blurred on-device.
/// Changes animate; [fromSigma] and [fromScale] set where the first animation
/// starts (the end-state reveal).
class BlurredPoster extends StatefulWidget {
  const BlurredPoster({
    super.key,
    required this.puzzle,
    this.sigma = 0,
    this.scale = 1,
    this.fromSigma,
    this.fromScale,
    this.duration = const Duration(milliseconds: 450),
    this.onLoadError,
    this.semanticLabel = 'Blurred anime poster',
  });

  final PosterPuzzle puzzle;
  final double sigma;
  final double scale;
  final double? fromSigma;
  final double? fromScale;
  final Duration duration;

  /// Called with true when the image fails, false when a retry starts.
  final ValueChanged<bool>? onLoadError;
  final String semanticLabel;

  @override
  State<BlurredPoster> createState() => _BlurredPosterState();
}

class _BlurredPosterState extends State<BlurredPoster> {
  int _attempt = 0;

  Future<void> _retry() async {
    await CachedNetworkImage.evictFromCache(widget.puzzle.imageUrl ?? '');
    if (!mounted) return;
    widget.onLoadError?.call(false);
    setState(() => _attempt++);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final inner = BorderRadius.circular(t.radius - 6);

    return AspectRatio(
      aspectRatio: 2 / 3,
      child: Semantics(
        image: true,
        label: widget.semanticLabel,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: t.borderRadius,
            border: t.outline,
            boxShadow: t.hardShadow,
          ),
          child: Container(
            foregroundDecoration: BoxDecoration(
              borderRadius: inner,
              border: t.outline,
            ),
            decoration: BoxDecoration(borderRadius: inner),
            clipBehavior: Clip.antiAlias,
            child: CachedNetworkImage(
              key: ValueKey('${widget.puzzle.imageUrl}#$_attempt'),
              imageUrl: widget.puzzle.imageUrl ?? '',
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              fadeInDuration: const Duration(milliseconds: 150),
              errorListener: (_) {
                if (mounted) widget.onLoadError?.call(true);
              },
              imageBuilder: (context, image) => _SniperLens(
                poster: widget,
                child: Image(
                  image: image,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
              placeholder: (context, _) =>
                  const Center(child: CircularProgressIndicator()),
              // Outside the lens, so it stays sharp and tappable.
              errorWidget: (context, _, _) => PosterLoadError(onRetry: _retry),
            ),
          ),
        ),
      ),
    );
  }
}

class _SniperLens extends StatelessWidget {
  const _SniperLens({required this.poster, required this.child});

  final BlurredPoster poster;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : poster.duration;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: poster.fromScale ?? poster.scale, end: poster.scale),
      duration: duration,
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, scale, image) => TweenAnimationBuilder<double>(
        tween: Tween(
          begin: poster.fromSigma ?? poster.sigma,
          end: poster.sigma,
        ),
        duration: duration,
        curve: Curves.easeOutCubic,
        child: ClipRect(
          child: Transform.scale(
            key: const Key('poster-zoom'),
            scale: scale,
            child: image,
          ),
        ),
        builder: (context, sigma, zoomed) => ImageFiltered(
          key: const Key('poster-blur'),
          enabled: sigma > 0.01,
          imageFilter: ImageFilter.blur(
            sigmaX: sigma,
            sigmaY: sigma,
            tileMode: TileMode.clamp,
          ),
          child: zoomed,
        ),
      ),
    );
  }
}

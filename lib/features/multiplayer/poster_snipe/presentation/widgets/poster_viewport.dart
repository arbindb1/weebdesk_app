import 'dart:ui' show ImageFilter, lerpDouble;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../domain/poster_snipe_models.dart';
import 'frame_ticker.dart';

const double _kStartScale = 2.8;
const double _kEndScale = 1.15;
const double _kStartBlur = 6.0;

/// The round poster, zoomed and blurred around its crop focus, easing into the
/// full crisp image as the round ticks down, or on reveal.
class PosterViewport extends StatefulWidget {
  const PosterViewport({super.key, required this.read});

  final PosterSnipeMatchState Function() read;

  @override
  State<PosterViewport> createState() => _PosterViewportState();
}

class _PosterViewportState extends State<PosterViewport> {
  double _lastScale = _kStartScale;
  double _lastBlur = _kStartBlur;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      decoration: BoxDecoration(
        borderRadius: t.borderRadius,
        border: t.outline,
        boxShadow: t.hardShadow,
        color: t.surface,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(t.radius - t.borderWidth),
        child: FrameTicker(builder: _frame),
      ),
    );
  }

  Widget _frame(BuildContext context) {
    final s = widget.read();
    final round = s.activeRound;
    if (round == null || round.posterUrl.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    final focus = Alignment(
      round.cropFocus.x * 2 - 1,
      round.cropFocus.y * 2 - 1,
    );
    final revealing =
        s.phase == PosterSnipePhase.roundReveal ||
        s.phase == PosterSnipePhase.finished;

    final Widget poster;
    if (revealing) {
      final fromScale = _lastScale;
      final fromBlur = _lastBlur;
      poster = TweenAnimationBuilder<double>(
        key: ValueKey('reveal-${round.index}'),
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        builder: (_, v, _) => _Poster(
          url: round.posterUrl,
          focus: focus,
          scale: lerpDouble(fromScale, 1.0, v)!,
          blur: lerpDouble(fromBlur, 0.0, v)!,
        ),
      );
    } else {
      final p = s.phase == PosterSnipePhase.roundActive ? s.phaseProgress : 0.0;
      _lastScale = lerpDouble(_kStartScale, _kEndScale, p)!;
      _lastBlur = lerpDouble(_kStartBlur, 0.0, p)!;
      poster = _Poster(
        url: round.posterUrl,
        focus: focus,
        scale: _lastScale,
        blur: _lastBlur,
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        poster,
        if (s.phase == PosterSnipePhase.roundReveal)
          Positioned(
            left: 0,
            right: 0,
            bottom: 10,
            child: Center(child: _PointsPill(s: s)),
          ),
      ],
    );
  }
}

class _Poster extends StatelessWidget {
  const _Poster({
    required this.url,
    required this.focus,
    required this.scale,
    required this.blur,
  });

  final String url;
  final Alignment focus;
  final double scale;
  final double blur;

  @override
  Widget build(BuildContext context) {
    Widget image = Transform.scale(
      scale: scale,
      alignment: focus,
      child: CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        alignment: focus,
        fadeInDuration: Duration.zero,
        placeholder: (_, _) => const ColoredBox(color: Color(0xFFE9DDCB)),
        errorWidget: (_, _, _) => const ColoredBox(
          color: Color(0xFFE9DDCB),
          child: Center(child: Icon(Icons.broken_image_rounded)),
        ),
      ),
    );
    if (blur > 0.05) {
      image = ImageFiltered(
        imageFilter: ImageFilter.blur(
          sigmaX: blur,
          sigmaY: blur,
          tileMode: TileMode.decal,
        ),
        child: image,
      );
    }
    return SizedBox.expand(child: image);
  }
}

class _PointsPill extends StatelessWidget {
  const _PointsPill({required this.s});

  final PosterSnipeMatchState s;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final mine = s.lastReveal?.answers[s.myId];
    final gained = mine != null && mine.isCorrect;
    final String label;
    final Color color;
    if (gained) {
      label = '+${mine.pointsEarned}';
      color = ArcadePalette.blindRank;
    } else if (mine == null || !mine.answered) {
      label = 'TIME UP';
      color = ArcadePalette.dailyDrop;
    } else {
      label = 'MISS';
      color = ArcadePalette.slashRed;
    }
    Widget pill(String l, Color c) => DecoratedBox(
      decoration: BoxDecoration(
        color: c,
        borderRadius: t.pillRadius,
        border: Border.all(color: t.ink, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Text(
          l,
          style: text.titleSmall!
              .copyWith(color: t.ink, fontWeight: FontWeight.w900)
              .tabular,
        ),
      ),
    );
    return TweenAnimationBuilder<double>(
      key: ValueKey('pts-${s.lastReveal?.roundIndex}'),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutBack,
      builder: (_, v, child) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - v)),
          child: child,
        ),
      ),
      child: Wrap(
        spacing: 6,
        children: [
          pill(label, color),
          if (gained && mine.streakBonus > 0)
            pill('+${mine.streakBonus} Streak', ArcadePalette.arena),
        ],
      ),
    );
  }
}

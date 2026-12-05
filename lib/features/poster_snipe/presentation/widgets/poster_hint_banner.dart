import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/audio/arcade_sfx_service.dart';
import '../../domain/poster_puzzle.dart';
import 'poster_hint_selector.dart';

/// Compact manga pill under the poster: one unlocked hint at a time, with
/// numbered pills to reread earlier ones. A new unlock takes focus. Before the
/// first miss it shows no hint text.
class PosterHintBanner extends StatefulWidget {
  const PosterHintBanner({
    super.key,
    required this.hints,
    required this.misses,
  });

  final List<String> hints;
  final int misses;

  /// Two lines of hint text before text scaling.
  static const double textHeight = 32;

  @override
  State<PosterHintBanner> createState() => _PosterHintBannerState();
}

class _PosterHintBannerState extends State<PosterHintBanner> {
  /// An earlier hint the player went back to; null follows the newest.
  int? _picked;

  int get _unlocked => posterUnlockedHints(widget.misses, widget.hints.length);

  @override
  void didUpdateWidget(PosterHintBanner old) {
    super.didUpdateWidget(old);
    if (_unlocked > posterUnlockedHints(old.misses, old.hints.length)) {
      _picked = null;
    }
  }

  void _pick(int index) {
    playArcadeSfx(context, ArcadeSound.tap);
    setState(() => _picked = index);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final unlocked = _unlocked;
    final int? shown = unlocked == 0
        ? null
        : (_picked ?? unlocked - 1).clamp(0, unlocked - 1);
    final label = shown == null
        ? 'HINTS · LOCKED'
        : 'HINT ${shown + 1}/${kPosterHintTiers.length} · '
              '${kPosterHintTiers[shown]}';

    return Container(
      key: const Key('poster-hint-banner'),
      margin: EdgeInsets.only(right: t.offset, bottom: t.offset),
      padding: const EdgeInsets.fromLTRB(10, 4, 6, 6),
      decoration: BoxDecoration(
        color: shown == null ? t.surface : t.dailyDrop,
        borderRadius: t.borderRadius,
        border: t.outline,
        boxShadow: t.hardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 2,
        children: [
          Row(
            spacing: 6,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    label,
                    key: const Key('poster-hint-label'),
                    style: context.arcadeText.titleSmall!.tabular,
                  ),
                ),
              ),
              PosterHintSelector(
                unlocked: unlocked,
                selected: shown,
                onSelected: _pick,
              ),
            ],
          ),
          AnimatedSize(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: shown == null
                ? const SizedBox(width: double.infinity)
                : SizedBox(
                    height: MediaQuery.textScalerOf(
                      context,
                    ).scale(PosterHintBanner.textHeight),
                    child: _HintText(index: shown, text: widget.hints[shown]),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Slides and fades between hints.
class _HintText extends StatelessWidget {
  const _HintText({required this.index, required this.text});

  final int index;
  final String text;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 220),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0.12, 0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        // Scrolls only when a long server hint or large text needs it.
        child: SingleChildScrollView(
          key: ValueKey(index),
          child: SizedBox(
            width: double.infinity,
            child: Text(
              text,
              key: const Key('poster-hint-text'),
              style: context.arcadeText.labelMedium,
            ),
          ),
        ),
      ),
    );
  }
}

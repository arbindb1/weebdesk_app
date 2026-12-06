import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

/// One manga-bordered option card. Once [percent] is set, a fill bar animates
/// to the global share and the picked card gets a stamp.
class WyrOptionCard extends StatelessWidget {
  const WyrOptionCard({
    super.key,
    required this.text,
    required this.color,
    this.percent,
    this.isPicked = false,
    this.onTap,
  });

  final String text;
  final Color color;

  /// Null until the split is revealed.
  final int? percent;
  final bool isPicked;

  /// Null once a vote is in.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final styles = context.arcadeText;
    final reduce = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      button: onTap != null,
      selected: isPicked,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: t.borderRadius,
          boxShadow: t.hardShadow,
        ),
        child: Material(
          color: color,
          shape: RoundedRectangleBorder(
            borderRadius: t.borderRadius,
            side: BorderSide(color: t.ink, width: t.borderWidth),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 96),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          text.toUpperCase(),
                          textAlign: TextAlign.center,
                          style: styles.titleLarge!.copyWith(height: 1.15),
                        ),
                        if (percent != null) ...[
                          const SizedBox(height: 10),
                          _PercentBar(
                            percent: percent!,
                            duration: reduce
                                ? Duration.zero
                                : const Duration(milliseconds: 700),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (isPicked)
                  Positioned(top: 6, right: 6, child: const _PickStamp()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PercentBar extends StatelessWidget {
  const _PercentBar({required this.percent, required this.duration});

  final int percent;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: percent.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => Row(
        children: [
          Expanded(
            child: Container(
              height: 14,
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: t.pillRadius,
                border: Border.all(color: t.ink, width: t.borderWidth),
              ),
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: (value / 100).clamp(0.0, 1.0),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.ink,
                    borderRadius: t.pillRadius,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 52,
            child: Text(
              '${value.round()}%',
              textAlign: TextAlign.right,
              style: context.arcadeText.headlineSmall!.tabular,
            ),
          ),
        ],
      ),
    );
  }
}

class _PickStamp extends StatelessWidget {
  const _PickStamp();

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Transform.rotate(
      angle: 0.2,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: t.dailyDrop,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: t.ink, width: t.borderWidth),
        ),
        child: Text(
          'YOU',
          style: context.arcadeText.labelSmall!.copyWith(
            fontWeight: FontWeight.w800,
            color: t.ink,
          ),
        ),
      ),
    );
  }
}

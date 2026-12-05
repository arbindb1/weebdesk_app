import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/audio/arcade_sfx_service.dart';
import '../../../../core/ui/arcade_pressable.dart';

/// Two-column multiple choice. Titles already missed are locked out.
class PosterChoiceGrid extends StatelessWidget {
  const PosterChoiceGrid({
    super.key,
    required this.choices,
    required this.missed,
    required this.enabled,
    required this.onSelected,
  });

  final List<String> choices;
  final List<String> missed;
  final bool enabled;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        for (var row = 0; row < choices.length; row += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                for (var i = row; i < row + 2; i++)
                  Expanded(
                    child: i < choices.length
                        ? _Choice(
                            key: Key('poster-choice-$i'),
                            title: choices[i],
                            missed: missed.contains(choices[i]),
                            enabled: enabled,
                            onSelected: onSelected,
                          )
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    super.key,
    required this.title,
    required this.missed,
    required this.enabled,
    required this.onSelected,
  });

  final String title;
  final bool missed;
  final bool enabled;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final style = context.arcadeText.titleSmall!;

    return ArcadePressable(
      semanticLabel: missed ? '$title, wrong' : title,
      dimWhenDisabled: false,
      onTap: !enabled || missed
          ? null
          : () {
              playArcadeSfx(context, ArcadeSound.tap);
              onSelected(title);
            },
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        margin: EdgeInsets.only(right: t.offset, bottom: t.offset),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: missed ? t.divider : t.surface,
          borderRadius: t.borderRadius,
          border: t.outline,
          boxShadow: missed ? null : t.hardShadow,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (missed) ...[
              Icon(Icons.close_rounded, size: 16, color: t.ink),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: missed
                    ? style.copyWith(
                        color: t.inkMuted,
                        decoration: TextDecoration.lineThrough,
                      )
                    : style,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

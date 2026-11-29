import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../../anigrid/presentation/widgets/word_fit_text.dart';

/// One anime tile. Selected tiles fill with the accent and press down into
/// their shadow, so selection never relies on color alone.
class ConnectionsTileView extends StatelessWidget {
  const ConnectionsTileView({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final VoidCallback? onTap;

  static const double depth = 3;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final style = context.arcadeText.labelLarge!.copyWith(
      fontSize: 13,
      height: 1.1,
    );

    return ArcadePressable(
      semanticLabel: selected ? '$title, selected' : title,
      onTap: onTap,
      dimWhenDisabled: false,
      child: Transform.translate(
        offset: selected ? const Offset(depth, depth) : Offset.zero,
        child: Container(
          margin: const EdgeInsets.only(right: depth, bottom: depth),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: selected ? t.connections : t.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: t.ink, width: selected ? 3 : 2),
            boxShadow: selected
                ? null
                : [BoxShadow(color: t.ink, offset: const Offset(depth, depth))],
          ),
          child: WordFitText(
            title,
            style: style,
            maxLines: 5,
            textScaler: MediaQuery.textScalerOf(context),
          ),
        ),
      ),
    );
  }
}

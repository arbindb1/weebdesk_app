import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';

/// Autocomplete results: one outlined white list.
class TitleSuggestions extends StatelessWidget {
  const TitleSuggestions({
    super.key,
    required this.titles,
    required this.onSelected,
  });

  final List<String> titles;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      key: const Key('poster-suggestions'),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: t.borderRadius,
        border: t.outline,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, title) in titles.indexed) ...[
            if (i > 0) Divider(height: 1, color: t.divider),
            ArcadePressable(
              semanticLabel: title,
              onTap: () => onSelected(title),
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  title,
                  style: context.arcadeText.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

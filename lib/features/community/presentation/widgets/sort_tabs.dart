import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../domain/feed_sort.dart';

class SortTabs extends StatelessWidget {
  const SortTabs({super.key, required this.selected, required this.onChanged});

  final FeedSort selected;
  final ValueChanged<FeedSort> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;

    return Padding(
      padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, 12),
      child: Row(
        spacing: 8,
        children: [
          for (final sort in FeedSort.values)
            Expanded(
              child: Semantics(
                selected: selected == sort,
                child: ArcadeButton(
                  key: Key('sort-${sort.name}'),
                  label: sort.label,
                  accent: t.tierList,
                  variant: selected == sort
                      ? ArcadeButtonVariant.filled
                      : ArcadeButtonVariant.outline,
                  onPressed: () => onChanged(sort),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

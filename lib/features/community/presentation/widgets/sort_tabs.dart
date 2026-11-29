import 'package:flutter/material.dart';

import '../../domain/feed_sort.dart';

class SortTabs extends StatelessWidget {
  const SortTabs({super.key, required this.selected, required this.onChanged});

  final FeedSort selected;
  final ValueChanged<FeedSort> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          for (final sort in FeedSort.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                key: Key('sort-${sort.name}'),
                label: Text(sort.label),
                selected: selected == sort,
                onSelected: (_) => onChanged(sort),
              ),
            ),
        ],
      ),
    );
  }
}

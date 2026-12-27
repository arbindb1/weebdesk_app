import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_button.dart';
import '../../../pass_the_bomb/presentation/widgets/bomb_choice_chips.dart';
import '../../application/charades_game_controller.dart';
import '../../domain/charades_deck_option.dart';

/// Server-listed categories with card counts. Falls back to the mixed deck,
/// with a retry, so a round can still start without a connection.
class CharadesDeckPicker extends ConsumerWidget {
  const CharadesDeckPicker({
    super.key,
    required this.selected,
    required this.accent,
    required this.onSelected,
  });

  final String selected;
  final Color accent;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.arcadeText;
    final decks = ref.watch(charadesDecksProvider);
    final loaded = decks.valueOrNull;
    final options = loaded == null || loaded.isEmpty
        ? const [CharadesDeckOption.mixed]
        : loaded;
    final current = options.firstWhere(
      (deck) => deck.slug == selected,
      orElse: () => options.first,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        BombChoiceChips<CharadesDeckOption>(
          values: options,
          selected: current,
          labelOf: (deck) => deck.cardCount > 0
              ? '${deck.name} · ${deck.cardCount}'
              : deck.name,
          accent: accent,
          onSelected: (deck) => onSelected(deck.slug),
        ),
        Text(current.description, style: text.bodySmall),
        if (decks.isLoading)
          Text('Loading more decks…', style: text.bodySmall)
        else if (decks.hasError) ...[
          Text("Couldn't load the other decks.", style: text.bodySmall),
          ArcadeButton(
            key: const Key('charades-decks-retry'),
            label: 'Retry',
            icon: Icons.refresh_rounded,
            accent: accent,
            variant: ArcadeButtonVariant.outline,
            onPressed: () => ref.invalidate(charadesDecksProvider),
          ),
        ],
      ],
    );
  }
}

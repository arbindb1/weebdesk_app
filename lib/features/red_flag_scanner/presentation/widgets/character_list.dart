import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/arcade_error_card.dart';
import '../../application/red_flag_controller.dart';
import '../../application/scanner_state.dart';
import 'character_row.dart';

/// Matching characters, followed by status and a "load more" action.
class CharacterList extends StatelessWidget {
  const CharacterList({
    super.key,
    required this.state,
    required this.controller,
  });

  final ScannerState state;
  final RedFlagController controller;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final visible = state.visible;
    final message =
        state.loadError ??
        (visible.isEmpty && !state.loading
            ? 'No match yet. Load more characters.'
            : null);

    return ListView.separated(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(t.gutter, 12, t.gutter, 12),
      itemCount: visible.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index < visible.length) {
          final character = visible[index];
          final picked = state.isPicked(character.id);
          return CharacterRow(
            key: Key('red-flag-character-${character.id}'),
            character: character,
            picked: picked,
            enabled: !state.isFull,
            onTap: () => picked
                ? controller.remove(character.id)
                : controller.add(character),
          );
        }
        if (state.loadError != null) {
          return ArcadeErrorCard(
            message: state.loadError!,
            accent: t.redFlag,
            retryKey: const Key('red-flag-more'),
            onRetry: state.loading ? null : controller.loadCharacters,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (message != null) ...[
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 12),
            ],
            ArcadeButton(
              key: const Key('red-flag-more'),
              label: state.loadError == null ? 'Load more' : 'Retry',
              icon: Icons.refresh_rounded,
              accent: t.redFlag,
              variant: ArcadeButtonVariant.outline,
              loading: state.loading,
              onPressed: controller.loadCharacters,
            ),
          ],
        );
      },
    );
  }
}

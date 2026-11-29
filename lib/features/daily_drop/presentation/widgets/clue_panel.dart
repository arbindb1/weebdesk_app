import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/daily_drop_puzzle.dart';

/// Revealed clues, newest last. Image clues fall back to text if they fail.
class CluePanel extends StatelessWidget {
  const CluePanel({super.key, required this.clues});

  final List<DropClue> clues;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, clue) in clues.indexed) ...[
          if (i > 0) const SizedBox(height: 12),
          _ClueTile(key: Key('clue-$i'), clue: clue),
        ],
      ],
    );
  }
}

class _ClueTile extends StatelessWidget {
  const _ClueTile({super.key, required this.clue});

  final DropClue clue;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return Container(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: t.borderRadius,
        border: Border.all(
          color: t.inkMuted.withValues(alpha: 0.3),
          width: t.borderWidth,
        ),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            clue.label.toUpperCase(),
            style: text.labelMedium!.copyWith(
              color: t.inkMuted,
              letterSpacing: 1.4,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          switch (clue.type) {
            ClueType.zoomedFrame => _ClueImage(clue: clue, zoomed: true),
            ClueType.silhouette => _ClueImage(clue: clue, zoomed: false),
            ClueType.metadata => _MetaValue(value: clue.value),
          },
        ],
      ),
    );
  }
}

class _MetaValue extends StatelessWidget {
  const _MetaValue({required this.value});

  final String? value;

  @override
  Widget build(BuildContext context) {
    return Text(
      value ?? '—',
      style: context.arcadeText.titleLarge,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _ClueImage extends StatelessWidget {
  const _ClueImage({required this.clue, required this.zoomed});

  final DropClue clue;
  final bool zoomed;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    Widget image = CachedNetworkImage(
      imageUrl: clue.imageUrl!,
      fit: zoomed ? BoxFit.cover : BoxFit.contain,
      placeholder: (_, _) => Center(
        child: CircularProgressIndicator(strokeWidth: 2, color: t.dailyDrop),
      ),
      errorWidget: (_, _, _) => Center(child: _MetaValue(value: clue.value)),
    );
    image = zoomed
        ? Transform.scale(scale: clue.zoom, child: image)
        // Fills the character's shape with a flat color.
        : ColorFiltered(
            colorFilter: ColorFilter.mode(t.ink, BlendMode.srcIn),
            child: image,
          );

    return ClipRRect(
      borderRadius: t.borderRadius,
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: ColoredBox(
          color: t.surface,
          child: Semantics(
            image: true,
            label: zoomed ? 'Zoomed-in frame' : 'Character silhouette',
            child: image,
          ),
        ),
      ),
    );
  }
}

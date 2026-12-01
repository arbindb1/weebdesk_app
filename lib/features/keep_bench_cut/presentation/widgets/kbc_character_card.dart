import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../application/kbc_controller.dart';
import '../../domain/kbc_trio.dart';
import 'kbc_button.dart';
import 'kbc_role_style.dart';
import 'kbc_split_bar.dart';

class KbcCharacterCard extends StatelessWidget {
  const KbcCharacterCard({
    super.key,
    required this.character,
    required this.round,
    required this.accent,
    required this.minHeight,
    required this.onPick,
  });

  final KbcCharacter character;
  final KbcRound round;
  final Color accent;
  final double minHeight;
  final ValueChanged<KbcRole> onPick;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final picked = round.roleOf(character.id);

    return Container(
      constraints: BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: t.surface,
        border: t.outline,
        borderRadius: t.borderRadius,
        boxShadow: t.hardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _Portrait(character: character, accent: accent),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      character.name.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.headlineSmall,
                    ),
                    Text(
                      character.anime,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (round.isRevealed && picked != null)
            KbcSplitBar(
              role: picked,
              percent: round.stats?[character.id]?.percentFor(picked),
            )
          else
            Row(
              children: [
                for (final role in KbcRole.values)
                  Expanded(
                    child: KbcButton(
                      label: role.label,
                      semanticLabel: '${role.label} ${character.name}',
                      icon: role.icon,
                      fill: role.fill(t),
                      selected: picked == role,
                      // Each role can be held by only one character.
                      onTap: round.picks[role] == null || picked == role
                          ? () => onPick(role)
                          : null,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Portrait extends StatelessWidget {
  const _Portrait({required this.character, required this.accent});

  final KbcCharacter character;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final monogram = Center(
      child: Text(character.initials, style: context.arcadeText.titleLarge),
    );
    final url = character.imageUrl;

    return Container(
      width: 72,
      height: 88,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: accent,
        borderRadius: BorderRadius.circular(t.radius / 2),
      ),
      foregroundDecoration: BoxDecoration(
        border: t.outline,
        borderRadius: BorderRadius.circular(t.radius / 2),
      ),
      child: url == null
          ? monogram
          : Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => monogram,
            ),
    );
  }
}

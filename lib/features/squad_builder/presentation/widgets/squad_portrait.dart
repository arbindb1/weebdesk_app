import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/squad_scenario.dart';

/// Square character art, falling back to initials.
class SquadPortrait extends StatelessWidget {
  const SquadPortrait({super.key, required this.character, this.size = 40});

  final SquadCharacter character;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final url = character.imageUrl;
    final fallback = Center(
      child: Text(
        character.initials,
        textScaler: TextScaler.noScaling,
        style: context.arcadeText.titleLarge,
      ),
    );

    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: t.canvas,
        borderRadius: BorderRadius.circular(t.radius / 2),
      ),
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: t.ink, width: 2),
        borderRadius: BorderRadius.circular(t.radius / 2),
      ),
      child: url == null
          ? fallback
          : Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => fallback,
            ),
    );
  }
}

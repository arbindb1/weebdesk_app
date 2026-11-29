import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';
import 'arcade_tile.dart';

/// Square 48pt icon button built on [ArcadeTile].
class ArcadeIconTile extends StatelessWidget {
  const ArcadeIconTile({
    super.key,
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ArcadeTile(
      accent: accent,
      semanticLabel: label,
      enabled: onTap != null,
      onTap: onTap,
      padding: const EdgeInsets.all(11),
      child: Icon(icon, size: 24, color: context.arcade.paper),
    );
  }
}

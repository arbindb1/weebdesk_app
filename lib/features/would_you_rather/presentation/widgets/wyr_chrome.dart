import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

/// Slim outlined 48x48 button floating over the split (back, share).
class WyrIconButton extends StatelessWidget {
  const WyrIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: t.surface,
        shape: CircleBorder(
          side: BorderSide(color: t.ink, width: t.borderWidth),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(
            dimension: 48,
            child: Icon(icon, color: t.ink),
          ),
        ),
      ),
    );
  }
}

class OrBadge extends StatelessWidget {
  const OrBadge({super.key});

  static const double size = 64;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: t.dailyDrop,
        shape: BoxShape.circle,
        border: t.outline,
        boxShadow: t.hardShadow,
      ),
      child: Text(
        'OR',
        textScaler: TextScaler.noScaling,
        style: context.arcadeText.headlineSmall,
      ),
    );
  }
}

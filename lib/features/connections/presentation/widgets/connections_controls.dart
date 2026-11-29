import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/arcade_pressable.dart';

/// Shuffle and Deselect All side by side, Submit full width below.
class ConnectionsControls extends StatelessWidget {
  const ConnectionsControls({
    super.key,
    required this.onShuffle,
    required this.onDeselectAll,
    required this.onSubmit,
    this.busy = false,
  });

  final VoidCallback? onShuffle;
  final VoidCallback? onDeselectAll;
  final VoidCallback? onSubmit;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: _ControlChip(
                key: const Key('connections-shuffle'),
                icon: Icons.shuffle_rounded,
                label: 'Shuffle',
                onTap: onShuffle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ControlChip(
                key: const Key('connections-deselect'),
                icon: Icons.deselect_rounded,
                label: 'Deselect All',
                onTap: onDeselectAll,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ArcadeButton(
          key: const Key('connections-submit'),
          label: 'Submit',
          icon: Icons.check_rounded,
          accent: t.connections,
          loading: busy,
          onPressed: onSubmit,
        ),
      ],
    );
  }
}

/// White outlined pill: icon + uppercase label, 48pt tall.
class _ControlChip extends StatelessWidget {
  const _ControlChip({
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
    return ArcadePressable(
      semanticLabel: label,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: t.ink, width: 2),
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: t.ink),
                const SizedBox(width: 6),
                Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  style: context.arcadeText.labelLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

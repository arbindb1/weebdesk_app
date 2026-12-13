import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_tile.dart';

class CharadesTiltToggle extends StatelessWidget {
  const CharadesTiltToggle({
    super.key,
    required this.value,
    required this.accent,
    required this.onChanged,
  });

  final bool value;
  final Color accent;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return ArcadeTile(
      // Switch needs a Material to paint on.
      child: Material(
        type: MaterialType.transparency,
        child: MergeSemantics(
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tilt Controls', style: text.titleMedium),
                    Text(
                      'Screen taps always work as a backup.',
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
              Switch(
                key: const Key('charades-tilt'),
                value: value,
                onChanged: onChanged,
                activeThumbColor: t.ink,
                activeTrackColor: accent,
                inactiveThumbColor: t.inkMuted,
                inactiveTrackColor: t.divider,
                trackOutlineColor: WidgetStatePropertyAll(t.ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

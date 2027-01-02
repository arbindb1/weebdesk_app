import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_tile.dart';

/// One on/off control option on the setup screen.
class CharadesControlToggle extends StatelessWidget {
  const CharadesControlToggle({
    super.key,
    required this.title,
    required this.hint,
    required this.switchKey,
    required this.value,
    required this.accent,
    required this.onChanged,
  });

  final String title;
  final String hint;
  final Key switchKey;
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
                    Text(title, style: text.titleMedium),
                    Text(hint, style: text.bodySmall),
                  ],
                ),
              ),
              Switch(
                key: switchKey,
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

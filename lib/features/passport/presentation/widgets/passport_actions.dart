import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';

/// Save + Share. Both disabled while [busy]. [onShare] gets the button's
/// global rect for the iPad share-sheet anchor.
class PassportActions extends StatelessWidget {
  const PassportActions({
    super.key,
    required this.busy,
    required this.onSave,
    required this.onShare,
    this.enabled = true,
  });

  final bool busy;

  /// False while the twin is still locked: nothing worth exporting yet.
  final bool enabled;
  final VoidCallback onSave;
  final void Function(Rect? origin) onShare;

  @override
  Widget build(BuildContext context) {
    final accent = context.arcade.dailyDrop;

    return Row(
      children: [
        Expanded(
          child: ArcadeButton(
            key: const Key('passport-save-button'),
            label: 'Save Image',
            icon: Icons.download_rounded,
            accent: accent,
            variant: ArcadeButtonVariant.outline,
            loading: busy,
            onPressed: enabled ? onSave : null,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Builder(
            builder: (buttonContext) => ArcadeButton(
              key: const Key('passport-share-button'),
              label: 'Share',
              icon: Icons.ios_share,
              accent: accent,
              loading: busy,
              onPressed: enabled
                  ? () => onShare(_globalRect(buttonContext))
                  : null,
            ),
          ),
        ),
      ],
    );
  }

  static Rect? _globalRect(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }
}

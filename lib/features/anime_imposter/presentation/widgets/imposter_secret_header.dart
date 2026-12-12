import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../domain/imposter_models.dart';
import 'imposter_widgets.dart';

/// Collapsible secret card. Hidden by default: tap the pill to pin it open,
/// or hold it to peek and let go to hide.
class ImposterSecretHeader extends StatefulWidget {
  const ImposterSecretHeader({super.key, required this.secret});

  final ImposterSecret secret;

  @override
  State<ImposterSecretHeader> createState() => _ImposterSecretHeaderState();
}

class _ImposterSecretHeaderState extends State<ImposterSecretHeader> {
  bool _pinned = false;
  bool _holding = false;

  bool get _open => _pinned || _holding;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Column(
      children: [
        GestureDetector(
          onLongPressStart: (_) {
            HapticFeedback.selectionClick();
            setState(() => _holding = true);
          },
          onLongPressEnd: (_) => setState(() => _holding = false),
          onLongPressCancel: () => setState(() => _holding = false),
          child: ArcadePressable(
            semanticLabel: _open ? 'Hide role' : 'Peek role',
            onTap: () => setState(() => _pinned = !_pinned),
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: _open ? t.dailyDrop : t.surface,
                borderRadius: t.pillRadius,
                border: t.outline,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _open ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(_open ? 'HIDE ROLE' : 'PEEK ROLE', style: text.labelLarge),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 160),
          alignment: Alignment.topCenter,
          child: _open
              ? Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: ArcadeTile(
                    padding: const EdgeInsets.all(12),
                    child: SecretCardBody(secret: widget.secret, portraitSize: 112),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

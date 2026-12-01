import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/arcade_theme.dart';
import '../audio/arcade_sfx_service.dart';
import 'arcade_pressable.dart';

enum ArcadeButtonVariant { filled, outline }

/// Chunky tactile action: a face sitting on a solid ink lip. Pressing sinks
/// the face onto the lip with a light haptic. Filled = accent face;
/// outline = cream face. Disabled rests flat (already pressed) in grey.
class ArcadeButton extends StatefulWidget {
  const ArcadeButton({
    super.key,
    required this.label,
    required this.accent,
    this.onPressed,
    this.icon,
    this.variant = ArcadeButtonVariant.filled,
    this.loading = false,
  });

  final String label;
  final Color accent;
  final VoidCallback? onPressed;
  final IconData? icon;
  final ArcadeButtonVariant variant;
  final bool loading;

  @override
  State<ArcadeButton> createState() => _ArcadeButtonState();
}

class _ArcadeButtonState extends State<ArcadeButton> {
  bool _pressed = false;

  void _onPressedChanged(bool value) {
    if (value) HapticFeedback.lightImpact();
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final disabled = widget.onPressed == null && !widget.loading;
    final sunk = _pressed || disabled;
    final lip = t.lipDepth;
    final foreground = disabled ? t.inkMuted : t.ink;
    final fill = disabled
        ? t.divider
        : (widget.variant == ArcadeButtonVariant.filled
              ? widget.accent
              : t.surface);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 70);

    return ArcadePressable(
      semanticLabel: widget.label,
      onTap: widget.loading || widget.onPressed == null
          ? null
          : () {
              playArcadeSfx(context, ArcadeSound.tap);
              widget.onPressed!();
            },
      dimWhenDisabled: false,
      scaleOnPress: false,
      onPressedChanged: _onPressedChanged,
      child: Stack(
        children: [
          Positioned.fill(
            top: lip,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: disabled ? t.inkMuted : t.ink,
                borderRadius: t.borderRadius,
              ),
            ),
          ),
          AnimatedPadding(
            duration: duration,
            curve: Curves.easeOut,
            padding: EdgeInsets.only(
              top: sunk ? lip : 0,
              bottom: sunk ? 0 : lip,
            ),
            child: _ButtonFace(
              fill: fill,
              foreground: foreground,
              label: widget.label,
              icon: widget.icon,
              loading: widget.loading,
            ),
          ),
        ],
      ),
    );
  }
}

class _ButtonFace extends StatelessWidget {
  const _ButtonFace({
    required this.fill,
    required this.foreground,
    required this.label,
    required this.icon,
    required this.loading,
  });

  final Color fill;
  final Color foreground;
  final String label;
  final IconData? icon;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final style = context.arcadeText.titleLarge!.copyWith(color: foreground);

    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: t.borderRadius,
        border: Border.all(color: foreground, width: t.borderWidth),
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (loading)
                SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: t.ink,
                  ),
                )
              else if (icon != null)
                Icon(icon, size: 22, color: foreground),
              if (loading || icon != null) const SizedBox(width: 8),
              Text(label, style: style, maxLines: 1),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Shared press behavior: scale-down, haptic, semantics, keyboard activation.
/// No ripple. Disabled when [onTap] is null.
class ArcadePressable extends StatefulWidget {
  const ArcadePressable({
    super.key,
    required this.child,
    required this.semanticLabel,
    this.onTap,
    this.dimWhenDisabled = true,
    this.scaleOnPress = true,
    this.onPressedChanged,
  });

  final Widget child;
  final String semanticLabel;
  final VoidCallback? onTap;

  /// False when the child draws its own disabled look.
  final bool dimWhenDisabled;

  /// False when the child animates its own press (e.g. a 3D lip).
  final bool scaleOnPress;

  /// Fires on press-down (true) and release/cancel (false).
  final ValueChanged<bool>? onPressedChanged;

  static const double pressedScale = 0.96;
  static const Duration downDuration = Duration(milliseconds: 80);
  static const Duration upDuration = Duration(milliseconds: 140);

  @override
  State<ArcadePressable> createState() => _ArcadePressableState();
}

class _ArcadePressableState extends State<ArcadePressable> {
  bool _pressed = false;

  bool get _enabled => widget.onTap != null;

  void _setPressed(bool value) {
    if (!_enabled || _pressed == value) return;
    setState(() => _pressed = value);
    widget.onPressedChanged?.call(value);
  }

  void _activate() {
    if (!_enabled) return;
    HapticFeedback.selectionClick();
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final scale = _pressed && !reduceMotion && widget.scaleOnPress
        ? ArcadePressable.pressedScale
        : 1.0;

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel,
      excludeSemantics: true,
      onTap: _enabled ? _activate : null,
      child: FocusableActionDetector(
        enabled: _enabled,
        mouseCursor: _enabled ? SystemMouseCursors.click : MouseCursor.defer,
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _activate();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          onTap: _enabled ? _activate : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: Opacity(
              opacity: _enabled || !widget.dimWhenDisabled ? 1 : 0.4,
              child: AnimatedScale(
                scale: scale,
                duration: reduceMotion
                    ? Duration.zero
                    : (_pressed
                          ? ArcadePressable.downDuration
                          : ArcadePressable.upDuration),
                curve: _pressed ? Curves.easeOut : Curves.easeOutBack,
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

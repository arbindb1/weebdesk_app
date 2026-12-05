import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/kbc_trio.dart';
import 'kbc_role_style.dart';

/// Role sticker over a portrait. Keep and Cut slam down; Bench slides in.
class KbcStamp extends StatelessWidget {
  const KbcStamp({super.key, required this.role});

  final KbcRole role;

  double get _tilt => switch (role) {
    KbcRole.keep => -0.16,
    KbcRole.bench => 0,
    KbcRole.cut => 0.14,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final sticker = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: role.fill(t),
        border: t.outline,
        borderRadius: BorderRadius.circular(t.radius / 3),
        boxShadow: t.hardShadow,
      ),
      child: Text(
        '${role.emoji} ${role.label.toUpperCase()}',
        maxLines: 1,
        style: context.arcadeText.titleLarge,
      ),
    );

    return TweenAnimationBuilder<double>(
      key: ValueKey(role),
      tween: Tween(begin: 0, end: 1),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 240),
      curve: role == KbcRole.bench ? Curves.easeOutCubic : Curves.easeInCubic,
      child: sticker,
      builder: (context, v, child) => switch (role) {
        KbcRole.bench => FractionalTranslation(
          translation: Offset(v - 1, 0),
          child: Opacity(opacity: v, child: child),
        ),
        _ => Transform.rotate(
          angle: _tilt * v,
          child: Transform.scale(scale: 1.7 - 0.7 * v, child: child),
        ),
      },
    );
  }
}

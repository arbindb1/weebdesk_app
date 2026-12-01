import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/kbc_trio.dart';
import 'kbc_role_style.dart';

/// "62% Kept" over a bar filled to that share, for the player's chosen role.
class KbcSplitBar extends StatelessWidget {
  const KbcSplitBar({super.key, required this.role, required this.percent});

  final KbcRole role;

  /// Null while the split is unknown.
  final int? percent;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final target = (percent ?? 0).clamp(0, 100) / 100;
    final label = '${percent ?? '–'}% ${role.pastTense}';

    return Container(
      constraints: const BoxConstraints(minHeight: 36),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: t.surface,
        border: t.outline,
        borderRadius: BorderRadius.circular(t.radius / 2),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: target),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: value,
                child: ColoredBox(color: role.fill(t)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: [
                Icon(role.icon, size: 18, color: t.ink),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.arcadeText.labelLarge!.tabular,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

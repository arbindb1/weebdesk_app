import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/kbc_trio.dart';
import 'kbc_role_style.dart';

/// A character's global Kept / Benched / Cut shares, the player's role bold.
class KbcSplitBars extends StatelessWidget {
  const KbcSplitBars({super.key, required this.split, required this.picked});

  /// Null while the split is unknown.
  final RoleSplit? split;
  final KbcRole? picked;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final role in KbcRole.values)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: _SplitBar(
              role: role,
              percent: split?.percentFor(role),
              highlighted: role == picked,
            ),
          ),
      ],
    );
  }
}

class _SplitBar extends StatelessWidget {
  const _SplitBar({
    required this.role,
    required this.percent,
    required this.highlighted,
  });

  final KbcRole role;
  final int? percent;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final style = highlighted ? text.labelMedium! : text.labelSmall!;

    return Container(
      constraints: const BoxConstraints(minHeight: 20),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: t.surface,
        border: Border.all(
          color: highlighted ? t.ink : t.divider,
          width: highlighted ? t.borderWidth : 1,
        ),
        borderRadius: BorderRadius.circular(t.radius / 3),
      ),
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          Positioned.fill(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: (percent ?? 0).clamp(0, 100) / 100),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: value,
                child: ColoredBox(color: role.fill(t)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              '${percent ?? '–'}% ${role.pastTense}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style.copyWith(color: t.ink, height: 1.15).tabular,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../domain/arcade_mode.dart';

/// Non-scrolling grid of mode cards that grows vertically inside the home
/// list, so adding modes never hides them off-screen. 2 columns on phones
/// (down to 320 wide), 3 on wide layouts.
class QuickPlayGrid extends StatelessWidget {
  const QuickPlayGrid({super.key, required this.modes, required this.cardFor});

  final List<ArcadeMode> modes;
  final Widget Function(ArcadeMode mode) cardFor;

  static const double spacing = 8;
  static const double wideBreakpoint = 560;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      key: const Key('quick-play-grid'),
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= wideBreakpoint ? 3 : 2;
        return Column(
          spacing: spacing,
          children: [
            for (var i = 0; i < modes.length; i += columns)
              Row(
                spacing: spacing,
                children: [
                  for (var c = 0; c < columns; c++)
                    Expanded(
                      child: i + c < modes.length
                          ? cardFor(modes[i + c])
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
          ],
        );
      },
    );
  }
}

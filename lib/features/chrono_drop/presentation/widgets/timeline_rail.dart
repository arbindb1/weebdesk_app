import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

/// One segment of the vertical ink line, with a node dot beside [child].
class TimelineRail extends StatelessWidget {
  const TimelineRail({super.key, required this.child, this.dotColor});

  final Widget child;

  /// No dot when null (gap rows).
  final Color? dotColor;

  static const double width = 28;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;

    return Stack(
      // Lets a fixed-height parent stretch [child] to the full row.
      fit: StackFit.passthrough,
      children: [
        Positioned(
          top: 0,
          bottom: 0,
          left: 7,
          width: t.borderWidth,
          child: ColoredBox(color: t.ink),
        ),
        if (dotColor != null)
          Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            child: Center(
              child: Container(
                width: 17,
                height: 17,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: t.ink, width: t.borderWidth),
                ),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(left: width),
          child: child,
        ),
      ],
    );
  }
}

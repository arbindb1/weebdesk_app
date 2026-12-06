import 'package:flutter/material.dart';

import '../../domain/arcade_mode.dart';

/// Two equal columns, read left to right, so the order stays obvious.
class FeaturedModeGrid extends StatelessWidget {
  const FeaturedModeGrid({
    super.key,
    required this.modes,
    required this.tileFor,
  });

  final List<ArcadeMode> modes;
  final Widget Function(ArcadeMode mode) tileFor;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 10,
      children: [
        for (var i = 0; i < modes.length; i += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                Expanded(child: tileFor(modes[i])),
                Expanded(
                  child: i + 1 < modes.length
                      ? tileFor(modes[i + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

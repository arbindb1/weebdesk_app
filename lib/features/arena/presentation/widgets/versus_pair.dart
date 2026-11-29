import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

/// Two equal halves with a VS badge on the seam: stacked when tall,
/// side by side when wide.
class VersusPair extends StatelessWidget {
  const VersusPair({super.key, required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        alignment: Alignment.center,
        children: [
          Flex(
            direction: constraints.maxWidth > constraints.maxHeight
                ? Axis.horizontal
                : Axis.vertical,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Expanded(child: first),
              Expanded(child: second),
            ],
          ),
          IgnorePointer(
            child: Container(
              width: 48,
              height: 48,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: t.arena,
                borderRadius: t.borderRadius,
                border: Border.all(color: t.ink, width: 3),
              ),
              child: FittedBox(
                child: Text(
                  'VS',
                  style: context.arcadeText.titleLarge!.copyWith(color: t.ink),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

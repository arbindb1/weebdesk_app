import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_tile.dart';

/// The prompt, as large as it can be read from across the circle. Wraps to the
/// card width first and only shrinks when it is still too tall.
class BombPromptCard extends StatelessWidget {
  const BombPromptCard(this.prompt, {super.key, this.examples = const []});

  final String prompt;

  /// Shown under the prompt while the judge is peeking.
  final List<String> examples;

  @override
  Widget build(BuildContext context) {
    return ArcadeTile(
      child: SizedBox.expand(
        child: LayoutBuilder(
          builder: (context, box) => FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: box.maxWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  Text(
                    prompt,
                    textAlign: TextAlign.center,
                    style: context.arcadeText.displayMedium,
                  ),
                  if (examples.isNotEmpty)
                    Text(
                      'e.g. ${examples.join(' · ')}',
                      textAlign: TextAlign.center,
                      style: context.arcadeText.titleMedium,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

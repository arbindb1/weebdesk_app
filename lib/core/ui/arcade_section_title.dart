import 'package:flutter/material.dart';

import '../../app/theme/arcade_theme.dart';
import 'arcade_dotted_rule.dart';

/// Rounded section label followed by a dotted perforation rule.
class ArcadeSectionTitle extends StatelessWidget {
  const ArcadeSectionTitle(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Row(
        children: [
          Flexible(
            child: Text(
              label,
              style: context.arcadeText.headlineSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(child: ArcadeDottedRule()),
        ],
      ),
    );
  }
}

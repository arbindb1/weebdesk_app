import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

/// One line: tries left, or why the last guess did not go through.
class PosterStatusLine extends StatelessWidget {
  const PosterStatusLine({super.key, required this.status, this.error});

  final String status;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (error != null) ...[
          Icon(Icons.error_outline, size: 16, color: t.ink),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            error ?? status,
            key: Key(error == null ? 'poster-status' : 'poster-error'),
            style: context.arcadeText.labelSmall!.tabular,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

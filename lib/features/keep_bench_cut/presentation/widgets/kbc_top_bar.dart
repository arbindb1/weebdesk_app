import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/arcade_theme.dart';

class KbcTopBar extends StatelessWidget {
  const KbcTopBar({super.key, required this.title, required this.status});

  final String title;
  final String status;

  @override
  Widget build(BuildContext context) {
    final text = context.arcadeText;

    return Row(
      children: [
        IconButton(
          tooltip: 'Back',
          icon: Icon(Icons.arrow_back_rounded, color: context.arcade.ink),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/arcade'),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Themed titles shrink rather than truncate on narrow phones.
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(title, maxLines: 1, style: text.headlineSmall),
              ),
              Text(
                status,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

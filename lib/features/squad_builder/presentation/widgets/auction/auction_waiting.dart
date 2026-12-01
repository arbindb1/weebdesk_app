import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_button.dart';
import '../../../../../core/ui/arcade_tile.dart';

/// Host's wait room: the copyable code until a rival joins.
class AuctionWaiting extends StatelessWidget {
  const AuctionWaiting({super.key, required this.code, required this.onLeave});

  final String code;
  final VoidCallback onLeave;

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: code));
    messenger.showSnackBar(const SnackBar(content: Text('Code copied')));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(t.gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            ArcadeTile(
              child: Column(
                spacing: 8,
                children: [
                  Text('ROOM CODE', style: text.labelMedium),
                  FittedBox(
                    child: Text(
                      code,
                      style: text.displayLarge!.copyWith(letterSpacing: 6),
                    ),
                  ),
                  Text(
                    'Waiting for your rival to join…',
                    textAlign: TextAlign.center,
                    style: text.bodyMedium,
                  ),
                ],
              ),
            ),
            ArcadeButton(
              label: 'Copy Code',
              icon: Icons.copy_rounded,
              accent: t.arena,
              onPressed: () => _copy(context),
            ),
            ArcadeButton(
              label: 'Cancel',
              accent: t.arena,
              variant: ArcadeButtonVariant.outline,
              onPressed: onLeave,
            ),
          ],
        ),
      ),
    );
  }
}

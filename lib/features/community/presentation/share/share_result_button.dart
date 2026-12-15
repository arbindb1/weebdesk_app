import 'package:flutter/material.dart';

import '../../../../core/ui/arcade_button.dart';
import '../../domain/share_post_type.dart';
import 'share_to_community_sheet.dart';

/// "Share to Community" for a finished game: opens the share sheet with a
/// game-result banner built from [game], [headline] and [detail].
class ShareResultButton extends StatelessWidget {
  const ShareResultButton({
    super.key,
    required this.game,
    required this.headline,
    required this.accent,
    required this.defaultCaption,
    this.detail = '',
    this.outline = true,
  });

  final String game;
  final String headline;
  final String detail;
  final Color accent;
  final String defaultCaption;
  final bool outline;

  @override
  Widget build(BuildContext context) {
    return ArcadeButton(
      key: const Key('share-to-community-button'),
      label: 'Share to Community',
      icon: Icons.groups_rounded,
      accent: accent,
      variant: outline
          ? ArcadeButtonVariant.outline
          : ArcadeButtonVariant.filled,
      onPressed: () => showShareToCommunitySheet(
        context,
        postType: SharePostType.gameResult,
        title: '$game: $headline',
        defaultCaption: defaultCaption,
        metadata: {'game': game, 'headline': headline, 'detail': detail},
      ),
    );
  }
}

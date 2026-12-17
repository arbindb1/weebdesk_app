import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/network/json.dart';
import '../../domain/share_post_type.dart';
import 'guild_license_feed_card.dart';

/// Embedded mini-card for a shared post: used in the feed, the detail screen
/// and the share sheet preview, all driven by the post's `metadata`.
class SharedPostCard extends StatelessWidget {
  const SharedPostCard({
    super.key,
    required this.type,
    required this.metadata,
    this.authorName,
  });

  final SharePostType type;
  final Json metadata;

  /// Fallback name for legacy license posts without `display_name`.
  final String? authorName;

  @override
  Widget build(BuildContext context) {
    return switch (type) {
      SharePostType.guildLicense => GuildLicenseFeedCard(
        metadata: metadata,
        authorName: authorName,
      ),
      SharePostType.gameResult => _GameResultMini(metadata),
    };
  }
}

String _str(Object? v, [String fallback = '']) {
  final s = v?.toString().trim() ?? '';
  return s.isEmpty ? fallback : s;
}

class _MiniFrame extends StatelessWidget {
  const _MiniFrame({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        border: t.outline,
      ),
      child: child,
    );
  }
}

class _GameResultMini extends StatelessWidget {
  const _GameResultMini(this.m);

  final Json m;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final detail = _str(m['detail']);

    return _MiniFrame(
      color: t.posterSnipe,
      child: Row(
        children: [
          const Icon(Icons.sports_esports_rounded, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _str(m['game'], 'Game').toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelSmall!.copyWith(letterSpacing: 1),
                ),
                Text(
                  _str(m['headline'], 'Result'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium,
                ),
                if (detail.isNotEmpty)
                  Text(
                    detail,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

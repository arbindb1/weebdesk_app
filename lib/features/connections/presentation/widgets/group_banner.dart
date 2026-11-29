import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../domain/connections_puzzle.dart';

extension ConnectionsTierStyle on ConnectionsTier {
  Color fill(ArcadeTokens t) => switch (this) {
    ConnectionsTier.yellow => t.groupYellow,
    ConnectionsTier.green => t.groupGreen,
    ConnectionsTier.blue => t.groupBlue,
    ConnectionsTier.purple => t.groupPurple,
  };
}

/// A solved (or revealed) group collapsed into a colored category banner.
/// Slides in when first shown.
class GroupBanner extends StatelessWidget {
  const GroupBanner({
    super.key,
    required this.group,
    required this.titles,
    this.missed = false,
  });

  final ConnectionsGroup group;
  final List<String> titles;

  /// Revealed after a loss rather than found.
  final bool missed;

  static const Duration enterDuration = Duration(milliseconds: 320);

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final animate = !MediaQuery.disableAnimationsOf(context);

    final banner = Container(
      margin: const EdgeInsets.only(right: 3, bottom: 3),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(
        color: group.tier.fill(t),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: t.ink, width: 2.5),
        boxShadow: [BoxShadow(color: t.ink, offset: const Offset(3, 3))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  group.category.toUpperCase(),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleLarge,
                ),
              ),
              if (missed) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  color: t.ink,
                  child: Text(
                    'MISSED',
                    style: text.labelSmall!.copyWith(color: t.surface),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(
            titles.join(', '),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.labelMedium!.copyWith(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );

    return Semantics(
      label:
          '${group.tier.label} group${missed ? ', missed' : ''}: '
          '${group.category}. ${titles.join(', ')}',
      excludeSemantics: true,
      child: animate
          ? TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: enterDuration,
              curve: Curves.easeOutBack,
              builder: (context, v, child) => Opacity(
                opacity: v.clamp(0.0, 1.0),
                child: Transform.scale(scale: 0.9 + 0.1 * v, child: child),
              ),
              child: banner,
            )
          : banner,
    );
  }
}

/// Banners for [groups], titles looked up on [puzzle].
class GroupBannerList extends StatelessWidget {
  const GroupBannerList({
    super.key,
    required this.puzzle,
    required this.groups,
    this.missed = const [],
  });

  final ConnectionsPuzzle puzzle;
  final List<ConnectionsGroup> groups;
  final List<ConnectionsGroup> missed;

  @override
  Widget build(BuildContext context) {
    Widget banner(ConnectionsGroup g, {bool missed = false}) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: GroupBanner(
        key: Key('connections-banner-${g.category}'),
        group: g,
        missed: missed,
        titles: [for (final id in g.tileIds) puzzle.tile(id).title],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final g in groups) banner(g),
        for (final g in missed) banner(g, missed: true),
      ],
    );
  }
}

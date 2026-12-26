import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../mascot/domain/mascot_models.dart';
import '../../../../mascot/presentation/widgets/mascot_avatar.dart';
import '../../../domain/multiplayer_models.dart';
import '../../domain/anime_chain_models.dart';

/// The chain so far; scrolls to the newest link whenever it grows.
class ChainTimeline extends StatefulWidget {
  const ChainTimeline({super.key, required this.chain, required this.room});

  final List<AnimeChainLink> chain;
  final GameRoom room;

  @override
  State<ChainTimeline> createState() => _ChainTimelineState();
}

class _ChainTimelineState extends State<ChainTimeline> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _toBottom(animate: false);
  }

  @override
  void didUpdateWidget(ChainTimeline old) {
    super.didUpdateWidget(old);
    if (widget.chain.length > old.chain.length) _toBottom();
  }

  void _toBottom({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final max = _scroll.position.maxScrollExtent;
      if (animate) {
        _scroll.animateTo(
          max,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      } else {
        _scroll.jumpTo(max);
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  GameRoomPlayer? _player(int? id) {
    for (final p in widget.room.players) {
      if (p.progressionId == id) return p;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final chain = widget.chain;
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.symmetric(vertical: 4),
      itemCount: chain.length,
      itemBuilder: (context, i) {
        final link = chain[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: _LinkCard(
            link: link,
            player: _player(link.submittedByProgressionId),
            latest: i == chain.length - 1,
          ),
        );
      },
    );
  }
}

class _LinkCard extends StatelessWidget {
  const _LinkCard({
    required this.link,
    required this.player,
    required this.latest,
  });

  final AnimeChainLink link;
  final GameRoomPlayer? player;
  final bool latest;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: latest ? t.surface : t.surface.withValues(alpha: 0.7),
        borderRadius: t.borderRadius,
        border: Border.all(color: t.ink, width: latest ? 2 : 1.2),
      ),
      child: Row(
        spacing: 10,
        children: [
          _Poster(url: link.posterUrl),
          Expanded(child: ChainTitle(title: link.title)),
          if (link.isSeed)
            _Tag(label: 'SEED', color: t.inkMuted.withValues(alpha: 0.25))
          else
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                MascotAvatar(
                  loadout: player?.mascotLoadout ?? MascotLoadout.starter,
                  size: 18,
                  circular: true,
                ),
                _Tag(
                  label: '+${link.pointsEarned}',
                  color: ArcadePalette.blindRank,
                  style: text.labelSmall,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color, this.style});

  final String label;
  final Color color;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: t.pillRadius,
        border: Border.all(color: t.ink, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        child: Text(
          label,
          style: (style ?? context.arcadeText.labelSmall!)
              .copyWith(color: t.ink, fontWeight: FontWeight.w800)
              .tabular,
        ),
      ),
    );
  }
}

class _Poster extends StatelessWidget {
  const _Poster({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 34,
        height: 46,
        child: url == null
            ? ColoredBox(color: t.inkMuted.withValues(alpha: 0.2))
            : CachedNetworkImage(
                imageUrl: url!,
                fit: BoxFit.cover,
                errorWidget: (_, _, _) =>
                    ColoredBox(color: t.inkMuted.withValues(alpha: 0.2)),
              ),
      ),
    );
  }
}

/// Title with the first alphabetic letter in accent and the last one as a
/// bold glowing chip, so players can follow `Narut[O]` → `[O]ne Piec[E]`.
class ChainTitle extends StatelessWidget {
  const ChainTitle({super.key, required this.title});

  final String title;

  static final RegExp _alpha = RegExp(r'[A-Za-z]');

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final base = context.arcadeText.bodyMedium!.copyWith(
      color: t.ink,
      fontWeight: FontWeight.w600,
    );
    var first = -1;
    var last = -1;
    for (var i = 0; i < title.length; i++) {
      if (_alpha.hasMatch(title[i])) {
        if (first < 0) first = i;
        last = i;
      }
    }
    if (first < 0) {
      return Text(
        title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: base,
      );
    }
    final accent = base.copyWith(
      color: ArcadePalette.malClash,
      fontWeight: FontWeight.w900,
      shadows: [Shadow(color: t.ink, blurRadius: 0.5)],
    );
    final end = base.copyWith(
      fontWeight: FontWeight.w900,
      backgroundColor: ArcadePalette.dailyDrop,
    );
    final spans = <TextSpan>[
      if (first > 0) TextSpan(text: title.substring(0, first)),
      TextSpan(text: title[first], style: first == last ? end : accent),
      if (last > first) ...[
        if (last > first + 1) TextSpan(text: title.substring(first + 1, last)),
        TextSpan(text: title[last], style: end),
      ],
      if (last < title.length - 1) TextSpan(text: title.substring(last + 1)),
    ];
    return RichText(
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(style: base, children: spans),
    );
  }
}

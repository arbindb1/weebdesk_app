import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../domain/arena_contender.dart';

enum ContenderStatus { open, pending, advances, out }

/// Full-bleed art with the title on a solid strip. Tap to advance it.
class ContenderTile extends StatelessWidget {
  const ContenderTile({
    super.key,
    required this.contender,
    required this.status,
    required this.onTap,
  });

  final ArenaContender contender;
  final ContenderStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final chosen =
        status == ContenderStatus.pending || status == ContenderStatus.advances;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);

    return ArcadePressable(
      semanticLabel: switch (status) {
        ContenderStatus.advances => '${contender.title} advances',
        ContenderStatus.out => '${contender.title} is out',
        _ => 'Pick ${contender.title}',
      },
      onTap: onTap,
      child: AnimatedOpacity(
        duration: duration,
        opacity: status == ContenderStatus.out ? 0.35 : 1,
        child: AnimatedScale(
          duration: duration,
          curve: Curves.easeOutBack,
          scale: status == ContenderStatus.advances ? 1.02 : 1,
          child: Container(
            decoration: BoxDecoration(
              color: t.inkRaised,
              borderRadius: t.borderRadius,
            ),
            // Foreground, so the art never covers the border.
            foregroundDecoration: BoxDecoration(
              borderRadius: t.borderRadius,
              border: Border.all(
                color: t.arena,
                width: chosen ? 4 : t.borderWidth,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _Art(url: contender.imageUrl),
                if (status == ContenderStatus.advances)
                  const Positioned(top: 8, right: 8, child: _AdvancesTag()),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    color: t.ink.withValues(alpha: 0.85),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Text(
                      contender.title.toUpperCase(),
                      style: context.arcadeText.headlineSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Art extends StatelessWidget {
  const _Art({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(
      Icons.movie_outlined,
      size: 48,
      color: context.arcade.paperMuted,
    );
    if (url == null) return fallback;
    return CachedNetworkImage(
      imageUrl: url!,
      fit: BoxFit.cover,
      alignment: const Alignment(0, -0.4),
      fadeInDuration: const Duration(milliseconds: 150),
      errorWidget: (_, _, _) => fallback,
    );
  }
}

class _AdvancesTag extends StatelessWidget {
  const _AdvancesTag();

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: t.arena, borderRadius: t.borderRadius),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_rounded, size: 16, color: t.ink),
          const SizedBox(width: 4),
          Text(
            'ADVANCES',
            style: context.arcadeText.labelMedium!.copyWith(color: t.ink),
          ),
        ],
      ),
    );
  }
}

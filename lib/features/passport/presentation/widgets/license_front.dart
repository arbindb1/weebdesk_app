import 'package:flutter/material.dart';
import 'package:tilt_shine_card/tilt_shine_card.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../mascot/domain/mascot_models.dart';
import '../../../mascot/presentation/widgets/mascot_avatar.dart';
import '../../domain/guild_card_tier_theme.dart';
import '../../domain/guild_profile.dart';
import '../../domain/passport_stats.dart';
import 'grade_badge.dart';
import 'rank_emblem.dart';
import 'twin_photo.dart';

/// Shared surface for both license faces.
///
/// With a [backdrop] the face is layered: the backdrop (parallax layer 0)
/// replaces the flat gradient and [child] is drawn over it.
class LicenseFace extends StatelessWidget {
  const LicenseFace({
    super.key,
    required this.child,
    this.theme,
    this.backdrop,
  });

  final Widget child;
  final GuildCardTierTheme? theme;
  final Widget? backdrop;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final tier = theme;
    final tierGlow = tier?.rimGlow;
    final layered = backdrop != null;
    final borderWidth = t.borderWidth + 1;
    Widget face = Container(
      height: LicenseFace.height,
      padding: layered ? null : const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: tier?.borderColor ?? t.ink,
          width: borderWidth,
        ),
        color: layered ? t.surface : null,
        gradient: layered
            ? null
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors:
                    tier?.faceColors ??
                    [t.surface, t.dailyDrop.withValues(alpha: 0.55)],
              ),
        boxShadow: [
          if (tierGlow != null)
            BoxShadow(color: tierGlow.withValues(alpha: 0.7), blurRadius: 14),
        ],
      ),
      child: layered
          ? ClipRRect(
              borderRadius: BorderRadius.circular(16 - borderWidth),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  backdrop!,
                  Padding(padding: const EdgeInsets.all(14), child: child),
                ],
              ),
            )
          : child,
    );
    if (tier != null && tier.doubleBorder && tierGlow != null) {
      face = Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: tierGlow, width: 2),
        ),
        child: face,
      );
    }
    return face;
  }

  static const double height = 440;
}

/// Front: avatar frame, serial, rank emblem, archetype, XP and streak.
///
/// Four parallax planes (see [ParallaxDepths]): 0 the foil backplane, 1 the
/// card body, 2 the mascot and rank seal, 3 the level badge and sparkles.
class LicenseFront extends StatelessWidget {
  const LicenseFront({
    super.key,
    required this.stats,
    required this.profile,
    required this.onEditArchetype,
    required this.loadout,
    required this.onOpenWardrobe,
    this.metadataByKey,
    this.theme,
  });

  /// Hero mascot size.
  static const double mascotSize = 84;

  final PassportStats stats;
  final GuildProfile profile;
  final VoidCallback onEditArchetype;
  final MascotLoadout loadout;
  final VoidCallback onOpenWardrobe;
  final Map<String, Map<String, dynamic>>? metadataByKey;
  final GuildCardTierTheme? theme;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final twin = stats.twin;
    final tier = theme ?? GuildCardTierTheme.fromLevel(profile.level);
    final d = tier.depths;

    return LicenseFace(
      theme: tier,
      // Layer 0: deep background.
      backdrop: TiltParallax(
        depth: d.back,
        scale: d.backScale,
        child: _Backdrop(
          tier: tier,
          loadout: loadout,
          metadataByKey: metadataByKey,
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Layer 1: card body.
          Positioned.fill(
            child: TiltParallax(
              depth: d.mid,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: mascotSize,
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'ADVENTURER GUILD ID',
                                  style: text.titleLarge!.copyWith(
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                              Text(
                                'No. ${profile.serial}',
                                style: text.labelSmall!.tabular,
                              ),
                            ],
                          ),
                        ),
                        // Room for the hero mascot (layer 2).
                        const SizedBox(width: mascotSize),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TwinPhoto(twin: twin, width: 110, height: 150),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                stats.displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.titleLarge,
                              ),
                              Text(
                                'YOU PLAY LIKE ${twin.name.toUpperCase()}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: text.labelSmall,
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  // Layer 2: rank seal.
                                  TiltParallax(
                                    depth: d.hero,
                                    child: RankEmblem(rank: profile.rank),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${tier.crown ? '👑 ' : ''}'
                                          '${profile.rank.label.toUpperCase()}',
                                          maxLines: 1,
                                          style: text.titleMedium,
                                        ),
                                        const SizedBox(height: 4),
                                        GradeBadge(grade: stats.grade),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Semantics(
                    button: true,
                    label: 'Archetype ${profile.archetype}. Tap to change.',
                    excludeSemantics: true,
                    child: GestureDetector(
                      key: const Key('guild-archetype-edit'),
                      behavior: HitTestBehavior.opaque,
                      onTap: onEditArchetype,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: t.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: t.outline,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                profile.archetype,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.titleMedium,
                              ),
                            ),
                            const Icon(Icons.edit_outlined, size: 16),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _XpRow(profile: profile, depth: d.front),
                ],
              ),
            ),
          ),
          // Layer 2: hero mascot, floating over the body.
          Positioned(
            top: 0,
            right: 0,
            child: TiltParallax(
              depth: d.hero,
              child: Semantics(
                button: true,
                label: 'Your mascot. Open the wardrobe.',
                excludeSemantics: true,
                onTap: onOpenWardrobe,
                child: GestureDetector(
                  key: const Key('guild-mascot-avatar'),
                  onTap: onOpenWardrobe,
                  child: MascotAvatar(
                    loadout: loadout,
                    size: mascotSize,
                    parts: const {MascotPart.body, MascotPart.frame},
                    metadataByKey: metadataByKey,
                  ),
                ),
              ),
            ),
          ),
          // Layer 3: crown and sparkles, the highest offset.
          if (tier.crown)
            Positioned(
              top: -10,
              right: mascotSize / 2 - 14,
              child: IgnorePointer(
                child: TiltParallax(
                  depth: d.front,
                  child: const Text('👑', style: TextStyle(fontSize: 26)),
                ),
              ),
            ),
          if (tier.rank.index >= GuildRank.b.index) ..._sparkles(tier, d.front),
        ],
      ),
    );
  }

  /// More sparkles at higher ranks.
  List<Widget> _sparkles(GuildCardTierTheme tier, double depth) {
    final color = tier.rimGlow ?? tier.borderColor;
    final spots = <(double?, double?, double?, double?, double)>[
      // (top, right, bottom, left, size)
      (60, 84, null, null, 16),
      (null, 6, 96, null, 14),
      if (tier.rank.index >= GuildRank.a.index) (150, null, null, 130, 12),
      if (tier.rank.index >= GuildRank.s.index) (null, null, 150, 10, 18),
      if (tier.rank.index >= GuildRank.s.index) (22, null, null, 150, 12),
    ];
    return [
      for (final (top, right, bottom, left, size) in spots)
        Positioned(
          top: top,
          right: right,
          bottom: bottom,
          left: left,
          child: IgnorePointer(
            child: TiltParallax(
              depth: depth * 1.15,
              child: Icon(Icons.auto_awesome, size: size, color: color),
            ),
          ),
        ),
    ];
  }
}

/// Layer 0: tier foil gradient, a faint guild watermark and the mascot's
/// `background` aura. Sits behind the card body and shifts the opposite way.
class _Backdrop extends StatelessWidget {
  const _Backdrop({
    required this.tier,
    required this.loadout,
    required this.metadataByKey,
  });

  final GuildCardTierTheme tier;
  final MascotLoadout loadout;
  final Map<String, Map<String, dynamic>>? metadataByKey;

  @override
  Widget build(BuildContext context) {
    const aura = LicenseFront.mascotSize * 1.6;
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: tier.faceColors,
            ),
          ),
        ),
        Positioned(
          right: -50,
          bottom: 30,
          child: Icon(
            Icons.shield_outlined,
            size: 250,
            color: tier.borderColor.withValues(alpha: 0.09),
          ),
        ),
        // Centered on the hero mascot (inside the 14px card padding).
        Positioned(
          top: 14 + LicenseFront.mascotSize / 2 - aura / 2,
          right: 14 + LicenseFront.mascotSize / 2 - aura / 2,
          child: Opacity(
            opacity: 0.8,
            child: MascotAvatar(
              loadout: loadout,
              size: aura,
              circular: true,
              parts: const {MascotPart.background},
              metadataByKey: metadataByKey,
            ),
          ),
        ),
      ],
    );
  }
}

class _XpRow extends StatelessWidget {
  const _XpRow({required this.profile, required this.depth});

  final GuildProfile profile;

  /// Parallax depth of the floating level badge (layer 3).
  final double depth;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return Row(
      children: [
        TiltParallax(
          depth: depth,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: t.pillRadius,
              border: t.outline,
              boxShadow: t.hardShadow,
            ),
            child: Text(
              'LV ${profile.level}',
              style: text.labelMedium!.tabular,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ClipRRect(
            borderRadius: t.pillRadius,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: t.surface,
                border: t.outline,
                borderRadius: t.pillRadius,
              ),
              child: LinearProgressIndicator(
                value: profile.xpProgress,
                minHeight: 12,
                color: t.redFlag,
                backgroundColor: t.surface,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Icon(Icons.local_fire_department_rounded, color: t.redFlag, size: 22),
        Text('${profile.streak}', style: text.titleMedium!.tabular),
      ],
    );
  }
}

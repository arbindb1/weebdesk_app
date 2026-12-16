import 'package:flutter/material.dart';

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
class LicenseFace extends StatelessWidget {
  const LicenseFace({super.key, required this.child, this.theme});

  final Widget child;
  final GuildCardTierTheme? theme;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final tier = theme;
    final tierGlow = tier?.rimGlow;
    Widget face = Container(
      height: LicenseFace.height,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: tier?.borderColor ?? t.ink,
          width: t.borderWidth + 1,
        ),
        gradient: LinearGradient(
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
      child: child,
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

    return LicenseFace(
      theme: theme,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'ADVENTURER GUILD ID',
                        style: text.titleLarge!.copyWith(letterSpacing: 1),
                      ),
                    ),
                    Text(
                      'No. ${profile.serial}',
                      style: text.labelSmall!.tabular,
                    ),
                  ],
                ),
              ),
              Semantics(
                button: true,
                label: 'Your mascot. Open the wardrobe.',
                excludeSemantics: true,
                onTap: onOpenWardrobe,
                child: GestureDetector(
                  key: const Key('guild-mascot-avatar'),
                  onTap: onOpenWardrobe,
                  child: MascotAvatar(
                    loadout: loadout,
                    size: 48,
                    metadataByKey: metadataByKey,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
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
                          RankEmblem(rank: profile.rank),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${theme?.crown == true ? '👑 ' : ''}'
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
          _XpRow(profile: profile, streak: profile.streak),
        ],
      ),
    );
  }
}

class _XpRow extends StatelessWidget {
  const _XpRow({required this.profile, required this.streak});

  final GuildProfile profile;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return Row(
      children: [
        Text('LV ${profile.level}', style: text.labelMedium!.tabular),
        const SizedBox(width: 8),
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
        Text('$streak', style: text.titleMedium!.tabular),
      ],
    );
  }
}

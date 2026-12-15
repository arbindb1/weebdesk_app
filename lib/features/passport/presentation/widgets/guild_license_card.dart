import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/arcade_sheet.dart';
import '../../../community/domain/share_post_type.dart';
import '../../../community/presentation/share/share_to_community_sheet.dart';
import '../../../progression/application/progression_controller.dart';
import '../../application/guild_archetype_controller.dart';
import '../../domain/guild_profile.dart';
import '../../domain/passport_stats.dart';
import 'license_back.dart';
import 'license_front.dart';
import 'tilt_flip_card.dart';

/// Unlocked, collectible Adventurer Guild ID: tilts, shimmers and flips.
/// Flip with the button or a double-tap; share it right underneath.
class GuildLicenseCard extends ConsumerStatefulWidget {
  const GuildLicenseCard({super.key, required this.stats});

  final PassportStats stats;

  @override
  ConsumerState<GuildLicenseCard> createState() => _GuildLicenseCardState();
}

class _GuildLicenseCardState extends ConsumerState<GuildLicenseCard> {
  bool _flipped = false;

  void _flip() => setState(() => _flipped = !_flipped);

  Future<void> _pickArchetype() async {
    final picked = await showArcadeSheet<String>(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('YOUR ARCHETYPE', style: context.arcadeText.titleLarge),
          const SizedBox(height: 8),
          for (final title in GuildProfile.archetypes)
            ListTile(
              title: Text(title),
              onTap: () => Navigator.of(context).pop(title),
            ),
        ],
      ),
    );
    if (picked != null) {
      await ref.read(guildArchetypeProvider.notifier).choose(picked);
    }
  }

  Map<String, dynamic> _metadata(GuildProfile p) => {
    'display_name': widget.stats.displayName,
    'rank': p.rank.letter,
    'rank_label': p.rank.label,
    'archetype': p.archetype,
    'level': p.level,
    'xp_pct': (p.xpProgress * 100).round(),
    'streak': p.streak,
    'twin': widget.stats.twin.name,
    'grade': widget.stats.grade.label,
    'stamps': widget.stats.stampCount,
    'stamp_total': widget.stats.stampTotal,
  };

  void _share(GuildProfile p) => showShareToCommunitySheet(
    context,
    postType: SharePostType.guildLicense,
    title: '${p.rank.label} · ${p.archetype}',
    defaultCaption:
        'Just got my ${p.rank.label} Guild License. '
        'Beat that.',
    metadata: _metadata(p),
  );

  @override
  Widget build(BuildContext context) {
    final accent = context.arcade.dailyDrop;
    final chosen = ref.watch(guildArchetypeProvider);
    final profile = GuildProfile.from(
      widget.stats,
      archetype: chosen,
      progression: ref.watch(progressionControllerProvider),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TiltFlipCard(
          key: const Key('guild-license-card'),
          flipped: _flipped,
          onDoubleTap: _flip,
          front: LicenseFront(
            stats: widget.stats,
            profile: profile,
            onEditArchetype: _pickArchetype,
          ),
          back: LicenseBack(stats: widget.stats, profile: profile),
        ),
        const SizedBox(height: 14),
        ArcadeButton(
          key: const Key('guild-flip-button'),
          label: _flipped ? 'Flip to Front' : 'Flip Card',
          icon: Icons.flip_rounded,
          accent: accent,
          variant: ArcadeButtonVariant.outline,
          onPressed: _flip,
        ),
        const SizedBox(height: 10),
        ArcadeButton(
          key: const Key('guild-share-community'),
          label: 'Share License to Community',
          icon: Icons.groups_rounded,
          accent: accent,
          onPressed: () => _share(profile),
        ),
      ],
    );
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tilt_shine_card/tilt_shine_card.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/arcade_sheet.dart';
import '../../../community/domain/share_post_type.dart';
import '../../../community/presentation/share/share_to_community_sheet.dart';
import '../../../progression/application/progression_controller.dart';
import '../../application/guild_archetype_controller.dart';
import '../../domain/guild_card_tier_theme.dart';
import '../../domain/guild_profile.dart';
import '../../domain/passport_stats.dart';
import 'license_back.dart';
import 'license_front.dart';
import 'guild_tier_extras.dart';

/// Unlocked, collectible Adventurer Guild ID. The finish evolves with level
/// (see [GuildCardTierTheme]). Flip with the button, a double-tap or a swipe.
class GuildLicenseCard extends ConsumerStatefulWidget {
  const GuildLicenseCard({super.key, required this.stats});

  final PassportStats stats;

  @override
  ConsumerState<GuildLicenseCard> createState() => _GuildLicenseCardState();
}

class _GuildLicenseCardState extends ConsumerState<GuildLicenseCard> {
  final _controller = TiltShineController();

  /// Debug-only finish preview; null uses the real level.
  GuildRank? _debugRank;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _flip() => _controller.flip();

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
    'rank_tier': p.rank.label,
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

    final level = _debugRank == null
        ? profile.level
        : GuildCardTierTheme.levelFor(_debugRank!);
    final tier = GuildCardTierTheme.fromLevel(level);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Pointer-based tilt/spin never blocks this double-tap.
        GestureDetector(
          onDoubleTap: _flip,
          child: TiltShineCard(
            key: const Key('guild-license-card'),
            controller: _controller,
            tilt: TiltConfig(maxAngle: tier.maxAngle),
            shine: tier.shine,
            shadow: const ShadowConfig(),
            borderRadius: BorderRadius.circular(16),
            spin: const SpinConfig(),
            back: LicenseBack(
              stats: widget.stats,
              profile: profile,
              theme: tier,
            ),
            child: LicenseFront(
              stats: widget.stats,
              profile: profile,
              theme: tier,
              onEditArchetype: _pickArchetype,
            ),
          ),
        ),
        const SizedBox(height: 10),
        TierUpgradeCue(level: level),
        if (kDebugMode) ...[
          const SizedBox(height: 8),
          TierDebugBar(
            selected: tier.rank,
            onPick: (r) => setState(() => _debugRank = r),
          ),
        ],
        const SizedBox(height: 14),
        ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => ArcadeButton(
            key: const Key('guild-flip-button'),
            label: _controller.showsBack ? 'Flip to Front' : 'Flip Card',
            icon: Icons.flip_rounded,
            accent: accent,
            variant: ArcadeButtonVariant.outline,
            onPressed: _flip,
          ),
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

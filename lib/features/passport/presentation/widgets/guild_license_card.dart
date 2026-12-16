import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tilt_shine_card/tilt_shine_card.dart';
import 'package:tilt_shine_card_export/tilt_shine_card_export.dart';
import 'package:tilt_shine_card_sensors/tilt_shine_card_sensors.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/arcade_sheet.dart';
import '../../../community/domain/share_post_type.dart';
import '../../../community/presentation/share/share_to_community_sheet.dart';
import '../../../mascot/application/mascot_wardrobe_controller.dart';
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

  /// Physical motion tilt: on by default on phones, off on web/desktop.
  bool _motion =
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Set when the sensors are missing (emulator, desktop): touch tilt only.
  bool _sensorsUnavailable = false;

  /// True while exporting or previewing, so the card sits flat and still.
  bool _exporting = false;

  bool _capturing = false;
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _flip() => _controller.flip();

  void _openWardrobe() => context.push('/passport/wardrobe');

  void _onSensorError(Object _) {
    // Silent fallback to touch tilt. May fire while the tree is building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_sensorsUnavailable) {
        setState(() {
          _sensorsUnavailable = true;
          _motion = false;
        });
      }
    });
  }

  /// Flat, front-facing and still, so the capture never shows a mid-tilt.
  Future<void> _settleForCapture() async {
    if (_controller.showsBack) _controller.showFront();
    _controller.reset();
    await Future<void>.delayed(const Duration(milliseconds: 850));
  }

  Future<void> _exportCard(GuildProfile p) async {
    if (_capturing) return;
    setState(() {
      _capturing = true;
      _exporting = true; // pauses the sensors
    });
    Uint8List? png;
    try {
      await _settleForCapture();
      png = await _controller.capturePng(pixelRatio: 3);
    } catch (e, st) {
      debugPrint('Guild card export failed: $e\n$st');
    }
    if (!mounted) return;
    setState(() => _capturing = false);
    if (png == null) {
      setState(() => _exporting = false);
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not export the card. Try again.'),
          ),
        );
      return;
    }
    await _showPreview(png, p);
    if (mounted) setState(() => _exporting = false);
  }

  Future<void> _showPreview(Uint8List png, GuildProfile p) {
    final accent = context.arcade.dailyDrop;
    return showArcadeSheet<void>(
      context,
      Column(
        key: const Key('guild-export-preview'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('YOUR GUILD CARD', style: context.arcadeText.titleLarge),
          const SizedBox(height: 12),
          Image.memory(png, fit: BoxFit.contain, gaplessPlayback: true),
          const SizedBox(height: 16),
          Builder(
            builder: (buttonContext) => ArcadeButton(
              key: const Key('guild-export-share'),
              label: 'Share Image',
              icon: Icons.ios_share,
              accent: accent,
              onPressed: () async {
                final box = buttonContext.findRenderObject();
                final origin = box is RenderBox && box.hasSize
                    ? box.localToGlobal(Offset.zero) & box.size
                    : null;
                try {
                  await _controller.shareImage(
                    pixelRatio: 3,
                    fileName: 'guild_license_${p.rank.letter}.png',
                    sharePositionOrigin: origin,
                  );
                } catch (e, st) {
                  debugPrint('Guild card share failed: $e\n$st');
                }
              },
            ),
          ),
          const SizedBox(height: 10),
          ArcadeButton(
            key: const Key('guild-export-close'),
            label: 'Close',
            accent: accent,
            variant: ArcadeButtonVariant.outline,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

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
    'elo_rating': ref.read(progressionControllerProvider).eloRating,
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
    final progression = ref.watch(progressionControllerProvider);
    final profile = GuildProfile.from(
      widget.stats,
      archetype: chosen,
      progression: progression,
    );
    final mascotMetadata = ref
        .watch(mascotWardrobeProvider)
        .snapshot
        ?.metadataByKey;

    final level = _debugRank == null
        ? profile.level
        : GuildCardTierTheme.levelFor(_debugRank!);
    final tier = GuildCardTierTheme.fromLevel(level);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Pointer-based tilt/spin never blocks this double-tap.
        SensorTilt(
          controller: _controller,
          enabled:
              _motion && !_exporting && TickerMode.valuesOf(context).enabled,
          onError: _onSensorError,
          child: GestureDetector(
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
                loadout: progression.mascotLoadout,
                metadataByKey: mascotMetadata,
                onOpenWardrobe: _openWardrobe,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton(
              key: const Key('guild-wardrobe-button'),
              tooltip: 'Mascot wardrobe',
              icon: const Icon(Icons.checkroom_rounded),
              onPressed: _openWardrobe,
            ),
            IconButton(
              key: const Key('guild-motion-toggle'),
              tooltip: _sensorsUnavailable
                  ? 'Motion sensors unavailable'
                  : (_motion ? 'Motion tilt on' : 'Motion tilt off'),
              isSelected: _motion,
              icon: const Icon(Icons.screen_rotation_alt_outlined),
              selectedIcon: const Icon(Icons.screen_rotation_alt_rounded),
              onPressed: _sensorsUnavailable
                  ? null
                  : () => setState(() => _motion = !_motion),
            ),
          ],
        ),
        const SizedBox(height: 4),
        TierUpgradeCue(level: level),
        if (kDebugMode) ...[
          const SizedBox(height: 8),
          TierDebugBar(
            selected: tier.rank,
            onPick: (r) => setState(() => _debugRank = r),
          ),
        ],
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: ListenableBuilder(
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
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ArcadeButton(
                key: const Key('guild-export-button'),
                label: 'Export Card',
                icon: Icons.image_outlined,
                accent: accent,
                variant: ArcadeButtonVariant.outline,
                loading: _capturing,
                onPressed: () => _exportCard(profile),
              ),
            ),
          ],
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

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
import '../../domain/guild_license_snapshot.dart';
import '../../domain/guild_profile.dart';
import '../../domain/passport_stats.dart';
import 'license_back.dart';
import 'license_front.dart';
import 'guild_tier_extras.dart';

/// Unlocked, collectible Adventurer Guild ID. The finish evolves with level
/// (see [GuildCardTierTheme]). Flip with the button, a double-tap or a swipe.
class GuildLicenseSection extends ConsumerStatefulWidget {
  const GuildLicenseSection({super.key, required this.stats});

  final PassportStats stats;

  @override
  ConsumerState<GuildLicenseSection> createState() =>
      _GuildLicenseSectionState();
}

class _GuildLicenseSectionState extends ConsumerState<GuildLicenseSection> {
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

  void _share(GuildProfile p, GuildLicenseSnapshot snapshot) =>
      showShareToCommunitySheet(
        context,
        postType: SharePostType.guildLicense,
        title: '${p.rank.label} · ${p.archetype}',
        defaultCaption:
            'Just got my ${p.rank.label} Guild License. '
            'Beat that.',
        metadata: snapshot.toMetadataJson(),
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
    final base = GuildLicenseSnapshot.fromProfile(
      profile,
      displayName: widget.stats.displayName,
      progression: progression,
      loadout: progression.mascotLoadout,
    );
    final snapshot = _debugRank == null
        ? base
        : base.copyWith(level: level, rankTier: _debugRank!.label);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GuildLicenseCard(
          snapshot: snapshot,
          controller: _controller,
          enableSensors: true,
          sensorsActive: _motion && !_exporting,
          onSensorError: _onSensorError,
          onEditArchetype: _pickArchetype,
          onOpenWardrobe: _openWardrobe,
          metadataByKey: mascotMetadata,
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton(
              key: const Key('guild-matches-button'),
              tooltip: 'Match history & Elo',
              icon: const Icon(Icons.insights_rounded),
              onPressed: () => context.push('/passport/matches'),
            ),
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
          onPressed: () => _share(profile, snapshot),
        ),
      ],
    );
  }
}

/// A Guild License for any player: tilt, shine, parallax and (optionally) a
/// flip to the back. It only needs a [GuildLicenseSnapshot], so it renders the
/// owner's card, a share preview and a feed post the same way.
class GuildLicenseCard extends StatefulWidget {
  const GuildLicenseCard({
    super.key,
    required this.snapshot,
    this.controller,
    this.enableSensors = false,
    this.sensorsActive = true,
    this.enableFlip = true,
    this.interactiveTilt = true,
    this.onSensorError,
    this.onEditArchetype,
    this.onOpenWardrobe,
    this.metadataByKey,
  });

  final GuildLicenseSnapshot snapshot;

  /// Supplied by a parent that needs flip/export; otherwise the card owns one.
  final TiltShineController? controller;

  /// Mounts the gyro listener. Keep false for cards inside a scrolling list.
  final bool enableSensors;

  /// Pauses the gyro without remounting the card (for example while exporting).
  final bool sensorsActive;

  /// Swipe or double-tap to the back face.
  final bool enableFlip;

  /// Touch/hover tilt. The package uses raw pointer events, so it never
  /// blocks a parent scroll view.
  final bool interactiveTilt;
  final void Function(Object error)? onSensorError;
  final VoidCallback? onEditArchetype;
  final VoidCallback? onOpenWardrobe;
  final Map<String, Map<String, dynamic>>? metadataByKey;

  @override
  State<GuildLicenseCard> createState() => _GuildLicenseCardState();
}

class _GuildLicenseCardState extends State<GuildLicenseCard> {
  TiltShineController? _own;

  TiltShineController get _controller =>
      widget.controller ?? (_own ??= TiltShineController());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = widget.snapshot;
    final tier = GuildCardTierTheme.fromLevel(snapshot.level);
    final flip = widget.enableFlip;

    Widget card = TiltShineCard(
      key: const Key('guild-license-card'),
      controller: _controller,
      tilt: TiltConfig(
        maxAngle: tier.maxAngle,
        enableTouch: widget.interactiveTilt,
        enableMouse: widget.interactiveTilt,
      ),
      shine: tier.shine,
      shadow: const ShadowConfig(),
      borderRadius: BorderRadius.circular(16),
      spin: flip ? const SpinConfig() : null,
      back: flip ? LicenseBack(snapshot: snapshot, theme: tier) : null,
      child: LicenseFront(
        snapshot: snapshot,
        theme: tier,
        onEditArchetype: widget.onEditArchetype,
        onOpenWardrobe: widget.onOpenWardrobe,
        metadataByKey: widget.metadataByKey,
      ),
    );
    if (flip) {
      // Pointer-based tilt/spin never blocks this double-tap.
      card = GestureDetector(onDoubleTap: _controller.flip, child: card);
    }
    if (widget.enableSensors) {
      card = SensorTilt(
        controller: _controller,
        enabled: widget.sensorsActive && TickerMode.valuesOf(context).enabled,
        onError: widget.onSensorError,
        child: card,
      );
    }
    return card;
  }
}

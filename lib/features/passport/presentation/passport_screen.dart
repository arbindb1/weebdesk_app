import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/audio/arcade_sfx_service.dart';
import '../../../core/sharing/image_saver.dart';
import '../../../core/sharing/image_sharer.dart';
import '../../../core/sharing/share_card_renderer.dart';
import '../../../core/storage/arcade_state/date_key.dart';
import '../../../core/ui/arcade_header.dart';
import '../../../core/ui/arcade_icon_tile.dart';
import '../../../core/ui/next_game_button.dart';
import '../../arcade/domain/arcade_mode.dart';
import '../../leagues/presentation/widgets/league_tier_badge.dart';
import '../../progression/application/progression_controller.dart';
import '../../progression/presentation/progression_stats_strip.dart';
import '../application/passport_controller.dart';
import 'widgets/core_stamp_strip.dart';
import 'widgets/guild_license_card.dart';
import 'widgets/guild_share_card.dart';
import 'widgets/locked_twin_card.dart';
import 'widgets/passport_actions.dart';

class PassportScreen extends ConsumerStatefulWidget {
  const PassportScreen({super.key});

  @override
  ConsumerState<PassportScreen> createState() => _PassportScreenState();
}

class _PassportScreenState extends ConsumerState<PassportScreen> {
  static const String _filePrefix = 'otaku_passport';
  bool _busy = false;
  bool _cheered = false;

  /// Plays the win sound once each time a celebrating passport comes on screen.
  void _cheer(bool celebrating) {
    final show = celebrating && TickerMode.valuesOf(context).enabled;
    if (show && !_cheered) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) playArcadeSfx(context, ArcadeSound.win);
      });
    }
    _cheered = show;
  }

  Future<void> _export(Future<void> Function(Uint8List bytes) use) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final stats = ref.read(passportControllerProvider);
      final bytes = await ref
          .read(shareCardRendererProvider)
          .renderPng(
            context,
            GuildShareCard(stats: stats),
            precache: [CachedNetworkImageProvider(stats.twin.imageUrl)],
          );
      await use(bytes);
    } catch (_) {
      _toast('Could not create the image. Try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() => _export((bytes) async {
    final name = datedPngName(_filePrefix, ref.read(clockProvider)());
    final result = await ref
        .read(imageSaverProvider)
        .saveImage(bytes, name: name.replaceAll('.png', ''));
    if (result == SaveImageResult.saved) HapticFeedback.mediumImpact();
    _toast(switch (result) {
      SaveImageResult.saved => 'Saved to your gallery.',
      SaveImageResult.accessDenied => 'Allow photo access in Settings to save.',
      SaveImageResult.noSpace => 'Not enough storage to save the image.',
      SaveImageResult.failed => 'Could not save the image. Try again.',
    });
  });

  Future<void> _share(Rect? origin) => _export(
    (bytes) => ref
        .read(imageSharerProvider)
        .shareImage(
          bytes,
          fileName: datedPngName(_filePrefix, ref.read(clockProvider)()),
          origin: origin,
        ),
  );

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void initState() {
    super.initState();
    // Perk counters live outside Riverpod state: re-read them on entry.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.invalidate(passportControllerProvider);
      ref.read(progressionControllerProvider.notifier).refresh();
    });
  }

  Future<void> _refresh() =>
      ref.read(progressionControllerProvider.notifier).refresh();

  void _play(ArcadeMode mode) => context.push(NextGameButton.routes[mode]!);

  @override
  Widget build(BuildContext context) {
    final stats = ref.watch(passportControllerProvider);
    final t = context.arcade;
    _cheer(stats.revealed);

    final next = stats.nextUnstamped;
    final card = stats.revealed
        ? GuildLicenseSection(stats: stats)
        : LockedTwinCard(
            stats: stats,
            onPlayNext: next == null ? null : () => _play(next),
          );

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(t.gutter),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ArcadeHeader(
                  eyebrow: 'Your record',
                  title: 'Guild License',
                  accent: t.dailyDrop,
                  // A locked license has no actions of its own to sit with.
                  trailing: stats.revealed
                      ? null
                      : ArcadeIconTile(
                          key: const Key('passport-wardrobe-button'),
                          icon: Icons.checkroom_rounded,
                          label: 'Mascot wardrobe',
                          accent: t.chronoDrop,
                          onTap: () => context.push('/passport/wardrobe'),
                        ),
                ),
                const SizedBox(height: 16),
                card,
                const SizedBox(height: 16),
                const LeagueTierBadge(),
                const SizedBox(height: 16),
                const ProgressionStatsStrip(),
                const SizedBox(height: 16),
                CoreStampStrip(stamped: stats.stampedModes, onPlay: _play),
                const SizedBox(height: 16),
                PassportActions(
                  busy: _busy,
                  enabled: stats.revealed,
                  onSave: _save,
                  onShare: _share,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

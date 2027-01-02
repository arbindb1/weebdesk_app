import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/ui/arcade_button.dart';
import '../../mascot/presentation/widgets/mascot_avatar.dart';
import '../../progression/application/progression_controller.dart';
import '../application/matchmaking_controller.dart';
import '../domain/multiplayer_models.dart';
import 'multiplayer_hub_screen.dart';
import 'widgets/vs_badge.dart';

class MatchmakingQueueScreen extends ConsumerStatefulWidget {
  const MatchmakingQueueScreen({
    super.key,
    this.gameType = MultiplayerGame.posterSnipe1v1,
  });

  final String gameType;

  @override
  ConsumerState<MatchmakingQueueScreen> createState() =>
      _MatchmakingQueueScreenState();
}

class _MatchmakingQueueScreenState extends ConsumerState<MatchmakingQueueScreen>
    with SingleTickerProviderStateMixin {
  static const _widenAfter = 15;

  late final AnimationController _radar = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  );
  Timer? _tick;
  Timer? _handoff;
  int _elapsed = 0;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsed++);
    });
    Future.microtask(
      () => ref
          .read(matchmakingControllerProvider.notifier)
          .start(gameType: widget.gameType),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _radar.stop();
    } else if (!_radar.isAnimating) {
      _radar.repeat();
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    _handoff?.cancel();
    _radar.dispose();
    super.dispose();
  }

  void _onMatched(GameRoom room) {
    _tick?.cancel();
    HapticFeedback.heavyImpact();
    _handoff = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) context.pushReplacement(multiplayerRoomPath(room.code));
    });
  }

  void _search() {
    setState(() => _elapsed = 0);
    ref
        .read(matchmakingControllerProvider.notifier)
        .start(gameType: widget.gameType);
  }

  Future<void> _cancel() async {
    await ref.read(matchmakingControllerProvider.notifier).cancel();
    if (mounted) _leave();
  }

  /// Back to the Multiplayer Hub, where private rooms are made.
  void _leave() => context.canPop() ? context.pop() : context.go('/arcade');

  static String _clock(int s) =>
      '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    ref.listen(matchmakingControllerProvider, (prev, next) {
      if (prev?.phase != MatchmakingPhase.matched &&
          next.phase == MatchmakingPhase.matched &&
          next.room != null) {
        _onMatched(next.room!);
      }
    });
    final mm = ref.watch(matchmakingControllerProvider);
    final t = context.arcade;

    return PopScope(
      canPop: mm.phase != MatchmakingPhase.searching,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _cancel();
      },
      child: Scaffold(
        body: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: switch (mm.phase) {
              MatchmakingPhase.matched when mm.room != null => _VsPreview(
                key: const ValueKey('vs'),
                room: mm.room!,
              ),
              MatchmakingPhase.error => _QueueError(
                key: const ValueKey('err'),
                message: mm.error ?? 'Could not join the queue.',
                onRetry: _search,
                onBack: _leave,
              ),
              MatchmakingPhase.empty => _QueueError(
                key: const ValueKey('empty'),
                icon: Icons.nightlight_round,
                message:
                    'Nobody is queueing right now. Invite a friend with a '
                    'private room, or search again.',
                onRetry: _search,
                backLabel: 'Invite a Friend',
                onBack: _leave,
              ),
              _ => _Searching(
                key: const ValueKey('search'),
                radar: _radar,
                clock: _clock(_elapsed),
                widened: _elapsed >= _widenAfter,
                onCancel: _cancel,
                gutter: t.gutter,
              ),
            },
          ),
        ),
      ),
    );
  }
}

class _Searching extends ConsumerWidget {
  const _Searching({
    super.key,
    required this.radar,
    required this.clock,
    required this.widened,
    required this.onCancel,
    required this.gutter,
  });

  final Animation<double> radar;
  final String clock;
  final bool widened;
  final VoidCallback onCancel;
  final double gutter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final text = context.arcadeText;
    final p = ref.watch(progressionControllerProvider);
    return Padding(
      padding: EdgeInsets.all(gutter),
      child: Column(
        children: [
          const Spacer(),
          SizedBox(
            width: 280,
            height: 280,
            child: Stack(
              alignment: Alignment.center,
              children: [
                for (var i = 0; i < 3; i++)
                  AnimatedBuilder(
                    animation: radar,
                    builder: (context, _) {
                      final v = (radar.value + i / 3) % 1;
                      return Container(
                        width: 110 + 170 * v,
                        height: 110 + 170 * v,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: t.posterSnipe.withValues(alpha: 1 - v),
                            width: 3,
                          ),
                        ),
                      );
                    },
                  ),
                MascotAvatar(
                  loadout: p.mascotLoadout,
                  size: 110,
                  circular: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'SEARCHING…',
            style: text.titleLarge!.copyWith(color: t.ink, letterSpacing: 2),
          ),
          const SizedBox(height: 4),
          Text(clock, style: text.displaySmall!.copyWith(color: t.ink).tabular),
          const SizedBox(height: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Icon(Icons.radar_rounded, size: 18, color: t.inkMuted),
              Text(
                widened ? 'Widening search…' : '±150 Elo',
                style: text.labelLarge!.copyWith(color: t.inkMuted),
              ),
            ],
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ArcadeButton(
              label: 'Cancel Search',
              icon: Icons.close_rounded,
              accent: t.redFlag,
              variant: ArcadeButtonVariant.outline,
              onPressed: onCancel,
            ),
          ),
        ],
      ),
    );
  }
}

class _VsPreview extends StatelessWidget {
  const _VsPreview({super.key, required this.room});

  final GameRoom room;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final me = room.me ?? (room.players.isNotEmpty ? room.players.first : null);
    final opp = room.opponent;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 20,
        children: [
          Text(
            'MATCH FOUND!',
            style: text.headlineMedium!.copyWith(
              color: ArcadePalette.slashRed,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 12,
            children: [
              if (me != null) _Side(player: me),
              const VsBadge(),
              if (opp != null) _Side(player: opp),
            ],
          ),
          Text(
            'Entering lobby…',
            style: text.labelMedium!.copyWith(color: t.inkMuted),
          ),
        ],
      ),
    );
  }
}

class _Side extends StatelessWidget {
  const _Side({required this.player});

  final GameRoomPlayer player;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Column(
      spacing: 4,
      children: [
        MascotAvatar(loadout: player.mascotLoadout, size: 96, circular: true),
        SizedBox(
          width: 110,
          child: Text(
            player.displayName,
            maxLines: 1,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: text.titleSmall!.copyWith(color: t.ink),
          ),
        ),
        Text(
          '${player.eloRating} Elo',
          style: text.labelMedium!.copyWith(color: t.inkMuted),
        ),
      ],
    );
  }
}

class _QueueError extends StatelessWidget {
  const _QueueError({
    super.key,
    required this.message,
    required this.onRetry,
    required this.onBack,
    this.icon = Icons.wifi_off_rounded,
    this.backLabel = 'Back',
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onBack;
  final IconData icon;
  final String backLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(t.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 14,
          children: [
            Icon(icon, size: 48, color: t.inkMuted),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.arcadeText.bodyLarge!.copyWith(color: t.ink),
            ),
            ArcadeButton(
              label: 'Try Again',
              accent: t.posterSnipe,
              onPressed: onRetry,
            ),
            ArcadeButton(
              label: backLabel,
              accent: t.surface,
              variant: ArcadeButtonVariant.outline,
              onPressed: onBack,
            ),
          ],
        ),
      ),
    );
  }
}

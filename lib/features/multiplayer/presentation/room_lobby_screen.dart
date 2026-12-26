import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/ui/arcade_button.dart';
import '../application/room_controller.dart';
import '../domain/multiplayer_models.dart';
import 'room_routes.dart';
import 'widgets/match_countdown_overlay.dart';
import 'widgets/room_player_layouts.dart';
import 'widgets/room_top_bar.dart';

class RoomLobbyScreen extends ConsumerStatefulWidget {
  const RoomLobbyScreen({super.key, required this.code});

  final String code;

  @override
  ConsumerState<RoomLobbyScreen> createState() => _RoomLobbyScreenState();
}

class _RoomLobbyScreenState extends ConsumerState<RoomLobbyScreen> {
  bool _countdown = false;
  bool _leaving = false;

  Future<void> _leave() async {
    setState(() => _leaving = true);
    await ref.read(roomControllerProvider(widget.code).notifier).leaveRoom();
    if (!mounted) return;
    context.canPop() ? context.pop() : context.go('/arcade/multiplayer');
  }

  Future<void> _shareInvite() async {
    final room = ref.read(roomControllerProvider(widget.code)).room;
    final game = room == null
        ? 'WeebDesk'
        : MultiplayerGame.label(room.gameType);
    final text =
        'Join my $game room on WeebDesk! Code: ${widget.code}\n'
        'weebdesk://join/${widget.code}';
    final messenger = ScaffoldMessenger.of(context);
    try {
      await SharePlus.instance.share(ShareParams(text: text));
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Invite link copied!')));
    }
  }

  Future<void> _confirmKick(GameRoomPlayer p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove player?'),
        content: Text('Remove ${p.displayName} from this lobby?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await ref
        .read(roomControllerProvider(widget.code).notifier)
        .kickPlayer(p.progressionId);
  }

  void _enterMatch() {
    if (mounted) context.pushReplacement(multiplayerMatchPath(widget.code));
  }

  @override
  Widget build(BuildContext context) {
    final provider = roomControllerProvider(widget.code);
    ref.listen(provider, (prev, next) {
      if (next.kicked && !(prev?.kicked ?? false)) {
        final messenger = ScaffoldMessenger.of(context);
        context.go('/arcade/multiplayer');
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text('You were removed from the room by the host.'),
            ),
          );
        return;
      }
      final notice = next.hostNotice;
      if (notice != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(notice)));
        ref.read(provider.notifier).clearHostNotice();
      }
      final room = next.room;
      if (room != null && room.isLive && !_countdown) {
        HapticFeedback.heavyImpact();
        if (room.gameType == MultiplayerGame.animeFibbage) {
          // Party mode runs its own BLUFF! countdown inside the arena.
          _countdown = true;
          _enterMatch();
        } else {
          setState(() => _countdown = true);
        }
      }
    });
    final s = ref.watch(provider);

    return PopScope(
      canPop: _leaving || s.room == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Stack(
        children: [
          Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  RoomTopBar(
                    code: widget.code,
                    connection: s.connection,
                    onLeave: _leave,
                    onShare: _shareInvite,
                  ),
                  Expanded(child: _body(context, s)),
                ],
              ),
            ),
          ),
          if (_countdown) MatchCountdownOverlay(onDone: _enterMatch),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, RoomViewState s) {
    final t = context.arcade;
    final text = context.arcadeText;
    final room = s.room;
    if (room == null) {
      if (s.loading) return const Center(child: CircularProgressIndicator());
      return Center(
        child: Padding(
          padding: EdgeInsets.all(t.gutter),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 14,
            children: [
              Icon(Icons.error_outline_rounded, size: 44, color: t.inkMuted),
              Text(
                s.error ?? 'Could not load this room.',
                textAlign: TextAlign.center,
                style: text.bodyLarge!.copyWith(color: t.ink),
              ),
              ArcadeButton(
                label: 'Try Again',
                accent: t.malClash,
                onPressed: () => ref
                    .read(roomControllerProvider(widget.code).notifier)
                    .retry(),
              ),
            ],
          ),
        ),
      );
    }

    final onKick = room.status == RoomStatus.waiting && room.iAmHost && !s.busy
        ? _confirmKick
        : null;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: t.gutter, vertical: 8),
            children: [
              Text(
                '${MultiplayerGame.label(room.gameType)}'
                '${room.isRanked ? ' · Ranked' : ''}',
                textAlign: TextAlign.center,
                style: text.labelLarge!.copyWith(color: t.inkMuted),
              ),
              const SizedBox(height: 16),
              if (room.is1v1)
                DuelLayout(room: room, onKick: onKick)
              else ...[
                PartyStatusBar(room: room),
                const SizedBox(height: 10),
                PartyLayout(room: room, onKick: onKick),
              ],
              if (s.error != null) ...[
                const SizedBox(height: 12),
                Text(
                  s.error!,
                  textAlign: TextAlign.center,
                  style: text.bodySmall!.copyWith(
                    color: ArcadePalette.slashRed,
                  ),
                ),
              ],
            ],
          ),
        ),
        _ActionBar(room: room, busy: s.busy, code: widget.code),
      ],
    );
  }
}

class _ActionBar extends ConsumerWidget {
  const _ActionBar({
    required this.room,
    required this.busy,
    required this.code,
  });

  final GameRoom room;
  final bool busy;
  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final text = context.arcadeText;
    final ctrl = ref.read(roomControllerProvider(code).notifier);
    final me = room.me;

    final Widget action;
    String? hint;
    if (room.iAmHost) {
      final can = room.canStart && !busy && !room.isLive;
      hint = room.players.length < room.minPlayers
          ? 'Waiting for ${room.minPlayers - room.players.length} more…'
          : (room.canStart ? null : 'Waiting for everyone to ready up…');
      action = ArcadeButton(
        label: 'Start Match',
        icon: Icons.play_arrow_rounded,
        accent: t.posterSnipe,
        loading: busy,
        onPressed: can
            ? () {
                HapticFeedback.mediumImpact();
                ctrl.startMatch();
              }
            : null,
      );
    } else {
      final ready = me?.isReady ?? false;
      action = ArcadeButton(
        label: ready ? 'Cancel Ready' : 'Ready Up',
        icon: ready ? Icons.close_rounded : Icons.check_rounded,
        accent: ready ? t.surface : t.blindRank,
        variant: ready
            ? ArcadeButtonVariant.outline
            : ArcadeButtonVariant.filled,
        loading: busy,
        onPressed: me == null || busy || room.isLive
            ? null
            : () {
                HapticFeedback.mediumImpact();
                ctrl.toggleReady();
              },
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(t.gutter, 8, t.gutter, t.gutter),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          if (hint != null)
            Text(hint, style: text.labelMedium!.copyWith(color: t.inkMuted)),
          SizedBox(width: double.infinity, child: action),
        ],
      ),
    );
  }
}

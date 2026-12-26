import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/arcade_pill_tag.dart';
import '../../../mascot/presentation/widgets/mascot_avatar.dart';
import '../../data/multiplayer_repository.dart';
import '../../domain/multiplayer_models.dart';
import '../room_routes.dart';

/// Pre-join look at a room: game, host, slots, and a Join button when open.
class RoomInvitePreviewSheet extends ConsumerStatefulWidget {
  const RoomInvitePreviewSheet({super.key, required this.code});

  final String code;

  static Future<void> show(BuildContext context, String code) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => RoomInvitePreviewSheet(code: code.toUpperCase()),
      );

  @override
  ConsumerState<RoomInvitePreviewSheet> createState() => _SheetState();
}

class _SheetState extends ConsumerState<RoomInvitePreviewSheet> {
  RoomPreview? _preview;
  String? _error;
  bool _loading = true;
  bool _joining = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final p = await ref
          .read(multiplayerRepositoryProvider)
          .fetchRoomPreview(widget.code);
      if (!mounted) return;
      setState(() {
        _preview = p;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      final notFound = e is DioException && e.response?.statusCode == 404;
      setState(() {
        _loading = false;
        _error = notFound
            ? 'Room not found — double-check the 6-character code'
            : apiErrorMessage(e);
      });
    }
  }

  Future<void> _join() async {
    setState(() => _joining = true);
    final router = GoRouter.of(context);
    final nav = Navigator.of(context);
    try {
      final room = await ref
          .read(multiplayerRepositoryProvider)
          .joinRoom(widget.code);
      if (!mounted) return;
      nav.pop();
      router.push(routeForRoom(room));
    } catch (e) {
      if (!mounted) return;
      final full = e is DioException && e.response?.statusCode == 409;
      setState(() {
        _joining = false;
        _error = full
            ? 'That room is full or already started.'
            : apiErrorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final p = _preview;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(t.gutter, 4, t.gutter, t.gutter),
        child: _loading
            ? const SizedBox(
                height: 160,
                child: Center(child: CircularProgressIndicator()),
              )
            : p == null
            ? _ErrorState(message: _error ?? 'Could not load this room.')
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: [
                  Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: Text(
                          MultiplayerGame.label(p.gameType),
                          style: text.titleLarge!.copyWith(color: t.ink),
                        ),
                      ),
                      ArcadePillTag(p.isRanked ? 'RANKED' : 'FRIENDLY'),
                    ],
                  ),
                  Row(
                    spacing: 12,
                    children: [
                      MascotAvatar(
                        loadout: p.hostMascot,
                        size: 44,
                        circular: true,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.hostName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.titleSmall!.copyWith(
                                color: t.ink,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Host · #${p.code}',
                              style: text.labelMedium!.copyWith(
                                color: t.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${p.playerCount} / ${p.maxPlayers} players',
                        style: text.labelLarge!.copyWith(
                          color: t.ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  if (_error != null)
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: text.bodySmall!.copyWith(
                        color: ArcadePalette.slashRed,
                      ),
                    ),
                  if (p.canJoin)
                    ArcadeButton(
                      label: 'Join Room',
                      icon: Icons.login_rounded,
                      accent: t.blindRank,
                      loading: _joining,
                      onPressed: _joining ? null : _join,
                    )
                  else ...[
                    _ReasonBanner(message: p.blockedMessage),
                    ArcadeButton(
                      label: 'Close',
                      accent: t.surface,
                      variant: ArcadeButtonVariant.outline,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

class _ReasonBanner extends StatelessWidget {
  const _ReasonBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: t.dailyDrop,
        borderRadius: t.borderRadius,
        border: t.outline,
      ),
      child: Row(
        spacing: 8,
        children: [
          Icon(Icons.block_rounded, color: t.ink),
          Expanded(
            child: Text(
              message,
              style: context.arcadeText.titleSmall!.copyWith(color: t.ink),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 14,
      children: [
        Icon(Icons.search_off_rounded, size: 44, color: t.inkMuted),
        Text(
          message,
          textAlign: TextAlign.center,
          style: context.arcadeText.bodyLarge!.copyWith(color: t.ink),
        ),
        SizedBox(
          width: double.infinity,
          child: ArcadeButton(
            label: 'Close',
            accent: t.surface,
            variant: ArcadeButtonVariant.outline,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ],
    );
  }
}

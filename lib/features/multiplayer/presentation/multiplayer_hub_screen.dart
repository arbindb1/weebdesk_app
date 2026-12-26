import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/network/api_error.dart';
import '../../../core/ui/arcade_button.dart';
import '../../../core/ui/arcade_pill_tag.dart';
import '../../../core/ui/arcade_screen_header.dart';
import '../../../core/ui/arcade_tile.dart';
import '../../progression/application/progression_controller.dart';
import '../data/multiplayer_repository.dart';
import '../domain/multiplayer_models.dart';
import 'widgets/choice_chip.dart';

String multiplayerRoomPath(String code) => '/arcade/multiplayer/room/$code';
String multiplayerMatchPath(String code) => '/arcade/multiplayer/match/$code';
String multiplayerQueuePath(String game) =>
    '/arcade/multiplayer/queue?game=$game';

class MultiplayerHubScreen extends ConsumerWidget {
  const MultiplayerHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.only(bottom: t.gutter + 24),
          children: [
            ArcadeScreenHeader(
              title: 'Multiplayer Arena',
              eyebrow: 'LIVE',
              accent: t.redFlag,
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: t.gutter),
              child: const Column(
                spacing: 14,
                children: [_RankedCard(), _PrivateRoomCard()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RankedCard extends ConsumerStatefulWidget {
  const _RankedCard();

  @override
  ConsumerState<_RankedCard> createState() => _RankedCardState();
}

class _RankedCardState extends ConsumerState<_RankedCard> {
  String _game = MultiplayerGame.posterSnipe1v1;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final p = ref.watch(progressionControllerProvider);
    return ArcadeTile(
      filled: true,
      accent: t.posterSnipe,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Row(
            spacing: 8,
            children: [
              Icon(Icons.military_tech_rounded, color: t.ink),
              Expanded(
                child: Text(
                  'Ranked 1v1',
                  style: text.titleLarge!.copyWith(color: t.ink),
                ),
              ),
              ArcadePillTag(p.eloBracket?.name.toUpperCase() ?? 'UNRANKED'),
            ],
          ),
          Text(
            '${p.eloRating} Elo',
            style: text.headlineSmall!.copyWith(color: t.ink),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ArenaChoiceChip(
                label: 'Poster Snipe 1v1',
                selected: _game == MultiplayerGame.posterSnipe1v1,
                accent: Colors.white,
                icon: Icons.image_search_rounded,
                onTap: () =>
                    setState(() => _game = MultiplayerGame.posterSnipe1v1),
              ),
              ArenaChoiceChip(
                label: 'Anime Blitz Duel',
                selected: _game == MultiplayerGame.animeBlitzDuel,
                accent: Colors.white,
                icon: Icons.bolt_rounded,
                onTap: () =>
                    setState(() => _game = MultiplayerGame.animeBlitzDuel),
              ),
              ArenaChoiceChip(
                label: 'Anime Chain',
                selected: _game == MultiplayerGame.animeChain,
                accent: Colors.white,
                icon: Icons.link_rounded,
                onTap: () => setState(() => _game = MultiplayerGame.animeChain),
              ),
              ArenaChoiceChip(
                label: 'Tic-Tac-Toe',
                selected: _game == MultiplayerGame.ticTacToe,
                accent: Colors.white,
                icon: Icons.grid_3x3_rounded,
                onTap: () => setState(() => _game = MultiplayerGame.ticTacToe),
              ),
              ArenaChoiceChip(
                label: 'The Floor',
                selected: _game == MultiplayerGame.theFloor,
                accent: Colors.white,
                icon: Icons.timer_rounded,
                onTap: () => setState(() => _game = MultiplayerGame.theFloor),
              ),
            ],
          ),
          SizedBox(
            width: double.infinity,
            child: ArcadeButton(
              label: 'Find Ranked Match',
              icon: Icons.search_rounded,
              accent: t.surface,
              onPressed: () => context.push(multiplayerQueuePath(_game)),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrivateRoomCard extends ConsumerStatefulWidget {
  const _PrivateRoomCard();

  @override
  ConsumerState<_PrivateRoomCard> createState() => _PrivateRoomCardState();
}

class _PrivateRoomCardState extends ConsumerState<_PrivateRoomCard> {
  final _code = TextEditingController();
  String _mode = RoomMode.pvp1v1;
  String _game = MultiplayerGame.posterSnipe1v1;
  bool _creating = false;
  bool _joining = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    setState(() {
      _creating = true;
      _error = null;
    });
    try {
      final room = await ref
          .read(multiplayerRepositoryProvider)
          .createRoom(gameType: _game, mode: _mode);
      if (!mounted) return;
      setState(() => _creating = false);
      context.push(multiplayerRoomPath(room.code));
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _creating = false;
        _error = apiErrorMessage(e);
      });
    }
  }

  Future<void> _join() async {
    final code = _code.text.trim().toUpperCase();
    if (code.length != 6) {
      setState(() => _error = 'Enter the 6-character room code.');
      return;
    }
    setState(() {
      _joining = true;
      _error = null;
    });
    try {
      final room = await ref.read(multiplayerRepositoryProvider).joinRoom(code);
      if (!mounted) return;
      setState(() => _joining = false);
      context.push(multiplayerRoomPath(room.code));
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _joining = false;
        _error = _joinError(e);
      });
    }
  }

  static String _joinError(Object e) {
    final status = e is DioException ? e.response?.statusCode : null;
    return switch (status) {
      404 => 'No room found with that code.',
      409 => 'That room is full or already started.',
      _ => apiErrorMessage(e),
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return ArcadeTile(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Row(
            spacing: 8,
            children: [
              Icon(Icons.meeting_room_rounded, color: t.ink),
              Text(
                'Private Room',
                style: text.titleLarge!.copyWith(color: t.ink),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ArenaChoiceChip(
                label: '1v1 Duel',
                icon: Icons.sports_mma_rounded,
                selected: _mode == RoomMode.pvp1v1,
                accent: t.malClash,
                onTap: () => setState(() => _mode = RoomMode.pvp1v1),
              ),
              ArenaChoiceChip(
                label: 'Party Room',
                icon: Icons.groups_rounded,
                selected: _mode == RoomMode.party,
                accent: t.malClash,
                onTap: () => setState(() => _mode = RoomMode.party),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ArenaChoiceChip(
                label: 'Poster Snipe 1v1',
                selected: _game == MultiplayerGame.posterSnipe1v1,
                accent: t.posterSnipe,
                onTap: () =>
                    setState(() => _game = MultiplayerGame.posterSnipe1v1),
              ),
              ArenaChoiceChip(
                label: 'Anime Blitz Duel',
                selected: _game == MultiplayerGame.animeBlitzDuel,
                accent: t.posterSnipe,
                onTap: () =>
                    setState(() => _game = MultiplayerGame.animeBlitzDuel),
              ),
              ArenaChoiceChip(
                label: 'Anime Chain',
                selected: _game == MultiplayerGame.animeChain,
                accent: t.posterSnipe,
                onTap: () => setState(() => _game = MultiplayerGame.animeChain),
              ),
              ArenaChoiceChip(
                label: 'Anime Tic-Tac-Toe',
                selected: _game == MultiplayerGame.ticTacToe,
                accent: t.posterSnipe,
                onTap: () => setState(() => _game = MultiplayerGame.ticTacToe),
              ),
              ArenaChoiceChip(
                label: 'The Floor',
                selected: _game == MultiplayerGame.theFloor,
                accent: t.posterSnipe,
                onTap: () => setState(() => _game = MultiplayerGame.theFloor),
              ),
              ArenaChoiceChip(
                label: 'Anime Fibbage',
                selected: false,
                accent: t.posterSnipe,
                soon: true,
              ),
            ],
          ),
          SizedBox(
            width: double.infinity,
            child: ArcadeButton(
              label: 'Create Room',
              icon: Icons.add_rounded,
              accent: t.malClash,
              loading: _creating,
              onPressed: _creating || _joining ? null : _create,
            ),
          ),
          Divider(color: t.divider, height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Expanded(
                child: TextField(
                  controller: _code,
                  maxLength: 6,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.go,
                  onSubmitted: (_) => _join(),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
                  ],
                  style: text.titleMedium!.copyWith(
                    color: t.ink,
                    letterSpacing: 4,
                  ),
                  decoration: InputDecoration(
                    hintText: 'ROOM CODE',
                    counterText: '',
                    errorText: _error,
                    errorMaxLines: 2,
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              ArcadeButton(
                label: 'Join',
                accent: t.arena,
                loading: _joining,
                onPressed: _creating || _joining ? null : _join,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

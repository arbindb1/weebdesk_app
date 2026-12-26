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
import '../application/active_room_provider.dart';
import '../data/multiplayer_repository.dart';
import '../domain/multiplayer_models.dart';
import 'room_routes.dart';
import 'widgets/active_match_banner.dart';
import 'widgets/choice_chip.dart';
import 'widgets/room_invite_preview_sheet.dart';

export 'room_routes.dart';

class MultiplayerHubScreen extends ConsumerStatefulWidget {
  const MultiplayerHubScreen({super.key});

  @override
  ConsumerState<MultiplayerHubScreen> createState() =>
      _MultiplayerHubScreenState();
}

class _MultiplayerHubScreenState extends ConsumerState<MultiplayerHubScreen>
    with WidgetsBindingObserver {
  String? _handledJoin;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(activeRoomProvider);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // weebdesk://join/CODE lands here as ?join=CODE.
    final join = GoRouterState.of(context).uri.queryParameters['join'];
    if (join != null && join.length == 6 && join != _handledJoin) {
      _handledJoin = join;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) RoomInvitePreviewSheet.show(context, join);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
            const ActiveMatchBanner(),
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
  int _rounds = 5;
  int _maxPlayers = 8;
  bool _creating = false;
  String? _error;

  bool get _isFibbage =>
      _mode == RoomMode.party && _game == MultiplayerGame.animeFibbage;

  void _setMode(String mode) => setState(() {
    _mode = mode;
    _game = mode == RoomMode.party
        ? MultiplayerGame.animeFibbage
        : MultiplayerGame.posterSnipe1v1;
  });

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
          .createRoom(
            gameType: _game,
            mode: _mode,
            maxPlayers: _isFibbage ? _maxPlayers : null,
            settings: _isFibbage ? {'rounds': _rounds} : null,
          );
      if (!mounted) return;
      setState(() => _creating = false);
      await context.push(multiplayerRoomPath(room.code));
      if (mounted) ref.invalidate(activeRoomProvider);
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
    setState(() => _error = null);
    await RoomInvitePreviewSheet.show(context, code);
    if (mounted) ref.invalidate(activeRoomProvider);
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
                onTap: () => _setMode(RoomMode.pvp1v1),
              ),
              ArenaChoiceChip(
                label: 'Party Room',
                icon: Icons.groups_rounded,
                selected: _mode == RoomMode.party,
                accent: t.malClash,
                onTap: () => _setMode(RoomMode.party),
              ),
            ],
          ),
          if (_mode == RoomMode.party)
            _FibbageOptions(
              rounds: _rounds,
              maxPlayers: _maxPlayers,
              onRounds: (v) => setState(() => _rounds = v),
              onMaxPlayers: (v) => setState(() => _maxPlayers = v),
            )
          else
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
                  onTap: () =>
                      setState(() => _game = MultiplayerGame.animeChain),
                ),
                ArenaChoiceChip(
                  label: 'Anime Tic-Tac-Toe',
                  selected: _game == MultiplayerGame.ticTacToe,
                  accent: t.posterSnipe,
                  onTap: () =>
                      setState(() => _game = MultiplayerGame.ticTacToe),
                ),
                ArenaChoiceChip(
                  label: 'The Floor',
                  selected: _game == MultiplayerGame.theFloor,
                  accent: t.posterSnipe,
                  onTap: () => setState(() => _game = MultiplayerGame.theFloor),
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
              onPressed: _creating ? null : _create,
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
                onPressed: _creating ? null : _join,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Compact Rounds / Max Players selectors for an Anime Fibbage party room.
class _FibbageOptions extends StatelessWidget {
  const _FibbageOptions({
    required this.rounds,
    required this.maxPlayers,
    required this.onRounds,
    required this.onMaxPlayers,
  });

  final int rounds;
  final int maxPlayers;
  final ValueChanged<int> onRounds;
  final ValueChanged<int> onMaxPlayers;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    Widget row(
      String label,
      List<int> values,
      int current,
      ValueChanged<int> on,
    ) => Row(
      spacing: 8,
      children: [
        SizedBox(
          width: 84,
          child: Text(label, style: text.labelLarge!.copyWith(color: t.ink)),
        ),
        for (final v in values)
          ArenaChoiceChip(
            label: '$v',
            selected: v == current,
            accent: t.dailyDrop,
            onTap: () => on(v),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(
          'Anime Fibbage · Party Rooms (3–8 Players)',
          style: text.labelLarge!.copyWith(
            color: t.ink,
            fontWeight: FontWeight.w800,
          ),
        ),
        row('Rounds', const [3, 5, 7], rounds, onRounds),
        row('Max Players', const [4, 6, 8], maxPlayers, onMaxPlayers),
      ],
    );
  }
}

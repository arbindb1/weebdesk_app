import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/audio/arcade_sfx_service.dart';
import '../../../core/storage/arcade_state/arcade_state.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/storage/arcade_state/date_key.dart';
import '../../../core/ui/arcade_footer_mark.dart';
import '../../../core/ui/arcade_section_title.dart';
import '../../progression/application/progression_controller.dart';
import '../domain/arcade_mode.dart';
import 'arcade_mode_style.dart';
import 'widgets/bento_mode_tile.dart';
import 'widgets/daily_ticket.dart';
import 'widgets/featured_mode_grid.dart';
import 'widgets/home_greeting_strip.dart';
import 'widgets/hub_tab_switcher.dart';
import '../../progression/presentation/daily_quest_card.dart';
import '../../multiplayer/presentation/widgets/multiplayer_entry_card.dart';
import 'widgets/party_mode_card.dart';

class ArcadeHomeScreen extends ConsumerStatefulWidget {
  const ArcadeHomeScreen({super.key});

  @override
  ConsumerState<ArcadeHomeScreen> createState() => _ArcadeHomeScreenState();
}

class _ArcadeHomeScreenState extends ConsumerState<ArcadeHomeScreen> {
  late final AppLifecycleListener _lifecycle;
  HubTab _tab = HubTab.solo;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        ref.read(arcadeStateControllerProvider.notifier).checkDay();
        _refreshProgression();
      },
    );
  }

  void _refreshProgression() =>
      ref.read(progressionControllerProvider.notifier).refresh();

  /// Opens a game and re-reads the server streak and XP on the way back.
  Future<void> _push(String route) async {
    await context.push(route);
    if (mounted) _refreshProgression();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final arcade = ref.watch(arcadeStateControllerProvider);
    final gutter = context.arcade.gutter;
    final progression = ref.watch(progressionControllerProvider);
    final now = ref.watch(clockProvider)();
    // Preloads the sound effects before the first tap.
    ref.watch(arcadeSfxServiceProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(0, gutter, 0, gutter + 96),
          children: [
            _Padded(
              HomeGreetingStrip(
                loadout: progression.mascotLoadout,
                streak: progression.currentStreak,
                longestStreak: progression.longestStreak,
                streakFreezes: progression.streakFreezes,
                progress: arcade.passportProgress,
                total: ArcadeState.passportTotal,
                unlocked: arcade.passport.unlocked,
                onPassportTap: () => context.go('/passport'),
              ),
            ),
            if (progression.dailyQuests case final quests?
                when quests.isCurrent(now)) ...[
              const SizedBox(height: 14),
              _Padded(DailyQuestCard(quests: quests, onPlay: _push)),
            ],
            const SizedBox(height: 14),
            _Padded(
              MultiplayerEntryCard(
                key: const Key('multiplayer-entry'),
                onTap: () => _push('/arcade/multiplayer'),
              ),
            ),
            const SizedBox(height: 14),
            _Padded(
              HubTabSwitcher(
                selected: _tab,
                onChanged: (tab) => setState(() => _tab = tab),
              ),
            ),
            const SizedBox(height: 14),
            ...switch (_tab) {
              HubTab.solo => _soloTab(arcade, now),
              HubTab.party => _partyTab(arcade),
              HubTab.passAndPlay => _passAndPlayTab(),
            },
            const SizedBox(height: 28),
            const _Padded(ArcadeFooterMark('AniArcade')),
          ],
        ),
      ),
    );
  }

  List<Widget> _soloTab(ArcadeState arcade, DateTime now) {
    final hero = ArcadeMode.levelUp.first;
    Widget tile(ArcadeMode mode) => _tile(mode, arcade, now);
    return [
      const _Padded(ArcadeSectionTitle('Level-Up Games')),
      const SizedBox(height: 10),
      _Padded(
        DailyTicket(
          key: Key('mode-${hero.name}'),
          mode: hero,
          kicker: 'DAILY · POSTER',
          status: _statusFor(hero, arcade),
          stamped: _doneToday(hero, arcade, now),
          onTap: _openFor(hero),
        ),
      ),
      const SizedBox(height: 12),
      _Padded(
        FeaturedModeGrid(
          modes: ArcadeMode.levelUp.skip(1).toList(),
          tileFor: tile,
        ),
      ),
      const SizedBox(height: 20),
      const _Padded(ArcadeSectionTitle('Just for Fun')),
      const SizedBox(height: 4),
      const _Padded(_Note('Rank and debate. These give no level XP.')),
      const SizedBox(height: 10),
      _Padded(FeaturedModeGrid(modes: ArcadeMode.justForFun, tileFor: tile)),
    ];
  }

  List<Widget> _partyTab(ArcadeState arcade) {
    final hero = ArcadeMode.squadBuilder;
    return [
      const _Padded(_Note('These party games give no level XP.')),
      const SizedBox(height: 10),
      _Padded(
        DailyTicket(
          key: Key('mode-${hero.name}'),
          mode: hero,
          kicker: 'PARTY · LIVE',
          badge: '1v1 AUCTION',
          status: _statusFor(hero, arcade),
          stamped: false,
          onTap: _openFor(hero),
        ),
      ),
      const SizedBox(height: 12),
      _Padded(
        PartyModeCard(
          key: const Key('mode-animeImposter'),
          mode: ArcadeMode.animeImposter,
          tag: '3–8P · ROOM / PASS',
          onTap: _openFor(ArcadeMode.animeImposter),
        ),
      ),
      const SizedBox(height: 12),
      _Padded(
        PartyModeCard(
          key: const Key('mode-animeGuessWho'),
          mode: ArcadeMode.animeGuessWho,
          tag: '1v1 · ROOM / BOT',
          onTap: _openFor(ArcadeMode.animeGuessWho),
        ),
      ),
    ];
  }

  List<Widget> _passAndPlayTab() => [
    _Padded(
      PartyModeCard(
        key: const Key('mode-passTheBomb'),
        mode: ArcadeMode.passTheBomb,
        tag: '2P+ · ONE PHONE',
        onTap: _openFor(ArcadeMode.passTheBomb),
      ),
    ),
    const SizedBox(height: 12),
    _Padded(
      PartyModeCard(
        key: const Key('mode-foreheadCharades'),
        mode: ArcadeMode.foreheadCharades,
        tag: '2P+ · ONE PHONE',
        onTap: _openFor(ArcadeMode.foreheadCharades),
      ),
    ),
  ];

  Widget _tile(ArcadeMode mode, ArcadeState arcade, DateTime now) =>
      BentoModeTile(
        key: Key('mode-${mode.name}'),
        mode: mode,
        status: _statusFor(mode, arcade),
        stamped: _doneToday(mode, arcade, now),
        onTap: _openFor(mode),
      );

  VoidCallback? _openFor(ArcadeMode mode) =>
      mode.isAvailable && mode.route != null ? () => _push(mode.route!) : null;

  /// The tick mark: a round of [mode] was finished today. Every mode that
  /// records a run stores it under its own name. Lifetime progress is what the
  /// Passport stamps show.
  static bool _doneToday(ArcadeMode mode, ArcadeState s, DateTime now) =>
      s.bonus(mode.name).completedOn(now);

  static String _statusFor(ArcadeMode mode, ArcadeState s) {
    if (!mode.isAvailable) return 'Coming soon';
    return switch (mode) {
      ArcadeMode.blindRank when s.bonus(mode.name).plays > 0 =>
        'Ranked ${s.bonus(mode.name).plays}x',
      ArcadeMode.animeBlitz || ArcadeMode.sealClash
          when s.bonus(mode.name).highScore > 0 =>
        'Best ${s.bonus(mode.name).highScore}',
      // `dailyDrop.dateKey` is always rolled to today.
      ArcadeMode.posterSnipe
          when s.posterSnipe.isFinished &&
              s.posterSnipe.dateKey == s.dailyDrop.dateKey =>
        'Done today',
      _ => 'Play',
    };
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: context.arcadeText.bodySmall!.copyWith(
      color: context.arcade.inkMuted,
    ),
  );
}

class _Padded extends StatelessWidget {
  const _Padded(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: context.arcade.gutter),
    child: child,
  );
}

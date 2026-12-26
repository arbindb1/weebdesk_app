import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/fx/arcade_fx.dart';
import '../../../core/storage/arcade_state/date_key.dart';
import '../../../core/ui/arcade_error_card.dart';
import '../../../core/ui/arcade_icon_tile.dart';
import '../../../core/ui/arcade_screen_header.dart';
import '../../../core/ui/arcade_sheet.dart';
import '../../../core/ui/arcade_tile.dart';
import '../application/league_controller.dart';
import '../domain/league_models.dart';
import 'widgets/division_header.dart';
import 'widgets/global_elo_tab.dart';
import 'widgets/league_mode_switcher.dart';
import 'widgets/league_history_sheet.dart';
import 'widgets/league_leaderboard.dart';
import 'widgets/league_result_dialog.dart';
import 'widgets/standing_strip.dart';

class LeaguesScreen extends ConsumerStatefulWidget {
  const LeaguesScreen({super.key});

  @override
  ConsumerState<LeaguesScreen> createState() => _LeaguesScreenState();
}

class _LeaguesScreenState extends ConsumerState<LeaguesScreen> {
  late final AppLifecycleListener _lifecycle;
  bool _visible = false;
  bool _dialogOpen = false;
  LeagueBoard _board = LeagueBoard.weekly;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (_visible) _refresh();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The tab stays alive offstage: re-fetch each time it comes back.
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible && !_visible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _refresh();
      });
    }
    _visible = visible;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _refresh() =>
      ref.read(leagueControllerProvider.notifier).refresh();

  Future<void> _showResult(UnclaimedLeagueResult result) async {
    if (_dialogOpen) return;
    _dialogOpen = true;
    // Heavy haptic and confetti for a promotion or a podium finish.
    if (result.outcome == LeagueOutcome.promoted || result.finalRank <= 3) {
      ArcadeFx.celebrate(context);
    }
    await showDialog<void>(
      context: context,
      builder: (_) => LeagueResultDialog(result: result),
    );
    _dialogOpen = false;
  }

  /// Opens the modal by itself, once per result, only on a visible screen.
  void _autoPresent(UnclaimedLeagueResult result) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_visible || _dialogOpen) return;
      final first = ref
          .read(leagueControllerProvider.notifier)
          .takePresentation(result.participantId);
      if (first) _showResult(result);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(leagueControllerProvider);
    final t = context.arcade;

    // A saved copy may hold a result claimed since: wait for the server.
    final unclaimed = state.snapshot?.unclaimedResult;
    if (_visible && state.synced && unclaimed != null) _autoPresent(unclaimed);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ArcadeScreenHeader(
              title: 'Weekly League',
              accent: t.connections,
              actions: [
                ArcadeIconTile(
                  key: const Key('league-history'),
                  icon: Icons.history_rounded,
                  label: 'League history',
                  accent: t.surface,
                  onTap: () => showArcadeSheet<void>(
                    context,
                    const LeagueHistorySheet(),
                  ),
                ),
              ],
            ),
            LeagueModeSwitcher(
              value: _board,
              onChanged: (b) => setState(() => _board = b),
            ),
            Expanded(
              child: _board == LeagueBoard.globalElo
                  ? const GlobalEloTab()
                  : _body(context, state),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context, LeagueState state) {
    final t = context.arcade;
    final snapshot = state.snapshot;

    if (snapshot == null) {
      final error = state.error;
      if (error == null) {
        return const Center(child: CircularProgressIndicator());
      }
      return ArcadeErrorView(
        message: error,
        accent: t.connections,
        onRetry: _refresh,
      );
    }

    final unclaimed = snapshot.unclaimedResult;
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, 32),
        children: [
          if (state.error != null) ...[
            _OfflinePill(onRetry: _refresh),
            const SizedBox(height: 8),
          ],
          DivisionHeader(
            tier: snapshot.tier,
            endsAt: snapshot.season.endsAt,
            clock: ref.watch(clockProvider),
            onEnded: _refresh,
          ),
          const SizedBox(height: 16),
          if (unclaimed != null) ...[
            ArcadeTile(
              filled: true,
              accent: t.dailyDrop,
              semanticLabel: 'Claim your weekly reward',
              onTap: () => _showResult(unclaimed),
              child: Row(
                children: [
                  Icon(Icons.redeem_rounded, color: t.ink),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Weekly reward waiting',
                      style: context.arcadeText.titleMedium,
                    ),
                  ),
                  Icon(Icons.arrow_forward_rounded, color: t.ink),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          StandingStrip(standing: snapshot.myStanding),
          const SizedBox(height: 16),
          LeagueLeaderboard(snapshot: snapshot),
        ],
      ),
    );
  }
}

/// Subtle "showing the saved copy" note with a retry.
class _OfflinePill extends StatelessWidget {
  const _OfflinePill({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Center(
      child: ArcadeTile(
        key: const Key('league-offline'),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        semanticLabel: 'Offline, showing saved league. Retry',
        onTap: onRetry,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 18, color: t.inkMuted),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'Offline · tap to retry',
                style: context.arcadeText.labelSmall,
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.refresh_rounded, size: 18, color: t.inkMuted),
          ],
        ),
      ),
    );
  }
}

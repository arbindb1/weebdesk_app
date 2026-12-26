import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../presentation/widgets/pvp_forfeit_sheet.dart';
import '../../presentation/widgets/pvp_match_result_view.dart';
import '../application/anime_chain_match_controller.dart';
import '../domain/anime_chain_models.dart';
import 'widgets/chain_countdown_overlay.dart';
import 'widgets/chain_hud.dart';
import 'widgets/chain_input_dock.dart';
import 'widgets/chain_timeline.dart';
import 'widgets/chain_turn_banner.dart';

/// Live Anime Chain 1v1 arena, driven by the server-synced controller.
class AnimeChainPvpScreen extends ConsumerStatefulWidget {
  const AnimeChainPvpScreen({super.key, required this.roomCode});

  final String roomCode;

  @override
  ConsumerState<AnimeChainPvpScreen> createState() =>
      _AnimeChainPvpScreenState();
}

class _AnimeChainPvpScreenState extends ConsumerState<AnimeChainPvpScreen> {
  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();

  late final _provider = animeChainMatchControllerProvider(widget.roomCode);

  AnimeChainMatchController get _ctrl => ref.read(_provider.notifier);

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _confirmForfeit() async {
    final ranked = ref.read(_provider).room?.isRanked ?? false;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (_) => PvpForfeitSheet(ranked: ranked),
    );
    if (ok == true) await _ctrl.forfeit();
  }

  Future<void> _submit({int? animeId, String? title}) async {
    final ok = await _ctrl.submitLink(animeId: animeId, title: title);
    if (ok && mounted) _text.clear();
  }

  void _submitText() {
    final v = _text.text.trim();
    if (v.isNotEmpty) _submit(title: v);
  }

  void _onTyped(String v) {
    _ctrl.clearInlineError();
    _ctrl.searchSuggestions(v);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(_provider.select((s) => s.phase), (prev, next) {
      if (next == AnimeChainPhase.finished &&
          prev != AnimeChainPhase.finished) {
        _focus.unfocus();
        final st = ref.read(_provider);
        if (pvpOutcome(st.settlement, st.myId) == PvpOutcome.victory) {
          HapticFeedback.heavyImpact();
        }
      }
    });
    // Focus on each new turn of mine only; never fights a manual dismissal.
    ref.listen(_provider.select((s) => (s.isMyTurn, s.turnNumber)), (
      prev,
      next,
    ) {
      if (!next.$1) {
        _focus.unfocus();
        _text.clear();
      } else if (prev == null || !prev.$1) {
        _focus.requestFocus();
      }
    });
    final s = ref.watch(_provider);

    return PopScope(
      canPop: s.isFinished || s.room == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmForfeit();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: SafeArea(child: _body(context, s)),
      ),
    );
  }

  Widget _body(BuildContext context, AnimeChainMatchState s) {
    final t = context.arcade;
    final text = context.arcadeText;
    if (s.room == null) {
      if (s.loading) return const Center(child: CircularProgressIndicator());
      return Center(
        child: Padding(
          padding: EdgeInsets.all(t.gutter),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 14,
            children: [
              Text(
                s.error ?? 'Could not load this match.',
                textAlign: TextAlign.center,
                style: text.bodyLarge!.copyWith(color: t.ink),
              ),
              ArcadeButton(
                label: 'Try Again',
                accent: t.malClash,
                onPressed: _ctrl.retry,
              ),
              ArcadeButton(
                label: 'Back',
                accent: t.surface,
                variant: ArcadeButtonVariant.outline,
                onPressed: () => context.go('/arcade/multiplayer'),
              ),
            ],
          ),
        ),
      );
    }
    final room = s.room!;
    if (s.isFinished) {
      final reason = s.settlement?.reason;
      return PvpMatchResultView(
        room: room,
        myId: s.myId,
        scores: s.scores,
        settlement: s.settlement,
        accent: ArcadePalette.dailyDrop,
        reasonLabel: switch (reason) {
          AnimeChainReason.livesDepleted => 'Knockout — Out of Lives',
          AnimeChainReason.maxTurns => '${s.maxTurns}-Turn Score Win',
          _ => null,
        },
        livesOf: (id) =>
            s.lives[id] ?? s.settlement?.players[id]?.livesRemaining,
        footerBadge: '🔗 ${s.chainLength}-Link Chain',
      );
    }

    AnimeChainMatchState read() => ref.read(_provider);
    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(t.gutter, 2, t.gutter, 8),
          child: Column(
            spacing: 8,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Forfeit',
                    icon: Icon(Icons.close_rounded, color: t.ink),
                    onPressed: _confirmForfeit,
                  ),
                  Expanded(child: ChainHud(s: s)),
                ],
              ),
              ChainTurnBanner(read: read),
              Expanded(
                child: ChainTimeline(chain: s.chain, room: room),
              ),
              ChainInputDock(
                s: s,
                textController: _text,
                focusNode: _focus,
                onChanged: _onTyped,
                onSubmitText: _submitText,
                onPick: (it) => _submit(animeId: it.animeId, title: it.title),
              ),
            ],
          ),
        ),
        if (s.phase == AnimeChainPhase.countdown)
          Positioned.fill(child: ChainCountdownOverlay(read: read)),
      ],
    );
  }
}

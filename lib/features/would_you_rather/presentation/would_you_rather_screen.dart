import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/audio/arcade_sfx_service.dart';
import '../../../core/sharing/image_sharer.dart';
import '../../../core/sharing/share_card_renderer.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/storage/seen_questions_store.dart';
import '../../../core/ui/mascot_avatar.dart';
import '../../arcade/domain/arcade_mode.dart';
import '../../progression/presentation/match_reward_recorder.dart';
import '../data/would_you_rather_repository.dart';
import '../domain/dilemma.dart';
import 'widgets/wyr_chrome.dart';
import 'widgets/wyr_option_card.dart';
import 'widgets/wyr_reveal_panel.dart';
import 'widgets/wyr_share_card.dart';

class WouldYouRatherScreen extends ConsumerStatefulWidget {
  const WouldYouRatherScreen({super.key});

  @override
  ConsumerState<WouldYouRatherScreen> createState() =>
      _WouldYouRatherScreenState();
}

class _WouldYouRatherScreenState extends ConsumerState<WouldYouRatherScreen> {
  final ScrollController _scroll = ScrollController();
  int _index = 0;
  DilemmaChoice? _choice;

  /// Shuffled once per session so rounds don't repeat in a fixed order.
  List<Dilemma>? _order;

  /// The current dilemma with its final split; null until the vote settles.
  Dilemma? _result;
  bool _sharing = false;
  bool _stamped = false;

  /// Settled votes this visit; every [_votesPerReward]th pays out.
  int _votes = 0;
  static const int _votesPerReward = 5;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _pick(
    DilemmaDeck deck,
    Dilemma dilemma,
    DilemmaChoice choice,
  ) async {
    if (_choice != null) return;
    HapticFeedback.mediumImpact();
    final sfx = ref.read(arcadeSfxServiceProvider)..play(ArcadeSound.tap);
    setState(() => _choice = choice);
    _stampPassport();
    if (!deck.isMock) {
      ref
          .read(seenQuestionsStoreProvider)
          .record(SeenQuestionsStore.wouldYouRather, dilemma.id);
    }
    final percentA = deck.isMock
        ? dilemma.percentA
        : await ref
              .read(wouldYouRatherRepositoryProvider)
              .vote(dilemma, choice);
    if (!mounted) return;
    final result = dilemma.withPercentA(percentA);
    setState(() {
      _result = result;
      _votes++;
    });
    final agree = result.agreement(choice);
    if (agree < 35) {
      sfx.play(ArcadeSound.redFlag);
    } else if (agree >= 50) {
      sfx.play(ArcadeSound.win);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
    });
  }

  /// First answer of the session earns the Would You Rather passport stamp.
  void _stampPassport() {
    if (_stamped) return;
    _stamped = true;
    ref
        .read(arcadeStateControllerProvider.notifier)
        .recordBonusRun(ArcadeMode.wouldYouRather.name);
  }

  void _next() {
    if (_result == null) return;
    HapticFeedback.selectionClick();
    setState(() {
      _index++;
      _choice = null;
      _result = null;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _share(Dilemma result, DilemmaChoice choice) async {
    if (_sharing) return;
    setState(() => _sharing = true);
    final messenger = ScaffoldMessenger.of(context);
    final sharer = ref.read(imageSharerProvider);
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    try {
      final bytes = await ref
          .read(shareCardRendererProvider)
          .renderPng(context, WyrShareCard(dilemma: result, choice: choice));
      await sharer.shareImage(
        bytes,
        fileName: datedPngName('would_you_rather', DateTime.now()),
        origin: origin,
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text("Couldn't share the card. Try again.")),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  void _back() => context.canPop() ? context.pop() : context.go('/arcade');

  @override
  Widget build(BuildContext context) {
    final deck = ref.watch(dilemmaDeckProvider).valueOrNull;
    final t = context.arcade;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(t.gutter / 2, t.gutter / 2, 0, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: WyrIconButton(
                  icon: Icons.arrow_back,
                  label: 'Back',
                  onTap: _back,
                ),
              ),
            ),
            Expanded(
              // The repository never throws, so no data means still loading.
              child: deck == null
                  ? const Center(child: CircularProgressIndicator())
                  : _buildRound(deck),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRound(DilemmaDeck deck) {
    final order = _order ??= ([...deck.dilemmas]..shuffle(Random()));
    final dilemma = order[_index % order.length];
    final shown = _result ?? dilemma;
    final choice = _choice;
    final result = _result;
    final t = context.arcade;

    return SingleChildScrollView(
      controller: _scroll,
      padding: EdgeInsets.fromLTRB(t.gutter, 8, t.gutter, t.gutter),
      child: Column(
        key: ValueKey(_index),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: CategoryPill(dilemma.displayCategory.label)),
          const SizedBox(height: 16),
          WyrOptionCard(
            text: dilemma.optionA,
            imageUrl: dilemma.imageA,
            color: t.redFlag,
            percent: result?.percentA,
            isPicked: choice == DilemmaChoice.a,
            onTap: choice == null
                ? () => _pick(deck, dilemma, DilemmaChoice.a)
                : null,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Center(child: OrBadge()),
          ),
          WyrOptionCard(
            text: dilemma.optionB,
            imageUrl: dilemma.imageB,
            color: t.malClash,
            percent: result?.percentB,
            isPicked: choice == DilemmaChoice.b,
            onTap: choice == null
                ? () => _pick(deck, dilemma, DilemmaChoice.b)
                : null,
          ),
          const SizedBox(height: 20),
          if (result != null && choice != null)
            WyrRevealPanel(
              verdict: shown.verdictFor(choice),
              mood: _moodFor(shown.agreement(choice)),
              onNext: _next,
              onShare: () => _share(shown, choice),
              sharing: _sharing,
            ),
          if (result != null && _votes % _votesPerReward == 0) ...[
            const SizedBox(height: 12),
            MatchRewardRecorder(
              key: ValueKey('wyr-reward-$_votes'),
              source: 'would_you_rather',
              won: true,
              score: _votesPerReward,
              roundsPlayed: _votesPerReward,
            ),
          ],
        ],
      ),
    );
  }

  static MascotMood _moodFor(int agree) {
    if (agree < 35) return MascotMood.panic;
    if (agree >= 50) return MascotMood.celebrate;
    return MascotMood.idle;
  }
}

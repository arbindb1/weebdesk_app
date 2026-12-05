import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/sharing/image_sharer.dart';
import '../../../core/sharing/share_card_renderer.dart';
import '../../../core/ui/arcade_button.dart';
import '../data/would_you_rather_repository.dart';
import '../domain/dilemma.dart';
import 'widgets/dilemma_split.dart';
import 'widgets/wyr_chrome.dart';
import 'widgets/wyr_share_card.dart';

class WouldYouRatherScreen extends ConsumerStatefulWidget {
  const WouldYouRatherScreen({super.key});

  @override
  ConsumerState<WouldYouRatherScreen> createState() =>
      _WouldYouRatherScreenState();
}

class _WouldYouRatherScreenState extends ConsumerState<WouldYouRatherScreen> {
  int _index = 0;
  DilemmaChoice? _choice;

  /// The current dilemma with its final split; null until the vote settles.
  Dilemma? _result;
  bool _sharing = false;

  Future<void> _pick(
    DilemmaDeck deck,
    Dilemma dilemma,
    DilemmaChoice choice,
  ) async {
    if (_choice != null) return;
    HapticFeedback.mediumImpact();
    setState(() => _choice = choice);
    final percentA = deck.isMock
        ? dilemma.percentA
        : await ref
              .read(wouldYouRatherRepositoryProvider)
              .vote(dilemma, choice);
    if (!mounted) return;
    setState(() => _result = dilemma.withPercentA(percentA));
  }

  void _next() {
    if (_result == null) return;
    HapticFeedback.selectionClick();
    setState(() {
      _index++;
      _choice = null;
      _result = null;
    });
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
    final result = _result;
    final choice = _choice;

    return Scaffold(
      body: Stack(
        // Without this the Stack shrinks to the button row.
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            // The repository never throws, so no data means still loading.
            child: deck == null
                ? const Center(child: CircularProgressIndicator())
                : _buildRound(deck),
          ),
          if (result != null)
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.all(context.arcade.gutter),
                  child: SizedBox(
                    width: double.infinity,
                    child: ArcadeButton(
                      key: const Key('wyr-next'),
                      label: 'Next',
                      icon: Icons.arrow_forward_rounded,
                      accent: context.arcade.dailyDrop,
                      onPressed: _next,
                    ),
                  ),
                ),
              ),
            ),
          Align(
            alignment: Alignment.topCenter,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.all(context.arcade.gutter / 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    WyrIconButton(
                      icon: Icons.arrow_back,
                      label: 'Back',
                      onTap: _back,
                    ),
                    if (result != null && choice != null)
                      WyrIconButton(
                        icon: Icons.ios_share,
                        label: 'Share',
                        onTap: _sharing ? null : () => _share(result, choice),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRound(DilemmaDeck deck) {
    final dilemma = deck.dilemmas[_index % deck.dilemmas.length];
    final revealed = _result != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: revealed ? _next : null,
      onHorizontalDragEnd: revealed ? (_) => _next() : null,
      onVerticalDragEnd: revealed ? (_) => _next() : null,
      child: DilemmaSplit(
        key: ValueKey(_index),
        dilemma: _result ?? dilemma,
        choice: _choice,
        revealed: revealed,
        onPick: (choice) => _pick(deck, dilemma, choice),
      ),
    );
  }
}

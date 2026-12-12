import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../application/imposter_local_controller.dart';
import '../../domain/imposter_models.dart';
import 'imposter_phone_setup.dart';
import 'imposter_result_view.dart';
import 'imposter_widgets.dart';

/// Routes the Pass the Phone phases.
class ImposterPhoneTab extends ConsumerWidget {
  const ImposterPhoneTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(imposterLocalControllerProvider);
    final c = ref.read(imposterLocalControllerProvider.notifier);
    return switch (s.phase) {
      LocalPhase.setup => const ImposterPhoneSetup(),
      LocalPhase.pass => _PassView(
        // A new key per player wipes the peek state between hand-offs.
        key: ValueKey('pass-${s.passIndex}'),
        name: s.names[s.passIndex],
        secret: ImposterSecret(
          isImposter: s.passIndex == s.imposterIndex,
          character: s.character,
        ),
        isLast: s.passIndex == s.names.length - 1,
        onDone: c.nextPass,
      ),
      LocalPhase.discuss => _DiscussView(seconds: s.secondsLeft, onVote: c.goVote),
      LocalPhase.vote => _VoteView(names: s.names, onAccuse: c.accuse),
      LocalPhase.result => ImposterResultView(
        imposterName: s.names[s.imposterIndex],
        character: s.character!,
        won: s.crewWon,
        clues: const [],
        nextLabel: 'Play Again',
        onNext: c.playAgain,
      ),
    };
  }
}

class _PassView extends StatefulWidget {
  const _PassView({
    super.key,
    required this.name,
    required this.secret,
    required this.isLast,
    required this.onDone,
  });

  final String name;
  final ImposterSecret secret;
  final bool isLast;
  final VoidCallback onDone;

  @override
  State<_PassView> createState() => _PassViewState();
}

class _PassViewState extends State<_PassView> {
  bool _peeking = false;
  bool _peeked = false;

  void _set(bool v) {
    if (v) HapticFeedback.selectionClick();
    setState(() {
      _peeking = v;
      if (v) _peeked = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return ListView(
      padding: EdgeInsets.fromLTRB(t.gutter, 16, t.gutter, 32),
      children: [
        Text('PASS THE PHONE TO', style: text.labelSmall, textAlign: TextAlign.center),
        Text(
          widget.name,
          style: text.headlineMedium,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 16),
        Listener(
          onPointerDown: (_) => _set(true),
          onPointerUp: (_) => _set(false),
          onPointerCancel: (_) => _set(false),
          child: Semantics(
            button: true,
            label: 'Hold to peek at your role',
            child: ArcadeTile(
              filled: !_peeking,
              accent: imposterAccent(context),
              child: SizedBox(
                height: 190,
                child: Center(
                  child: _peeking
                      ? SecretCardBody(secret: widget.secret, portraitSize: 150)
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.visibility_rounded, size: 40),
                            const SizedBox(height: 8),
                            Text('HOLD TO PEEK', style: text.titleLarge),
                            Text('Release to hide', style: text.bodySmall!.copyWith(color: t.ink)),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        ArcadeButton(
          label: widget.isLast ? 'Start discussing' : 'Got it, pass on',
          accent: t.blindRank,
          icon: Icons.arrow_forward_rounded,
          onPressed: _peeked && !_peeking ? widget.onDone : null,
        ),
      ],
    );
  }
}

class _DiscussView extends StatelessWidget {
  const _DiscussView({required this.seconds, required this.onVote});

  final int seconds;
  final VoidCallback onVote;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final m = seconds ~/ 60;
    final s = (seconds % 60).toString().padLeft(2, '0');
    return ListView(
      padding: EdgeInsets.fromLTRB(t.gutter, 24, t.gutter, 32),
      children: [
        Text('DISCUSS OUT LOUD', style: text.labelSmall, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(
          '$m:$s',
          textAlign: TextAlign.center,
          style: text.displayLarge!.tabular,
        ),
        const SizedBox(height: 8),
        Text(
          'Take turns saying one word about the character. Who is faking it?',
          textAlign: TextAlign.center,
          style: text.bodyMedium,
        ),
        const SizedBox(height: 24),
        ArcadeButton(
          label: 'Vote now',
          accent: t.redFlag,
          icon: Icons.how_to_vote_rounded,
          onPressed: onVote,
        ),
      ],
    );
  }
}

class _VoteView extends StatelessWidget {
  const _VoteView({required this.names, required this.onAccuse});

  final List<String> names;
  final ValueChanged<int> onAccuse;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return ListView(
      padding: EdgeInsets.fromLTRB(t.gutter, 16, t.gutter, 32),
      children: [
        Text(
          'Count hands. Who does the group accuse?',
          textAlign: TextAlign.center,
          style: text.titleMedium,
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.8,
          children: [
            for (var i = 0; i < names.length; i++)
              ArcadeTile(
                onTap: () => onAccuse(i),
                semanticLabel: 'Accuse ${names[i]}',
                padding: const EdgeInsets.all(8),
                child: Center(
                  child: Text(
                    names[i],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: text.titleMedium,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

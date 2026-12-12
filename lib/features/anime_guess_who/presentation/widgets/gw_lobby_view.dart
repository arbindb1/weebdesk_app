import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/arcade_screen_header.dart';
import '../../application/guess_who_controller.dart';

class GwLobbyView extends ConsumerStatefulWidget {
  const GwLobbyView({super.key});

  @override
  ConsumerState<GwLobbyView> createState() => _GwLobbyViewState();
}

class _GwLobbyViewState extends ConsumerState<GwLobbyView> {
  late final TextEditingController _name = TextEditingController(
    text: ref.read(guessWhoControllerProvider).nickname,
  );
  final TextEditingController _code = TextEditingController();
  bool _joining = false;

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final s = ref.watch(guessWhoControllerProvider);
    final c = ref.read(guessWhoControllerProvider.notifier);
    final text = context.arcadeText;

    return ListView(
      padding: EdgeInsets.only(bottom: 24, left: t.gutter, right: t.gutter),
      children: [
        Transform.translate(
          offset: Offset(-t.gutter, 0),
          child: SizedBox(
            width: MediaQuery.sizeOf(context).width,
            child: ArcadeScreenHeader(
              title: 'Guess Who',
              eyebrow: '1v1 ELIMINATION',
              accent: t.characterWordle,
            ),
          ),
        ),
        Text(
          'Pick a secret character. Ask yes/no questions. Narrow it down and guess your rival\'s pick first.',
          style: text.bodySmall,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _name,
          maxLength: 24,
          textCapitalization: TextCapitalization.words,
          onChanged: c.setNickname,
          style: text.titleMedium,
          decoration: const InputDecoration(
            labelText: 'Nickname',
            counterText: '',
          ),
        ),
        const SizedBox(height: 16),
        ArcadeButton(
          label: 'Create Room',
          icon: Icons.add_circle_outline_rounded,
          accent: t.blindRank,
          loading: s.busy && !_joining,
          onPressed: s.busy ? null : c.createRoom,
        ),
        const SizedBox(height: 10),
        ArcadeButton(
          label: _joining ? 'Back' : 'Join Room',
          icon: _joining ? Icons.arrow_back_rounded : Icons.login_rounded,
          accent: t.malClash,
          variant: ArcadeButtonVariant.outline,
          onPressed: s.busy ? null : () => setState(() => _joining = !_joining),
        ),
        if (_joining) ...[
          const SizedBox(height: 10),
          TextField(
            controller: _code,
            autofocus: true,
            maxLength: 6,
            textAlign: TextAlign.center,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
            ],
            style: text.headlineSmall!.copyWith(letterSpacing: 6),
            decoration: const InputDecoration(
              hintText: 'ROOM CODE',
              counterText: '',
            ),
          ),
          const SizedBox(height: 10),
          ArcadeButton(
            label: 'Enter Room',
            accent: t.malClash,
            loading: s.busy,
            onPressed: s.busy ? null : () => c.joinRoom(_code.text),
          ),
        ],
        const SizedBox(height: 10),
        ArcadeButton(
          label: 'Play vs Rival Bot',
          icon: Icons.smart_toy_outlined,
          accent: t.dailyDrop,
          onPressed: s.busy ? null : c.playBot,
        ),
        if (s.error != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: t.redFlag,
              borderRadius: BorderRadius.circular(12),
              border: t.outline,
            ),
            child: Text(s.error!, style: text.titleSmall),
          ),
        ],
      ],
    );
  }
}

/// Host view while waiting for a rival to join.
class GwWaitingJoinView extends ConsumerStatefulWidget {
  const GwWaitingJoinView({super.key});

  @override
  ConsumerState<GwWaitingJoinView> createState() => _GwWaitingJoinViewState();
}

class _GwWaitingJoinViewState extends ConsumerState<GwWaitingJoinView> {
  bool _copied = false;

  Future<void> _copy(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (mounted) setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final code =
        ref.watch(guessWhoControllerProvider.select((s) => s.code)) ?? '------';
    final text = context.arcadeText;

    return Padding(
      padding: EdgeInsets.all(t.gutter),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('ROOM CODE', style: text.labelMedium),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(
              color: t.dailyDrop,
              borderRadius: t.borderRadius,
              border: t.outline,
              boxShadow: t.hardShadow,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                code,
                style: text.displayMedium!.copyWith(letterSpacing: 8),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ArcadeButton(
            label: _copied ? 'Copied!' : 'Copy Code',
            icon: _copied ? Icons.check_rounded : Icons.copy_rounded,
            accent: t.malClash,
            onPressed: () => _copy(code),
          ),
          const SizedBox(height: 24),
          SizedBox.square(
            dimension: 28,
            child: CircularProgressIndicator(strokeWidth: 3, color: t.ink),
          ),
          const SizedBox(height: 10),
          Text('Waiting for a rival to join...', style: text.titleMedium),
          const SizedBox(height: 24),
          ArcadeButton(
            label: 'Cancel',
            accent: t.redFlag,
            variant: ArcadeButtonVariant.outline,
            onPressed: ref.read(guessWhoControllerProvider.notifier).leave,
          ),
        ],
      ),
    );
  }
}

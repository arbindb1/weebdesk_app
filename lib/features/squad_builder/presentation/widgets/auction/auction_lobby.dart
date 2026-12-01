import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_button.dart';
import '../../../../../core/ui/arcade_screen_header.dart';
import '../../../application/squad_auction_controller.dart';

/// Nickname plus three big ways to start a match.
class AuctionLobby extends ConsumerStatefulWidget {
  const AuctionLobby({super.key});

  @override
  ConsumerState<AuctionLobby> createState() => _AuctionLobbyState();
}

class _AuctionLobbyState extends ConsumerState<AuctionLobby> {
  final _name = TextEditingController();
  final _code = TextEditingController();
  bool _joining = false;

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  String get _nickname {
    final name = _name.text.trim();
    return name.isEmpty ? 'Player' : name;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final (busy, error) = ref.watch(
      squadAuctionProvider.select((s) => (s.busy, s.error)),
    );
    final controller = ref.read(squadAuctionProvider.notifier);

    void join() {
      if (_code.text.length == 6) {
        controller.joinRoom(_code.text, _nickname);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ArcadeScreenHeader(
          title: 'Squad Auction',
          eyebrow: '1v1 blind bid',
          accent: t.arena,
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, t.gutter),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                TextField(
                  controller: _name,
                  maxLength: 24,
                  textInputAction: TextInputAction.done,
                  style: text.titleMedium,
                  decoration: const InputDecoration(
                    hintText: 'Your nickname',
                    counterText: '',
                    isDense: true,
                  ),
                ),
                ArcadeButton(
                  label: 'Create Room',
                  icon: Icons.add_rounded,
                  accent: t.arena,
                  onPressed: busy
                      ? null
                      : () => controller.createRoom(_nickname),
                ),
                ArcadeButton(
                  label: 'Join Room',
                  icon: Icons.login_rounded,
                  accent: t.malClash,
                  onPressed: busy
                      ? null
                      : () => setState(() => _joining = !_joining),
                ),
                if (_joining) ...[
                  TextField(
                    controller: _code,
                    autofocus: true,
                    textAlign: TextAlign.center,
                    textCapitalization: TextCapitalization.characters,
                    style: text.headlineMedium!.copyWith(letterSpacing: 4),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp('[a-zA-Z0-9]')),
                      LengthLimitingTextInputFormatter(6),
                    ],
                    decoration: const InputDecoration(
                      hintText: 'CODE',
                      isDense: true,
                    ),
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => join(),
                  ),
                  ArcadeButton(
                    label: 'Enter Room',
                    accent: t.malClash,
                    onPressed: busy || _code.text.length != 6 ? null : join,
                  ),
                ],
                ArcadeButton(
                  label: 'Play vs Rival Bot',
                  icon: Icons.smart_toy_outlined,
                  accent: t.dailyDrop,
                  onPressed: busy ? null : () => controller.playBot(_nickname),
                ),
                if (busy)
                  Text(
                    'Connecting…',
                    textAlign: TextAlign.center,
                    style: text.titleMedium,
                  ),
                if (error != null)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      error,
                      textAlign: TextAlign.center,
                      style: text.titleMedium,
                    ),
                  ),
                Text(
                  '10 mystery lots. \$100 each. Draft 5 fighters.',
                  textAlign: TextAlign.center,
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../application/imposter_room_controller.dart';
import 'imposter_widgets.dart';

/// Create / join forms for an online room.
class ImposterOnlineTab extends ConsumerStatefulWidget {
  const ImposterOnlineTab({super.key});

  @override
  ConsumerState<ImposterOnlineTab> createState() => _ImposterOnlineTabState();
}

class _ImposterOnlineTabState extends ConsumerState<ImposterOnlineTab> {
  final _nick = TextEditingController();
  final _code = TextEditingController();
  int _rounds = 1;
  bool _hint = false;

  @override
  void dispose() {
    _nick.dispose();
    _code.dispose();
    super.dispose();
  }

  String get _nickname => _nick.text.trim();

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final accent = imposterAccent(context);
    final state = ref.watch(imposterRoomControllerProvider);
    final controller = ref.read(imposterRoomControllerProvider.notifier);
    final busy = state.busy;
    final nickOk = _nickname.isNotEmpty;
    final codeOk = _code.text.trim().length == 6;

    return ListView(
      padding: EdgeInsets.fromLTRB(t.gutter, 12, t.gutter, 32),
      children: [
        TextField(
          controller: _nick,
          maxLength: 16,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Your nickname',
            counterText: '',
          ),
        ),
        const SizedBox(height: 16),
        ArcadeTile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('CREATE ROOM', style: text.labelSmall),
              const SizedBox(height: 10),
              ImposterTabs(
                labels: const ['1 Clue Round', '2 Clue Rounds'],
                index: _rounds - 1,
                onChanged: (i) => setState(() => _rounds = i + 1),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                activeTrackColor: accent,
                title: Text('Imposter hint', style: text.titleMedium),
                subtitle: Text(
                  'Imposter sees a vague series hint',
                  style: text.bodySmall,
                ),
                value: _hint,
                onChanged: (v) => setState(() => _hint = v),
              ),
              ArcadeButton(
                label: 'Create Room',
                accent: accent,
                icon: Icons.add_circle_outline_rounded,
                loading: busy,
                onPressed: nickOk
                    // `_nickname` reads the field's text at tap time.
                    ? () => controller.create(
                        nickname: _nickname,
                        clueRounds: _rounds,
                        hint: _hint,
                      )
                    : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ArcadeTile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('JOIN ROOM', style: text.labelSmall),
              const SizedBox(height: 10),
              TextField(
                controller: _code,
                maxLength: 6,
                textCapitalization: TextCapitalization.characters,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
                  TextInputFormatter.withFunction(
                    (_, v) => v.copyWith(text: v.text.toUpperCase()),
                  ),
                ],
                onChanged: (_) => setState(() {}),
                style: text.titleLarge!.copyWith(letterSpacing: 6),
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  hintText: 'ABC123',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 10),
              ArcadeButton(
                label: 'Join Room',
                accent: t.malClash,
                icon: Icons.login_rounded,
                loading: busy,
                onPressed: nickOk && codeOk
                    ? () => controller.join(
                        code: _code.text.trim().toUpperCase(),
                        nickname: _nickname,
                      )
                    : null,
              ),
            ],
          ),
        ),
        if (state.error != null) ...[
          const SizedBox(height: 12),
          Text(
            state.error!,
            textAlign: TextAlign.center,
            style: text.titleMedium!.copyWith(color: t.slashRed),
          ),
        ],
      ],
    );
  }
}

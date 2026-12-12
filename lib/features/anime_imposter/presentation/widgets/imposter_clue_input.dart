import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../domain/imposter_models.dart';
import 'imposter_widgets.dart';

/// 1-word input for the active speaker, or the "waiting" line for everyone
/// else. The guard runs locally before the API is called.
class ImposterClueInput extends StatefulWidget {
  const ImposterClueInput({
    super.key,
    required this.room,
    required this.busy,
    required this.onSend,
  });

  final ImposterRoom room;
  final bool busy;
  final ValueChanged<String> onSend;

  @override
  State<ImposterClueInput> createState() => _ImposterClueInputState();
}

class _ImposterClueInputState extends State<ImposterClueInput> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? get _problem =>
      clueGuard(_controller.text, widget.room.usedWords);

  bool get _canSend =>
      !widget.busy && _controller.text.trim().isNotEmpty && _problem == null;

  void _send() {
    if (!_canSend) return;
    widget.onSend(_controller.text.trim());
    _controller.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final room = widget.room;

    if (!room.myTurn) {
      final speaker = room.turnPlayerId == null
          ? null
          : room.nameOf(room.turnPlayerId!);
      return Center(
        child: Text(
          speaker == null
              ? 'Waiting…'
              : "Waiting for $speaker's 1-word clue...",
          textAlign: TextAlign.center,
          style: text.titleMedium,
        ),
      );
    }

    final problem = _problem;
    final bad = problem != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          autofocus: true,
          maxLength: 20,
          textInputAction: TextInputAction.send,
          inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _send(),
          style: text.titleMedium!.copyWith(color: bad ? t.slashRed : t.ink),
          decoration: InputDecoration(
            hintText: 'Your 1-word clue',
            counterText: '',
            errorText: problem,
            errorStyle: text.labelMedium!.copyWith(color: t.slashRed),
            enabledBorder: bad
                ? OutlineInputBorder(
                    borderRadius: t.borderRadius,
                    borderSide: BorderSide(color: t.slashRed, width: 3),
                  )
                : null,
            focusedBorder: bad
                ? OutlineInputBorder(
                    borderRadius: t.borderRadius,
                    borderSide: BorderSide(color: t.slashRed, width: 3),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 10),
        ArcadeButton(
          label: 'SEND WORD',
          accent: imposterAccent(context),
          icon: Icons.send_rounded,
          loading: widget.busy,
          onPressed: _canSend ? _send : null,
        ),
      ],
    );
  }
}

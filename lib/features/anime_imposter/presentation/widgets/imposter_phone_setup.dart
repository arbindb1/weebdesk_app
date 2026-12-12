import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../application/imposter_local_controller.dart';
import 'imposter_widgets.dart';

/// Pass the Phone: add 3–8 names, then start.
class ImposterPhoneSetup extends ConsumerStatefulWidget {
  const ImposterPhoneSetup({super.key});

  @override
  ConsumerState<ImposterPhoneSetup> createState() => _ImposterPhoneSetupState();
}

class _ImposterPhoneSetupState extends ConsumerState<ImposterPhoneSetup> {
  final _name = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _add() {
    final err = ref
        .read(imposterLocalControllerProvider.notifier)
        .addPlayer(_name.text);
    setState(() => _error = err);
    if (err == null) _name.clear();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final state = ref.watch(imposterLocalControllerProvider);
    final controller = ref.read(imposterLocalControllerProvider.notifier);

    return ListView(
      padding: EdgeInsets.fromLTRB(t.gutter, 12, t.gutter, 32),
      children: [
        Text(
          'One phone, 3–8 friends. Everyone peeks at a secret card, then you '
          'argue it out in person.',
          style: text.bodyMedium,
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _name,
          maxLength: 16,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _add(),
          decoration: InputDecoration(
            labelText: 'Player name',
            counterText: '',
            errorText: _error,
            suffixIcon: IconButton(
              tooltip: 'Add player',
              icon: const Icon(Icons.add_circle_rounded),
              onPressed: _add,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text('PLAYERS ${state.names.length}/${ImposterLocalController.maxPlayers}',
            style: text.labelSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < state.names.length; i++)
              InputChip(
                label: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 110),
                  child: Text(
                    state.names[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelLarge,
                  ),
                ),
                backgroundColor: t.surface,
                side: BorderSide(color: t.ink, width: t.borderWidth),
                shape: const StadiumBorder(),
                onDeleted: () => controller.removePlayer(i),
              ),
          ],
        ),
        const SizedBox(height: 20),
        ArcadeButton(
          label: state.canStart
              ? 'Deal the cards'
              : 'Add ${ImposterLocalController.minPlayers - state.names.length} more',
          accent: imposterAccent(context),
          icon: Icons.style_rounded,
          loading: state.loading,
          onPressed: state.canStart ? controller.start : null,
        ),
      ],
    );
  }
}

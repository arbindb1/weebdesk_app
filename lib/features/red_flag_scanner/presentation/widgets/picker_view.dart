import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../application/red_flag_controller.dart';
import '../../application/scanner_state.dart';
import 'character_list.dart';
import 'pick_slots.dart';
import 'search_field.dart';

/// Pinned slots and search, scrolling results, pinned CTA.
class PickerView extends StatelessWidget {
  const PickerView({super.key, required this.state, required this.controller});

  final ScannerState state;
  final RedFlagController controller;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final side = EdgeInsets.symmetric(horizontal: t.gutter);
    final missing = ScannerState.minPicks - state.picks.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: side,
          child: PickSlots(picks: state.picks, onRemove: controller.remove),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: side,
          child: SearchField(onChanged: controller.search),
        ),
        Expanded(
          child: CharacterList(state: state, controller: controller),
        ),
        if (state.scanError != null)
          Padding(
            padding: side,
            child: Text(
              state.scanError!,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        Padding(
          padding: EdgeInsets.fromLTRB(t.gutter, 8, t.gutter, 12),
          child: ArcadeButton(
            key: const Key('red-flag-scan'),
            label: missing > 0 ? 'Pick $missing more' : 'Scan My Taste',
            icon: Icons.radar,
            accent: t.redFlag,
            loading: state.scanning,
            onPressed: state.canScan ? controller.scan : null,
          ),
        ),
      ],
    );
  }
}

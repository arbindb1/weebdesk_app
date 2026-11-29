import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/fx/arcade_fx.dart';
import '../../../core/ui/arcade_screen_header.dart';
import '../application/red_flag_controller.dart';
import 'widgets/picker_view.dart';
import 'widgets/result_view.dart';

class RedFlagScannerScreen extends ConsumerWidget {
  const RedFlagScannerScreen({super.key});

  /// Below this the header gives its room to the list (keyboard open).
  static const double _compactHeight = 420;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(redFlagControllerProvider);
    final controller = ref.read(redFlagControllerProvider.notifier);

    ref.listen(redFlagControllerProvider.select((s) => s.result), (_, result) {
      if (result == null) return;
      FocusManager.instance.primaryFocus?.unfocus();
      if (result.meter >= 80) {
        ArcadeFx.miss(context, label: 'Run!');
      } else if (result.meter >= 50) {
        ArcadeFx.miss(context, label: 'Yikes!');
      } else {
        ArcadeFx.celebrate(context, label: 'Green flags!');
      }
    });

    final result = state.result;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (constraints.maxHeight >= _compactHeight)
                ArcadeScreenHeader(
                  eyebrow: 'Mode 04 · Diagnosis',
                  title: 'Red Flag Scanner',
                  accent: context.arcade.redFlag,
                ),
              Expanded(
                child: result == null
                    ? PickerView(state: state, controller: controller)
                    : ResultView(
                        result: result,
                        archetype: state.archetype!,
                        onRestart: controller.restart,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

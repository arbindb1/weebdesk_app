import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/features/would_you_rather/data/would_you_rather_repository.dart';
import 'package:weebdesk_app/features/would_you_rather/domain/dilemma.dart';
import 'package:weebdesk_app/features/would_you_rather/presentation/would_you_rather_screen.dart';
import 'package:weebdesk_app/features/would_you_rather/presentation/widgets/dilemma_panel.dart';

import '../../test_utils/screen_sizes.dart';

void main() {
  const deck = DilemmaDeck([
    Dilemma(
      id: 1,
      optionA: 'Own a Death Note',
      optionB: 'Have the power of Geass',
      percentA: 60,
    ),
  ], isMock: true);

  for (final size in [kDesignSize, kSmallSize]) {
    testWidgets('both options fill the screen at $size', (tester) async {
      setScreen(tester, size);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [dilemmaDeckProvider.overrideWith((ref) async => deck)],
          child: MaterialApp(
            theme: ArcadeTheme.light,
            home: const WouldYouRatherScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      // Regression: the halves once collapsed to the height of the back button.
      final panels = find.byType(DilemmaPanel);
      expect(panels, findsNWidgets(2));
      for (var i = 0; i < 2; i++) {
        expect(tester.getSize(panels.at(i)).height, greaterThan(size.height / 3));
      }
    });
  }
}

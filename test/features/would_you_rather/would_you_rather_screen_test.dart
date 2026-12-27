import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/features/would_you_rather/data/would_you_rather_repository.dart';
import 'package:weebdesk_app/features/would_you_rather/domain/dilemma.dart';
import 'package:weebdesk_app/features/would_you_rather/presentation/would_you_rather_screen.dart';
import 'package:weebdesk_app/features/would_you_rather/presentation/widgets/wyr_option_card.dart';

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
    testWidgets('both option cards are full size at $size', (tester) async {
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
      // Regression: the options once collapsed to the height of the back button.
      final cards = find.byType(WyrOptionCard);
      expect(cards, findsNWidgets(2));
      for (var i = 0; i < 2; i++) {
        final card = tester.getSize(cards.at(i));
        // The card scrolls now: full width and at least its 150px floor.
        expect(card.width, greaterThan(size.width * 0.8));
        expect(card.height, greaterThanOrEqualTo(150));
      }
    });
  }
}

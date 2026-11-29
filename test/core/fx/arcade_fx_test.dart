import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/core/fx/arcade_fx.dart';
import 'package:weebdesk_app/core/fx/combo_flame.dart';
import 'package:weebdesk_app/core/fx/score_pop.dart';

void main() {
  late List<Object?> haptics;

  setUp(() {
    haptics = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate') haptics.add(call.arguments);
          return null;
        });
  });

  /// Returns a context below the scope (or with no scope).
  Future<BuildContext> pump(
    WidgetTester tester, {
    bool scope = true,
    bool reduceMotion = false,
  }) async {
    late BuildContext inner;
    final child = Builder(builder: (c) {
      inner = c;
      return const SizedBox.expand();
    });
    await tester.pumpWidget(
      MaterialApp(
        theme: ArcadeTheme.light,
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduceMotion),
          child: scope ? ArcadeFxScope(child: child) : child,
        ),
      ),
    );
    return inner;
  }

  testWidgets('celebrate shows the label, then clears it', (tester) async {
    final context = await pump(tester);

    ArcadeFx.celebrate(context, label: 'Champion!');
    await tester.pump();
    expect(find.text('CHAMPION!'), findsOneWidget);
    expect(haptics, ['HapticFeedbackType.heavyImpact']);

    await tester.pump(ScorePop.duration + const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(find.byType(ScorePop), findsNothing);
  });

  testWidgets('miss shakes the screen and fires a heavy haptic', (tester) async {
    final context = await pump(tester);

    ArcadeFx.miss(context, label: 'Nope!');
    await tester.pump(); // starts the ticker
    await tester.pump(const Duration(milliseconds: 60));

    final shaken = tester.widgetList<Transform>(find.byType(Transform)).any(
      (t) => t.transform.getTranslation().x.abs() > 0.5,
    );
    expect(shaken, isTrue);
    expect(haptics, ['HapticFeedbackType.heavyImpact']);
    await tester.pumpAndSettle();
  });

  testWidgets('without a scope only the haptic fires', (tester) async {
    final context = await pump(tester, scope: false);

    ArcadeFx.hit(context, label: '+1');
    await tester.pump();

    expect(find.byType(ScorePop), findsNothing);
    expect(haptics, ['HapticFeedbackType.mediumImpact']);
  });

  testWidgets('reduced motion skips visuals but keeps haptics', (tester) async {
    final context = await pump(tester, reduceMotion: true);

    ArcadeFx.celebrate(context, label: 'Nailed it!');
    await tester.pump();

    expect(find.byType(ScorePop), findsNothing);
    expect(haptics, ['HapticFeedbackType.heavyImpact']);
  });

  testWidgets('a handle outlives the widget that resolved it', (tester) async {
    final context = await pump(tester);
    final fx = ArcadeFx.of(context);

    // Swap the child out, as a result view replacing a play view would.
    await tester.pumpWidget(
      MaterialApp(
        theme: ArcadeTheme.light,
        home: const MediaQuery(
          data: MediaQueryData(),
          child: ArcadeFxScope(child: Text('result')),
        ),
      ),
    );
    expect(context.mounted, isFalse);
    fx.celebrate(label: 'Nailed it!');
    await tester.pump();

    expect(find.text('NAILED IT!'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('combo flame appears from a 2-streak', (tester) async {
    Future<void> show(int combo) => tester.pumpWidget(
      MaterialApp(theme: ArcadeTheme.light, home: Center(child: ComboFlame(combo: combo))),
    );

    await show(1);
    await tester.pumpAndSettle();
    expect(find.text('x1'), findsNothing);

    await show(3);
    await tester.pumpAndSettle();
    expect(find.text('x3'), findsOneWidget);
  });
}

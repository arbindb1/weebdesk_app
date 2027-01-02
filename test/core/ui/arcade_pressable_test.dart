import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/core/ui/arcade_button.dart';
import 'package:weebdesk_app/core/ui/arcade_tile.dart';

void main() {
  late List<MethodCall> platformCalls;

  setUp(() {
    platformCalls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          platformCalls.add(call);
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  Widget wrap(Widget child) => MaterialApp(
    theme: ArcadeTheme.light,
    home: Scaffold(body: Center(child: child)),
  );

  testWidgets('tile scales on press, fires tap and a selection haptic', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      wrap(
        ArcadeTile(
          accent: ArcadeTokens.standard.malClash,
          semanticLabel: 'Play',
          onTap: () => taps++,
          child: const Text('PLAY'),
        ),
      ),
    );

    final gesture = await tester.startGesture(tester.getCenter(find.text('PLAY')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 0.96);
    await gesture.up();
    await tester.pumpAndSettle();

    expect(taps, 1);
    expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1.0);
    expect(
      platformCalls.where(
        (c) => c.method == 'HapticFeedback.vibrate' &&
            c.arguments == 'HapticFeedbackType.selectionClick',
      ),
      hasLength(1),
    );
  });

  testWidgets('disabled button ignores taps and has no haptic', (tester) async {
    await tester.pumpWidget(
      wrap(
        ArcadeButton(
          label: 'Share',
          accent: ArcadeTokens.standard.dailyDrop,
        ),
      ),
    );
    await tester.tap(find.text('Share'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(platformCalls.where((c) => c.method == 'HapticFeedback.vibrate'), isEmpty);
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 1.0);
    final box = tester.widget<Container>(
      find.descendant(of: find.byType(ArcadeButton), matching: find.byType(Container)).first,
    );
    expect((box.decoration! as BoxDecoration).boxShadow, isNull);
  });

  testWidgets('button meets 48x48 minimum hit area', (tester) async {
    await tester.pumpWidget(
      wrap(ArcadeButton(label: 'Go', accent: ArcadeTokens.standard.arena, onPressed: () {})),
    );
    final size = tester.getSize(find.byType(ArcadeButton));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
  });
}

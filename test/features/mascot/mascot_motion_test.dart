import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/features/mascot/domain/mascot_models.dart';
import 'package:weebdesk_app/features/mascot/presentation/painting/gesture_art.dart';
import 'package:weebdesk_app/features/mascot/presentation/painting/mascot_palette.dart';
import 'package:weebdesk_app/features/mascot/presentation/painting/move_art.dart';
import 'package:weebdesk_app/features/mascot/presentation/widgets/animated_mascot.dart';
import 'package:weebdesk_app/features/mascot/presentation/widgets/mascot_avatar.dart';

Iterable<String> _keys(String prefix) =>
    MascotPalette.catalogKeys.where((k) => k.startsWith(prefix));

Widget _app(Widget child, {bool still = false}) => MaterialApp(
  theme: ArcadeTheme.light,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: still),
    child: child!,
  ),
  home: Scaffold(body: Center(child: child)),
);

Finder _asset(String name) => find.byWidgetPredicate(
  (w) =>
      w is Image &&
      w.image is AssetImage &&
      (w.image as AssetImage).assetName == name,
);

void main() {
  test('every gesture and move on sale is drawn, and the other way round', () {
    for (final key in _keys('pose_')) {
      expect(MascotPose.of(key), isNotNull, reason: key);
    }
    expect(MascotMove.all.keys.toSet(), _keys('move_').toSet());
    for (final move in MascotMove.all.values) {
      expect(MascotPose.of(move.gesture), isNotNull);
      expect(_keys('expr_'), contains(move.expression));
    }
  });

  test('a move starts and ends standing still', () {
    for (final key in MascotMove.all.keys) {
      for (final t in const [0.0, 1.0]) {
        final f = moveFrame(key, t);
        for (final (value, rest) in [
          (f.dx, 0.0),
          (f.dy, 0.0),
          (f.turn, 0.0),
          (f.scaleX, 1.0),
          (f.scaleY, 1.0),
          (f.opacity, 1.0),
        ]) {
          expect(value, closeTo(rest, 0.01), reason: '$key at $t');
        }
        expect(f.ghosts, isEmpty, reason: '$key at $t');
      }
    }
  });

  test('an idle style loops without a jump', () {
    for (final key in [null, ..._keys('idle_')]) {
      if (key == 'idle_pixel_step') continue; // Hard steps on purpose.
      final a = idleFrame(key, 0), b = idleFrame(key, 0.9999);
      expect(a.dx, closeTo(b.dx, 0.05), reason: '$key');
      expect(a.dy, closeTo(b.dy, 0.05), reason: '$key');
      expect(a.scaleX, closeTo(b.scaleX, 0.005), reason: '$key');
    }
  });

  testWidgets('a gesture takes the drawn arms off, whatever the hood', (
    tester,
  ) async {
    for (final (hood, asset) in const [
      (null, kMascotArmlessAsset),
      ('hood_cat', kMascotArmlessPlainAsset),
      ('hood_off', kMascotArmlessBareAsset),
    ]) {
      final own = MascotLoadout.starter.withSlot(MascotSlot.hood, hood);
      await tester.pumpWidget(_app(MascotAvatar(loadout: own)));
      expect(_asset(asset), findsNothing);
      await tester.pumpWidget(
        _app(
          MascotAvatar(loadout: own.withSlot(MascotSlot.gesture, 'pose_cheer')),
        ),
      );
      expect(_asset(asset), findsOneWidget);
    }
  });

  testWidgets('each move plays through once, then the own look returns', (
    tester,
  ) async {
    for (final MapEntry(:key, value: move) in MascotMove.all.entries) {
      final own = MascotLoadout.starter
          .withSlot(MascotSlot.move, key)
          .withSlot(MascotSlot.gesture, 'pose_relaxed');
      Future<void> show(int plays) => tester.pumpWidget(
        _app(
          AnimatedMascot(
            key: ValueKey(key),
            avatarKey: const Key('mascot'),
            loadout: own,
            size: 120,
            plays: plays,
            idles: false,
          ),
        ),
      );
      String? gesture() => tester
          .widget<MascotAvatar>(find.byKey(const Key('mascot')).first)
          .loadout[MascotSlot.gesture];

      await show(0);
      expect(gesture(), 'pose_relaxed', reason: key);
      await show(1);
      expect(gesture(), move.gesture, reason: key);
      for (var i = 0; i < 12; i++) {
        await tester.pump(Duration(milliseconds: move.milliseconds ~/ 12));
        expect(tester.takeException(), isNull, reason: '$key step $i');
      }
      await tester.pumpAndSettle();
      expect(gesture(), 'pose_relaxed', reason: key);
      expect(find.byKey(const Key('mascot')), findsOneWidget);
    }
  });

  testWidgets('nothing moves with animations turned off', (tester) async {
    final own = MascotLoadout.starter
        .withSlot(MascotSlot.move, 'move_power_up')
        .withSlot(MascotSlot.idle, 'idle_bounce');
    await tester.pumpWidget(
      _app(
        AnimatedMascot(loadout: own, size: 120, playsAtStart: true),
        still: true,
      ),
    );
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.widget<MascotAvatar>(find.byType(MascotAvatar)).loadout, own);
  });
}

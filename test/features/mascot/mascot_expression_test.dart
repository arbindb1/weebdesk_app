import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/features/mascot/domain/mascot_models.dart';
import 'package:weebdesk_app/features/mascot/presentation/painting/mascot_palette.dart';
import 'package:weebdesk_app/features/mascot/presentation/widgets/mascot_avatar.dart';
import 'package:weebdesk_app/features/mascot/presentation/widgets/mascot_reactions.dart';
import 'package:weebdesk_app/features/mascot/presentation/widgets/mascot_stage.dart';

const _prefix = {
  MascotSlot.background: 'bg_',
  MascotSlot.base: 'base_',
  MascotSlot.outfit: 'outfit_',
  MascotSlot.expression: 'expr_',
  MascotSlot.eyes: 'eyes_',
  MascotSlot.hair: 'hair_',
  MascotSlot.face: 'face_',
  MascotSlot.headwear: 'head_',
  MascotSlot.accessory: 'acc_',
  MascotSlot.aura: 'aura_',
  MascotSlot.frame: 'frame_',
};

Widget _app(Widget child) => MaterialApp(
  theme: ArcadeTheme.light,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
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
  for (final MapEntry(key: slot, value: prefix) in _prefix.entries) {
    testWidgets('every ${slot.name} item draws, large, small and round', (
      tester,
    ) async {
      final keys = MascotPalette.catalogKeys.where((k) => k.startsWith(prefix));
      expect(keys.length, greaterThanOrEqualTo(8));
      for (final key in keys) {
        final loadout = MascotLoadout({
          MascotSlot.base: 'base_classic',
          slot: key,
        });
        await tester.pumpWidget(
          _app(
            Column(
              children: [
                MascotAvatar(loadout: loadout, size: 200),
                MascotAvatar(loadout: loadout, size: 24),
                MascotAvatar(loadout: loadout, size: 48, circular: true),
              ],
            ),
          ),
        );
        expect(tester.takeException(), isNull, reason: key);
      }
    });
  }

  testWidgets('the drawn face is kept until something changes it', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const MascotAvatar(loadout: MascotLoadout.starter)),
    );
    expect(_asset(kMascotBlankFaceAsset), findsNothing);
    expect(find.byKey(const ValueKey('mascot-expression')), findsNothing);

    await tester.pumpWidget(
      _app(MascotAvatar(loadout: MascotLoadout.starter.feeling('expr_wink'))),
    );
    expect(_asset(kMascotBlankFaceAsset), findsOneWidget);
    expect(find.byKey(const ValueKey('mascot-expression')), findsOneWidget);
  });

  testWidgets('tapping the stage pulls a face, then the chosen one returns', (
    tester,
  ) async {
    final own = MascotLoadout.starter.feeling('expr_sleepy');
    await tester.pumpWidget(
      _app(
        SizedBox(
          height: 300,
          child: MascotStage(
            loadout: own,
            rarity: MascotRarity.common,
            coins: 0,
          ),
        ),
      ),
    );
    String? face() => tester
        .widget<MascotAvatar>(find.byKey(const Key('wardrobe-stage-avatar')))
        .loadout[MascotSlot.expression];

    for (final expected in MascotReactions.faces.take(2)) {
      await tester.tap(find.byKey(const Key('wardrobe-stage-tap')));
      await tester.pump();
      expect(face(), expected);
    }
    await tester.pump(MascotReactions.hold);
    expect(face(), 'expr_sleepy');
  });
}

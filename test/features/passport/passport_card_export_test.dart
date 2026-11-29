import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/core/sharing/share_card_frame.dart';
import 'package:weebdesk_app/core/sharing/share_card_renderer.dart';
import 'package:weebdesk_app/core/storage/arcade_state/arcade_state.dart';
import 'package:weebdesk_app/features/passport/domain/passport_stats.dart';
import 'package:weebdesk_app/features/passport/presentation/widgets/passport_card.dart';

const _longStats = PassportStats(
  displayName: 'Supercalifragilistic Otaku Lord Of The Seasonal Backlog',
  guestCode: 'ABCDEF12',
  currentStreak: 0,
  bestStreak: 0,
  rankTitle: 'Newcomer',
  malClashHighScore: 0,
  arenaChampion: 'Frieren The Slayer Of Many Demons Beyond The Journey',
  redFlagArchetype: 'Overly Attached Childhood Friend Syndrome',
  stamps: {PassportStamp.malClash, PassportStamp.redFlag},
  unlocked: false,
);

void main() {
  Future<GlobalKey> pumpCard(WidgetTester tester) async {
    tester.view.devicePixelRatio = 3.0;
    tester.view.physicalSize = const Size(1080, 1920);
    addTearDown(tester.view.reset);

    final key = GlobalKey();
    await tester.pumpWidget(
      Align(
        alignment: Alignment.topLeft,
        child: RepaintBoundary(
          key: key,
          child: const ShareCardFrame(child: PassportCard(stats: _longStats)),
        ),
      ),
    );
    return key;
  }

  testWidgets('card renders long name and zero streak without overflow', (
    tester,
  ) async {
    await pumpCard(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('0 / BEST 0'), findsOneWidget);
  });

  testWidgets('exported PNG is exactly 1080x1920', (tester) async {
    final key = await pumpCard(tester);
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;

    final bytes = await tester.runAsync(
      () => OverlayShareCardRenderer.capturePng(boundary),
    );

    final header = ByteData.sublistView(bytes!);
    // PNG signature, then IHDR width/height at bytes 16..23.
    expect(bytes.sublist(1, 4), 'PNG'.codeUnits);
    expect(header.getUint32(16), 1080);
    expect(header.getUint32(20), 1920);
  });
}

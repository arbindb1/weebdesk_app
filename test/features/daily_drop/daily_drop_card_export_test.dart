import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/core/sharing/share_card_frame.dart';
import 'package:weebdesk_app/core/sharing/share_card_renderer.dart';
import 'package:weebdesk_app/features/daily_drop/domain/daily_drop_result.dart';
import 'package:weebdesk_app/features/daily_drop/domain/daily_drop_round.dart';
import 'package:weebdesk_app/features/daily_drop/presentation/widgets/daily_drop_result_card.dart';

const _result = DailyDropResult(
  puzzleNumber: 1234,
  dateKey: '2026-11-29',
  won: false,
  marks: [
    GuessMark.wrong,
    GuessMark.skipped,
    GuessMark.wrong,
    GuessMark.wrong,
    GuessMark.wrong,
    GuessMark.wrong,
  ],
  streak: 0,
  bestStreak: 0,
  answerTitle:
      'That Time I Got Reincarnated as a Slime Season 3 Part 2 The Very Long Subtitle',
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
          child: const ShareCardFrame(
            child: DailyDropResultCard(result: _result),
          ),
        ),
      ),
    );
    return key;
  }

  testWidgets(
    'card renders long title, loss, and zero streak without overflow',
    (tester) async {
      await pumpCard(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('X/6'), findsOneWidget);
      expect(find.text('#1234'), findsOneWidget);
    },
  );

  testWidgets('exported PNG is exactly 1080x1920', (tester) async {
    final key = await pumpCard(tester);
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;

    final bytes = await tester.runAsync(
      () => OverlayShareCardRenderer.capturePng(boundary),
    );

    final header = ByteData.sublistView(bytes!);
    expect(bytes.sublist(1, 4), 'PNG'.codeUnits);
    expect(header.getUint32(16), 1080);
    expect(header.getUint32(20), 1920);
  });
}

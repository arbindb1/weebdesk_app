import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/core/sharing/image_saver.dart';
import 'package:weebdesk_app/core/sharing/image_sharer.dart';
import 'package:weebdesk_app/core/sharing/share_card_renderer.dart';
import 'package:weebdesk_app/core/storage/arcade_state/arcade_state_repository.dart';
import 'package:weebdesk_app/core/storage/arcade_state/date_key.dart';
import 'package:weebdesk_app/core/storage/hive_boxes.dart';
import 'package:weebdesk_app/features/arcade/domain/arcade_mode.dart';
import 'package:weebdesk_app/features/passport/presentation/passport_screen.dart';

import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';

class _FakeRenderer implements ShareCardRenderer {
  int calls = 0;

  @override
  Future<Uint8List> renderPng(
    BuildContext context,
    Widget card, {
    List<ImageProvider> precache = const [],
  }) async {
    calls++;
    return Uint8List.fromList(const [1, 2, 3]);
  }
}

class _FakeSaver implements ImageSaver {
  final names = <String>[];
  SaveImageResult result = SaveImageResult.saved;

  @override
  Future<SaveImageResult> saveImage(
    Uint8List bytes, {
    required String name,
  }) async {
    names.add(name);
    return result;
  }
}

class _FakeSharer implements ImageSharer {
  final fileNames = <String>[];
  final origins = <Rect?>[];

  @override
  Future<void> shareImage(
    Uint8List bytes, {
    required String fileName,
    Rect? origin,
  }) async {
    fileNames.add(fileName);
    origins.add(origin);
  }
}

/// Stamps three modes, enough to reveal the twin and enable Save + Share.
Future<void> _seedRevealedPassport() async {
  final box = Hive.box<String>(HiveBoxes.arcadeState);
  await box.put(ArcadeStateRepository.auctionWinsKey, '1');
  await box.put(ArcadeStateRepository.unhingedKey, '1');
  await box.put(ArcadeStateRepository.blindRankPlaysKey, '1');
}

/// The actions sit below the fold, so scroll to the button first.
Future<void> _tapAction(WidgetTester tester, String key) async {
  final button = find.byKey(Key(key));
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  setUp(initTestHive);
  tearDown(tearDownTestHive);

  late _FakeRenderer renderer;
  late _FakeSaver saver;
  late _FakeSharer sharer;

  Widget app() {
    renderer = _FakeRenderer();
    saver = _FakeSaver();
    sharer = _FakeSharer();
    return ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 29, 10)),
        shareCardRendererProvider.overrideWithValue(renderer),
        imageSaverProvider.overrideWithValue(saver),
        imageSharerProvider.overrideWithValue(sharer),
      ],
      child: MaterialApp(
        theme: ArcadeTheme.light,
        home: const PassportScreen(),
      ),
    );
  }

  for (final (size, scale) in [
    (kDesignSize, 1.0),
    (kSmallSize, 1.0),
    (kSmallSize, 1.3),
  ]) {
    testWidgets('renders without overflow at $size x$scale', (tester) async {
      setScreen(tester, size, textScale: scale);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('guild-locked-card')), findsOneWidget);
      expect(find.text('0/${ArcadeMode.core.length} stamped'), findsOneWidget);
    });
  }

  group('with a revealed passport', () {
    setUp(_seedRevealedPassport);

    testWidgets('Share renders once and opens the share sheet', (tester) async {
      setScreen(tester, kDesignSize);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await _tapAction(tester, 'passport-share-button');

      expect(renderer.calls, 1);
      expect(sharer.fileNames, ['otaku_passport_20261129.png']);
      expect(sharer.origins.single, isNotNull);
    });

    testWidgets('Save Image saves to gallery and confirms', (tester) async {
      setScreen(tester, kDesignSize);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await _tapAction(tester, 'passport-save-button');

      expect(saver.names, ['otaku_passport_20261129']);
      expect(find.text('Saved to your gallery.'), findsOneWidget);
    });

    testWidgets('access denied shows a specific message', (tester) async {
      setScreen(tester, kDesignSize);
      await tester.pumpWidget(app());
      saver.result = SaveImageResult.accessDenied;
      await tester.pumpAndSettle();

      await _tapAction(tester, 'passport-save-button');

      expect(
        find.text('Allow photo access in Settings to save.'),
        findsOneWidget,
      );
    });
  });
}

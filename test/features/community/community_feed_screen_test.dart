import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weebdesk_app/features/community/presentation/community_feed_screen.dart';

import '../../test_utils/hive_test_setup.dart';

Widget _wrap() {
  return const ProviderScope(
    child: MaterialApp(home: CommunityFeedScreen()),
  );
}

void main() {
  setUp(initTestHive);
  tearDown(tearDownTestHive);

  testWidgets(
    'upvoting without signing in shows the auth sheet, then applies after sign-in',
    (tester) async {
      await tester.pumpWidget(_wrap());
      await tester.pumpAndSettle();

      final upvoteButton = find.byKey(const Key('upvote-button-p1'));
      expect(upvoteButton, findsOneWidget);
      expect(find.text('128'), findsOneWidget);

      await tester.tap(upvoteButton);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('auth-username-field')), findsOneWidget);
      expect(find.text('129'), findsNothing);

      await tester.enterText(
        find.byKey(const Key('auth-username-field')),
        'otaku99',
      );
      await tester.tap(find.byKey(const Key('auth-submit-button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('auth-username-field')), findsNothing);
      expect(find.text('129'), findsOneWidget);
    },
  );

  testWidgets('creating a post requires signing in first', (tester) async {
    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('create-post-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('auth-username-field')), findsOneWidget);
    expect(find.byKey(const Key('create-post-title-field')), findsNothing);

    await tester.enterText(
      find.byKey(const Key('auth-username-field')),
      'otaku99',
    );
    await tester.tap(find.byKey(const Key('auth-submit-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('create-post-title-field')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('create-post-title-field')),
      'Hello Community',
    );
    await tester.enterText(
      find.byKey(const Key('create-post-body-field')),
      'My very first post.',
    );
    await tester.tap(find.byKey(const Key('create-post-submit-button')));
    await tester.pumpAndSettle();

    expect(find.text('Hello Community'), findsOneWidget);
  });
}

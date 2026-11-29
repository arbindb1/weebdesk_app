import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/community_app.dart';
import '../../test_utils/fake_api.dart';
import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';

const _vote = 'POST /api/v1/tier-lists/1/votes';

void main() {
  setUp(initTestHive);
  tearDown(tearDownTestHive);

  for (final (size, scale) in [
    (kDesignSize, 1.0),
    (kSmallSize, 1.0),
    (kSmallSize, 1.3),
  ]) {
    testWidgets('renders without overflow at $size x$scale', (tester) async {
      setScreen(tester, size, textScale: scale);
      await tester.pumpWidget(communityApp(FakeApi()));
      await tester.pumpAndSettle();

      expect(find.text('Best of the season'), findsOneWidget);
      expect(find.byType(AppBar), findsNothing);
      expect(find.byType(Card), findsNothing);

      // The auth sheet must fit too, including the longer register form.
      await tapAndSettle(tester, 'upvote-button-1');
      await tapAndSettle(tester, 'auth-mode-toggle');
      expect(find.byKey(const Key('auth-name-field')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('browsing needs no account; voting asks, then applies', (
    tester,
  ) async {
    final api = FakeApi();
    await tester.pumpWidget(communityApp(api));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('auth-email-field')), findsNothing);
    expect(find.text('5'), findsOneWidget);

    await tapAndSettle(tester, 'upvote-button-1');
    expect(find.byKey(const Key('auth-email-field')), findsOneWidget);
    expect(api.calls, isNot(contains(_vote)));

    await signIn(tester);

    expect(find.text('6'), findsOneWidget);
    expect(api.request(_vote).data, {'value': 1});
    expect(api.request(_vote).headers['Authorization'], 'Bearer secret-token');
  });

  testWidgets('a failed vote rolls back and says so', (tester) async {
    final api = FakeApi()..failures[_vote] = 500;
    await tester.pumpWidget(communityApp(api));
    await tester.pumpAndSettle();

    await tapAndSettle(tester, 'upvote-button-1');
    await signIn(tester);

    expect(find.text('5'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_circle_up_outlined), findsOneWidget);
    expect(find.text('Something went wrong.'), findsOneWidget);
  });

  testWidgets('a failed sign-in stays on the sheet with the reason', (
    tester,
  ) async {
    final api = FakeApi()..failures['POST /api/v1/auth/login'] = 422;
    await tester.pumpWidget(communityApp(api));
    await tester.pumpAndSettle();

    await tapAndSettle(tester, 'upvote-button-1');
    await signIn(tester);

    expect(find.byKey(const Key('auth-email-field')), findsOneWidget);
    expect(find.text('Nope.'), findsOneWidget);
    expect(api.calls, isNot(contains(_vote)));
  });

  testWidgets('sort tabs request the matching sort', (tester) async {
    final api = FakeApi();
    await tester.pumpWidget(communityApp(api));
    await tester.pumpAndSettle();
    expect(api.requests.single.queryParameters, {'sort': 'hot'});

    await tapAndSettle(tester, 'sort-newest');
    expect(api.requests.last.queryParameters, {'sort': 'new'});

    await tapAndSettle(tester, 'sort-top');
    expect(api.requests.last.queryParameters, {'sort': 'top'});
  });

  testWidgets('shows a retry when the feed cannot load', (tester) async {
    final api = FakeApi()..failures['GET /api/v1/tier-lists'] = 500;
    await tester.pumpWidget(communityApp(api));
    await tester.pumpAndSettle();
    expect(find.text('RETRY'), findsOneWidget);

    api.failures.clear();
    await tester.tap(find.text('RETRY'));
    await tester.pumpAndSettle();
    expect(find.text('Best of the season'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/community_app.dart';
import '../../test_utils/fake_api.dart';
import '../../test_utils/hive_test_setup.dart';
import '../../test_utils/screen_sizes.dart';

const _post = '/community/post/1';
const _addComment = 'POST /api/v1/tier-lists/1/comments';

/// A list and comment owned by the signed-in test user (id 7).
FakeApi _ownedApi() => FakeApi(
  tierLists: [tierListJson(authorId: 7, comments: 2)],
  comments: [
    commentJson(
      authorId: 7,
      replies: [commentJson(id: 12, parentId: 11, body: 'A reply.')],
    ),
  ],
);

Future<void> _send(WidgetTester tester, String body) async {
  await tester.enterText(find.byKey(const Key('comment-input')), body);
  await tapAndSettle(tester, 'comment-submit-button');
}

/// Signs in through the gate by voting on the post.
Future<void> _signInByVoting(WidgetTester tester) async {
  await tapAndSettle(tester, 'post-detail-upvote');
  await signIn(tester);
}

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
      await tester.pumpWidget(communityApp(_ownedApi(), location: _post));
      await tester.pumpAndSettle();
      await _signInByVoting(tester);

      // Owner actions and the reply banner are the widest layout.
      await tester.scrollUntilVisible(
        find.byKey(const Key('comment-reply-11')),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tapAndSettle(tester, 'comment-reply-11');

      expect(find.byKey(const Key('post-edit-button')), findsOneWidget);
      expect(find.byType(AppBar), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('commenting asks for sign-in, then posts', (tester) async {
    final api = FakeApi();
    await tester.pumpWidget(communityApp(api));
    await tester.pumpAndSettle();
    await tapAndSettle(tester, 'post-card-1');

    await _send(tester, 'First!');
    expect(find.byKey(const Key('auth-email-field')), findsOneWidget);
    expect(api.calls, isNot(contains(_addComment)));

    await signIn(tester);

    expect(api.request(_addComment).data, {'body': 'First!'});
    expect(find.text('First!'), findsOneWidget);
    expect(find.text('1 COMMENTS'), findsOneWidget);
  });

  testWidgets('owner can reply, edit and delete comments', (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final api = _ownedApi();
    await tester.pumpWidget(communityApp(api, location: _post));
    await tester.pumpAndSettle();
    await _signInByVoting(tester);

    await tapAndSettle(tester, 'comment-reply-11');
    await _send(tester, 'Me too.');
    expect(api.request(_addComment).data, {'body': 'Me too.', 'parent_id': 11});
    expect(find.text('Me too.'), findsOneWidget);
    expect(find.text('3 COMMENTS'), findsOneWidget);

    await tapAndSettle(tester, 'comment-edit-11');
    await _send(tester, 'Cooler take.');
    expect(api.calls, contains('PUT /api/v1/comments/11'));
    expect(find.text('Cooler take.'), findsOneWidget);
    expect(find.text('A reply.'), findsOneWidget);

    await tapAndSettle(tester, 'comment-delete-11');
    await tapAndSettle(tester, 'confirm-delete-button');
    expect(api.calls, contains('DELETE /api/v1/comments/11'));
    expect(find.text('Cooler take.'), findsNothing);
    expect(find.text('A reply.'), findsNothing);
    expect(find.text('0 COMMENTS'), findsOneWidget);
  });

  testWidgets('comment upvote is optimistic and rolls back', (tester) async {
    final api = _ownedApi()..failures['POST /api/v1/comments/11/votes'] = 500;
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(communityApp(api, location: _post));
    await tester.pumpAndSettle();
    await _signInByVoting(tester);

    await tapAndSettle(tester, 'comment-upvote-11');

    final button = find.byKey(const Key('comment-upvote-11'));
    expect(
      find.descendant(of: button, matching: find.text('3')),
      findsOneWidget,
    );
    expect(find.text('Something went wrong.'), findsOneWidget);
  });

  testWidgets('owner can edit then delete the tier list', (tester) async {
    final api = _ownedApi();
    await tester.pumpWidget(communityApp(api));
    await tester.pumpAndSettle();
    await tapAndSettle(tester, 'upvote-button-1');
    await signIn(tester);
    await tapAndSettle(tester, 'post-card-1');

    await tapAndSettle(tester, 'post-edit-button');
    await tester.enterText(
      find.byKey(const Key('tier-list-title-field')),
      'Revised ranking',
    );
    await tapAndSettle(tester, 'tier-list-submit-button');
    final sent = api.request('PUT /api/v1/tier-lists/1').data as Map;
    expect(sent['items'], [
      {'tier': 'S', 'anime_id': 101},
    ]);
    expect(find.text('REVISED RANKING'), findsOneWidget);

    await tapAndSettle(tester, 'post-delete-button');
    await tapAndSettle(tester, 'confirm-delete-button');
    expect(api.calls, contains('DELETE /api/v1/tier-lists/1'));
    expect(find.byKey(const Key('post-card-1')), findsNothing);
  });

  testWidgets('non-owners get no edit or delete controls', (tester) async {
    final api = FakeApi(comments: [commentJson()]);
    await tester.pumpWidget(communityApp(api, location: _post));
    await tester.pumpAndSettle();
    await _signInByVoting(tester);

    expect(find.byKey(const Key('post-edit-button')), findsNothing);
    expect(find.byKey(const Key('comment-edit-11')), findsNothing);
  });
}

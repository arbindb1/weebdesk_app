import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:weebdesk_app/features/community/presentation/community_feed_screen.dart';
import 'package:weebdesk_app/features/community/presentation/post_detail_screen.dart';

import '../../test_utils/hive_test_setup.dart';

Widget _wrap() {
  final router = GoRouter(
    initialLocation: '/community',
    routes: [
      GoRoute(
        path: '/community',
        builder: (context, state) => const CommunityFeedScreen(),
        routes: [
          GoRoute(
            path: 'post/:postId',
            builder: (context, state) =>
                PostDetailScreen(postId: state.pathParameters['postId']!),
          ),
        ],
      ),
    ],
  );
  return ProviderScope(child: MaterialApp.router(routerConfig: router));
}

void main() {
  setUp(initTestHive);
  tearDown(tearDownTestHive);

  testWidgets(
    'commenting on a post requires signing in, then posts the comment',
    (tester) async {
      await tester.pumpWidget(_wrap());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('post-card-p3')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('comment-input')), 'First!');
      await tester.tap(find.byKey(const Key('comment-submit-button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('auth-username-field')), findsOneWidget);
      expect(find.text('First!'), findsNothing);

      await tester.enterText(
        find.byKey(const Key('auth-username-field')),
        'commenter1',
      );
      await tester.tap(find.byKey(const Key('auth-submit-button')));
      await tester.pumpAndSettle();

      expect(find.text('First!'), findsOneWidget);
    },
  );
}

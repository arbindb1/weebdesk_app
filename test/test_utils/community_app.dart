import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:weebdesk_app/app/theme/arcade_theme.dart';
import 'package:weebdesk_app/features/community/presentation/community_feed_screen.dart';
import 'package:weebdesk_app/features/community/presentation/post_detail_screen.dart';

import 'fake_api.dart';

/// Community feed and detail routes wired to [api].
Widget communityApp(FakeApi api, {String location = '/community'}) {
  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
        path: '/community',
        builder: (context, state) => const CommunityFeedScreen(),
        routes: [
          GoRoute(
            path: 'post/:postId',
            builder: (context, state) => PostDetailScreen(
              postId: int.parse(state.pathParameters['postId']!),
            ),
          ),
        ],
      ),
    ],
  );
  return ProviderScope(
    overrides: api.overrides,
    child: MaterialApp.router(theme: ArcadeTheme.light, routerConfig: router),
  );
}

/// Fills the sign-in form that the auth gate opened.
Future<void> signIn(WidgetTester tester) async {
  await tester.enterText(
    find.byKey(const Key('auth-email-field')),
    'o@example.com',
  );
  await tester.enterText(
    find.byKey(const Key('auth-password-field')),
    'password123',
  );
  await tester.tap(find.byKey(const Key('auth-submit-button')));
  await tester.pumpAndSettle();
}

Future<void> tapAndSettle(WidgetTester tester, String key) async {
  final finder = find.byKey(Key(key));
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

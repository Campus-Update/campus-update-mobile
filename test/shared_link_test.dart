import 'package:campus_update/app/router.dart';
import 'package:campus_update/core/auth/auth_state.dart';
import 'package:campus_update/core/storage/prefs_storage.dart';
import 'package:campus_update/core/storage/storage_providers.dart';
import 'package:campus_update/features/auth/data/school_repository.dart';
import 'package:campus_update/features/news/presentation/screens/news_detail_screen.dart';
import 'package:campus_update/shared/utils/share_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/default_institution.dart';
import 'support/fake_feed_repository.dart';

/// Hands the app a link the way the phone does when one is tapped.
Future<void> openLink(WidgetTester tester, String url) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/navigation',
    const JSONMethodCodec().encodeMethodCall(
      MethodCall('pushRouteInformation', {'location': url}),
    ),
    (_) {},
  );
  await tester.pumpAndSettle();
}

Future<(ProviderContainer, GoRouter)> pumpApp(
  WidgetTester tester,
  AuthStatus status,
) async {
  SharedPreferences.setMockInitialValues({'onboarding_seen': true});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      prefsStorageProvider.overrideWithValue(PrefsStorage(prefs)),
      fakeFeedOverride,
      schoolsProvider.overrideWith(
        (ref) => Future.value([defaultLeadCityUniversity]),
      ),
    ],
  );
  addTearDown(container.dispose);
  container.read(authProvider.notifier).state = status;
  final router = container.read(routerProvider);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
  return (container, router);
}

String location(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri.path;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('shared links', () {
    test('point at the post, on the path the app routes', () {
      expect(newsShareLink('n1'), '$shareSite${Routes.news}/n1');
      expect(eventShareLink('e1'), '$shareSite${Routes.events}/e1');
    });

    test('only post paths count as shared posts', () {
      expect(Routes.sharedPost('/news/n1'), '/news/n1');
      expect(Routes.sharedPost('/events/e1'), '/events/e1');
      expect(Routes.sharedPost(Routes.newsSearch), isNull);
      expect(Routes.sharedPost(Routes.news), isNull);
      expect(Routes.sharedPost(Routes.home), isNull);
      expect(Routes.sharedPost('/home/news/n1'), isNull);
    });

    testWidgets('a tapped link opens the post when signed in', (tester) async {
      final (_, router) = await pumpApp(tester, AuthStatus.signedIn);

      await openLink(tester, newsShareLink('n1'));

      expect(location(router), '/news/n1');
      expect(find.byType(NewsDetailScreen), findsOneWidget);
    });

    testWidgets('a link tapped while signed out opens after sign-in', (
      tester,
    ) async {
      final (container, router) = await pumpApp(tester, AuthStatus.signedOut);

      await openLink(tester, newsShareLink('n1'));
      expect(location(router), Routes.login);

      container.read(authProvider.notifier).state = AuthStatus.signedIn;
      await tester.pumpAndSettle();

      expect(location(router), '/news/n1');
      expect(find.byType(NewsDetailScreen), findsOneWidget);

      // Used once: going home afterwards stays home.
      router.go(Routes.home);
      await tester.pumpAndSettle();
      expect(location(router), Routes.home);
    });
  });
}

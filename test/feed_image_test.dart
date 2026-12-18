import 'package:campus_update/app/feed_freshness.dart';
import 'package:campus_update/shared/widgets/feed_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FeedImage.decodeWidth', () {
    test('a thumbnail decodes small, not at its uploaded size', () {
      // 100x100 box on a 3x phone; room for a 2:1 picture covering it.
      expect(
        FeedImage.decodeWidth(
          const BoxConstraints.tightFor(width: 100, height: 100),
          3,
        ),
        600,
      );
    });

    test('a wide box decodes at its own width', () {
      expect(
        FeedImage.decodeWidth(
          const BoxConstraints.tightFor(width: 390, height: 100),
          3,
        ),
        1170,
      );
    });

    test('no width to go by leaves the size alone', () {
      expect(FeedImage.decodeWidth(const BoxConstraints(), 3), isNull);
    });
  });

  group('FeedFreshness', () {
    late DateTime now;
    late ProviderContainer container;

    setUp(() {
      now = DateTime(2026, 12, 18, 9);
      container = ProviderContainer(
        overrides: [
          feedFreshnessProvider.overrideWith(() => FeedFreshness(() => now)),
        ],
      );
      addTearDown(container.dispose);
    });

    test('links are trusted for 10 minutes', () {
      container.read(feedFreshnessProvider);
      final freshness = container.read(feedFreshnessProvider.notifier);

      now = now.add(const Duration(minutes: 9));
      expect(freshness.isStale, isFalse);

      now = now.add(const Duration(minutes: 1));
      expect(freshness.isStale, isTrue);
    });

    test('a reload only happens once the links are stale', () {
      final fetchedAt = container.read(feedFreshnessProvider);
      final freshness = container.read(feedFreshnessProvider.notifier);

      now = now.add(const Duration(minutes: 2));
      freshness.refreshIfStale();
      expect(container.read(feedFreshnessProvider), fetchedAt);

      now = now.add(const Duration(minutes: 10));
      freshness.refreshIfStale();
      expect(container.read(feedFreshnessProvider), now);
      expect(freshness.isStale, isFalse);
    });
  });

  testWidgets('a picture that fails to load shows the fallback icon', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: SizedBox(
            width: 100,
            height: 100,
            child: FeedImage('https://cdn.test/missing.jpg'),
          ),
        ),
      ),
    );
    // Tests have no network: every image request fails.
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.crop_original_outlined), findsOneWidget);
  });
}

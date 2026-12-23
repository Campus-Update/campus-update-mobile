import 'package:campus_update/app/theme/app_theme.dart';
import 'package:campus_update/core/storage/storage_providers.dart';
import 'package:campus_update/features/events/data/events_repository.dart';
import 'package:campus_update/features/events/domain/event_item.dart';
import 'package:campus_update/features/events/presentation/screens/event_detail_screen.dart';
import 'package:campus_update/features/news/data/news_repository.dart';
import 'package:campus_update/features/news/domain/news_item.dart';
import 'package:campus_update/features/news/presentation/screens/news_detail_screen.dart';
import 'package:campus_update/shared/utils/share_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/mock_events_repository.dart';
import 'support/mock_news_repository.dart';

class _RecordingShareService extends ShareService {
  NewsItem? sharedNews;
  EventItem? sharedEvent;

  @override
  Future<void> shareNews(BuildContext context, NewsItem article) async {
    sharedNews = article;
  }

  @override
  Future<void> shareEvent(BuildContext context, EventItem event) async {
    sharedEvent = event;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const shareChannel = MethodChannel('dev.fluttercommunity.plus/share');
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    prefs = await SharedPreferences.getInstance();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(shareChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  group('ShareService formatting', () {
    test('formatNews includes title, detail, source, and app attribution', () {
      const article = NewsItem(
        id: 'n1',
        title: 'UNIOSUN Hostel Allocation Portal Now Open',
        category: 'Institution',
        summary: 'Short summary',
        body: 'Students can now apply via the official student e-Portal.',
        author: 'Institution',
      );

      final text = ShareService.formatNews(article);

      expect(text, contains('UNIOSUN Hostel Allocation Portal Now Open'));
      expect(
        text,
        contains('Students can now apply via the official student e-Portal.'),
      );
      expect(text, contains('Source: Institution'));
      expect(text, contains('Shared via Campus Update'));
    });

    test('formatNews truncates very long bodies at a word boundary', () {
      final longBody = List.filled(80, 'university').join(' ');
      final article = NewsItem(
        id: 'n2',
        title: 'Long Update',
        category: 'General',
        summary: 'Summary',
        body: longBody,
      );

      final text = ShareService.formatNews(article);

      expect(text, contains('...'));
      expect(text.length, lessThan(longBody.length));
    });

    test(
      'formatEvent includes title, schedule, location, and registration',
      () {
        const event = EventItem(
          id: 'e1',
          title: 'Tech Innovation Summit',
          description: 'Annual student builders gathering.',
          location: 'Main Auditorium',
          dateFormatted: 'NOV 18, 2026',
          time: '10:00 AM - 2:00 PM',
          registrationUrl: 'https://example.edu/register',
        );

        final text = ShareService.formatEvent(event);

        expect(text, contains('Tech Innovation Summit'));
        expect(text, contains('When: NOV 18, 2026 · 10:00 AM - 2:00 PM'));
        expect(text, contains('Where: Main Auditorium'));
        expect(text, contains('Register: https://example.edu/register'));
        expect(text, contains('Annual student builders gathering.'));
        expect(text, contains('Shared via Campus Update'));
      },
    );
  });

  group('ShareService platform dispatch', () {
    testWidgets('invokes native share channel with text, subject, and origin', (
      tester,
    ) async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(shareChannel, (call) async {
            calls.add(call);
            return 'dev.fluttercommunity.plus/share/success';
          });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Center(
              child: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => const ShareService().shareText(
                    context: context,
                    text: 'Hello Campus',
                    subject: 'Campus Subject',
                  ),
                  child: const Text('Tap Share'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Tap Share'));
      await tester.pumpAndSettle();

      expect(calls, hasLength(1));
      expect(calls.single.method, 'share');
      final args = Map<String, dynamic>.from(calls.single.arguments as Map);
      expect(args['text'], 'Hello Campus');
      expect(args['subject'], 'Campus Subject');
      expect(args['title'], 'Campus Subject');
      expect(args['originWidth'], greaterThan(0));
      expect(args['originHeight'], greaterThan(0));
    });

    testWidgets('a post with a picture shares the picture too', (tester) async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(shareChannel, (call) async {
            calls.add(call);
            return 'dev.fluttercommunity.plus/share/success';
          });
      final asked = <String>[];
      final service = ShareService(
        fetchImage: (url) async {
          asked.add(url);
          return XFile('/tmp/post.jpg', mimeType: 'image/jpeg');
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => service.shareText(
                  context: context,
                  text: 'Hello Campus',
                  imageUrl: 'https://cdn.test/post.jpg',
                ),
                child: const Text('Tap Share'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Tap Share'));
      await tester.pumpAndSettle();

      expect(asked, ['https://cdn.test/post.jpg']);
      final args = Map<String, dynamic>.from(calls.single.arguments as Map);
      expect(args['text'], 'Hello Campus');
      expect(args['paths'], ['/tmp/post.jpg']);
    });

    testWidgets('a picture that cannot be fetched shares the text alone', (
      tester,
    ) async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(shareChannel, (call) async {
            calls.add(call);
            return 'dev.fluttercommunity.plus/share/success';
          });
      final service = ShareService(fetchImage: (_) async => null);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => service.shareText(
                  context: context,
                  text: 'Hello Campus',
                  imageUrl: 'https://cdn.test/expired.jpg',
                ),
                child: const Text('Tap Share'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Tap Share'));
      await tester.pumpAndSettle();

      final args = Map<String, dynamic>.from(calls.single.arguments as Map);
      expect(args['text'], 'Hello Campus');
      expect(args['paths'], isNull);
    });

    test('shared text ends with the link to the post', () {
      const article = NewsItem(
        id: 'n1',
        title: 'Title',
        category: 'Institution',
        summary: 'Summary',
        author: 'Institution',
      );
      expect(
        ShareService.formatNews(article),
        endsWith('https://campusupdate.divacatech.com/news/n1'),
      );
    });

    testWidgets('falls back to clipboard when share channel throws', (
      tester,
    ) async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(shareChannel, (call) async {
            throw PlatformException(code: 'UNAVAILABLE');
          });

      String? copiedText;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              copiedText = (call.arguments as Map)['text'] as String?;
            }
            return null;
          });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => const ShareService().shareText(
                  context: context,
                  text: 'Fallback text',
                ),
                child: const Text('Tap Share'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Tap Share'));
      await tester.pumpAndSettle();

      expect(copiedText, 'Fallback text');
      expect(find.text('Copied to clipboard'), findsOneWidget);
    });
  });

  group('Screen Share button integration', () {
    testWidgets('NewsDetailScreen Share button calls ShareService.shareNews', (
      tester,
    ) async {
      final recorder = _RecordingShareService();
      // Not repo.getNews(): it waits on a timer, which never fires in a
      // widget test before the first pump.
      final repo = MockNewsRepository();
      const firstId = 'news-1';

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          newsRepositoryProvider.overrideWithValue(repo),
          shareServiceProvider.overrideWithValue(recorder),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: NewsDetailScreen(id: firstId),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();

      expect(recorder.sharedNews?.id, firstId);
      expect(recorder.sharedNews?.title, startsWith('New Library Wing'));
    });

    testWidgets(
      'EventDetailScreen Share button calls ShareService.shareEvent',
      (tester) async {
        final recorder = _RecordingShareService();
        const repo = MockEventsRepository();
        final events = await repo.getEvents();
        final firstId = events.first.id;

        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            eventsRepositoryProvider.overrideWithValue(repo),
            shareServiceProvider.overrideWithValue(recorder),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.light(),
              home: EventDetailScreen(id: firstId),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.share_outlined));
        await tester.pumpAndSettle();

        expect(recorder.sharedEvent?.id, firstId);
        expect(recorder.sharedEvent?.title, events.first.title);
      },
    );
  });
}

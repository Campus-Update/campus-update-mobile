import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/calendar/data/official_calendar.dart';
import '../features/events/data/events_repository.dart';
import '../features/news/data/news_repository.dart';
import '../shared/data/feed_repository.dart';

/// How long the feed's image links are trusted. The API signs them for 15
/// minutes; reloading a little sooner means a link is never used after it
/// has expired.
const feedLinkLifetime = Duration(minutes: 10);

/// When the feed's image links were last fetched, and the reload that
/// replaces them once they are about to expire.
///
/// The feed is kept in memory while the app runs, so without this a student
/// who comes back to the app, or keeps it open, past the links' lifetime
/// sees blank images. Watched by the app root so it listens from launch.
class FeedFreshness extends Notifier<DateTime> {
  final DateTime Function() _now;

  FeedFreshness([DateTime Function()? now]) : _now = now ?? DateTime.now;

  @override
  DateTime build() {
    final listener = AppLifecycleListener(onResume: refreshIfStale);
    ref.onDispose(listener.dispose);
    return _now();
  }

  /// Whether the image links are old enough that they may have expired.
  bool get isStale => _now().difference(state) >= feedLinkLifetime;

  /// Reloads the feed when its links may have expired: on return to the app,
  /// and when an image fails to load. Otherwise a failed image is simply
  /// broken, and reloading would not help.
  void refreshIfStale() {
    if (isStale) refresh();
  }

  /// Fetches every loaded feed again, keeping what is on screen until the
  /// new lists arrive.
  void refresh() {
    state = _now();
    // Home, alerts and detail screens read through the repository.
    ref.invalidate(feedRepositoryProvider);
    ref.invalidate(officialCalendarProvider);
    // The News and Events tabs keep their own lists; reload only the ones
    // the student has opened.
    if (ref.exists(newsListProvider)) {
      ref.read(newsListProvider.notifier).reload();
    }
    if (ref.exists(eventsListProvider)) {
      ref.read(eventsListProvider.notifier).reload();
    }
  }
}

final feedFreshnessProvider = NotifierProvider<FeedFreshness, DateTime>(
  FeedFreshness.new,
);

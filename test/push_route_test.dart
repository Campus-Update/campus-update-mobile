import 'package:campus_update/app/router.dart';
import 'package:campus_update/core/notifications/push_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PushService.routeFor', () {
    test('opens the post an alert is about', () {
      expect(
        PushService.routeFor({'type': 'News', 'contentId': 'n1'}),
        '${Routes.news}/n1',
      );
      expect(
        PushService.routeFor({'type': 'Event', 'contentId': 'e1'}),
        '${Routes.events}/e1',
      );
      expect(
        PushService.routeFor({'type': 'Announcement', 'contentId': 'a1'}),
        '${Routes.announcements}/a1',
      );
    });

    test('falls back to the alerts list when it cannot place the alert', () {
      expect(PushService.routeFor({}), Routes.notifications);
      expect(
        PushService.routeFor({'type': 'Advertisement', 'contentId': 'x'}),
        Routes.notifications,
      );
      expect(
        PushService.routeFor({'type': 'News', 'contentId': ''}),
        Routes.notifications,
      );
    });
  });
}

import 'package:campus_update/app/router.dart';
import 'package:campus_update/shared/utils/share_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
  });
}

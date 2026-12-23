import 'package:campus_update/app/router.dart';
import 'package:campus_update/shared/utils/share_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('shared links', () {
    test('point at the post, on the path the app routes', () {
      expect(newsShareLink('n1'), '$shareSite${Routes.news}/n1');
      expect(eventShareLink('e1'), '$shareSite${Routes.events}/e1');
    });
  });
}

import 'dart:io';

import 'package:campus_update/features/profile/data/profile_repository.dart';
import 'package:campus_update/features/profile/domain/user_profile.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/scripted_adapter.dart';

void main() {
  group('profile photo', () {
    test('uploads the file as multipart "file" with its image type', () async {
      final dir = await Directory.systemTemp.createTemp('photo');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/me.png')..writeAsBytesSync([1, 2, 3]);
      final adapter = ScriptedAdapter(200, {
        'email': 'a@b.c',
        'profileImageUrl': 'https://cdn.test/me.webp?sig=1',
      });

      final profile = await scriptedProfileRepo(adapter).uploadPhoto(file.path);

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/api/v1/auth/profile/photo');
      final form = request.data as FormData;
      expect(form.files.single.key, 'file');
      expect(form.files.single.value.contentType?.mimeType, 'image/png');
      expect(profile.profileImageUrl, 'https://cdn.test/me.webp?sig=1');
    });

    test('picks the content type from the file name', () {
      expect(photoContentType('/x/a.JPG'), 'image/jpeg');
      expect(photoContentType('/x/a.jpeg'), 'image/jpeg');
      expect(photoContentType('/x/a.png'), 'image/png');
      expect(photoContentType('/x/a.webp'), 'image/webp');
    });

    test('the server photo wins over one kept on the phone', () {
      const p = UserProfile(
        avatarPath: '/local.jpg',
        profileImageUrl: 'https://cdn.test/a',
      );
      expect(p.photo, 'https://cdn.test/a');
      expect(const UserProfile(avatarPath: '/local.jpg').photo, '/local.jpg');
    });

    test('a server answer without a photo clears the old link', () {
      const before = UserProfile(profileImageUrl: 'https://cdn.test/a');
      final after = before.mergedWith(const UserProfile(email: 'a@b.c'));
      expect(after.profileImageUrl, isNull);
    });

    test('the expiring link is never stored on the phone', () {
      const p = UserProfile(profileImageUrl: 'https://cdn.test/a');
      expect(p.toJson().containsKey('profileImageUrl'), isFalse);
    });
  });
}

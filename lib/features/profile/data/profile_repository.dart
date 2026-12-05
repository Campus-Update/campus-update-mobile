import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/network_providers.dart';
import '../domain/user_profile.dart';

/// Reads the signed-in user from the API.
///
/// Login and register hand back tokens and nothing else, so this is the only
/// way to learn who the session belongs to — which matters on a device the
/// user did not register on, where nothing was ever stored locally.
class ProfileRepository {
  const ProfileRepository(this._dio);

  final Dio _dio;

  Future<UserProfile> fetch() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/api/v1/auth/profile');
      return UserProfile.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }

  /// `PUT /auth/profile`: name and matriculation or staff number.
  Future<UserProfile> updateDetails({
    required String firstName,
    required String lastName,
    String? matriculationOrStaffNumber,
  }) async {
    try {
      final res = await _dio.put<Map<String, dynamic>>(
        '/api/v1/auth/profile',
        data: {
          'firstName': firstName,
          'lastName': lastName,
          'matriculationOrStaffNumber': matriculationOrStaffNumber,
        },
      );
      return UserProfile.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }

  /// `POST /auth/change-password`. Signs out every other device.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _dio.post<void>(
        '/api/v1/auth/change-password',
        data: {'currentPassword': currentPassword, 'newPassword': newPassword},
      );
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }

  /// `PUT /auth/academic-settings`: the academic IDs and feed settings,
  /// replaced as one set. See [UserProfile.toAcademicSettingsJson].
  Future<UserProfile> updateAcademicSettings(UserProfile profile) async {
    try {
      final res = await _dio.put<Map<String, dynamic>>(
        '/api/v1/auth/academic-settings',
        data: profile.toAcademicSettingsJson(),
      );
      return UserProfile.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }

  /// `POST /auth/profile/photo`: replaces the profile photo. The API takes
  /// JPEG, PNG or WebP up to 5 MB, shrinks it to 512 px and answers with the
  /// profile, whose `profileImageUrl` points at the new photo.
  Future<UserProfile> uploadPhoto(String path) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/api/v1/auth/profile/photo',
        data: FormData.fromMap({
          'file': await MultipartFile.fromFile(
            path,
            contentType: DioMediaType.parse(photoContentType(path)),
          ),
        }),
      );
      return UserProfile.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }

  /// `DELETE /auth/account`: permanently deletes the account and its data.
  ///
  /// Throws [ApiException] whenever the server did not delete it, so the app
  /// never signs out as if it had: 403 for admin accounts, 409 for accounts
  /// that have published posts.
  Future<void> deleteAccount() async {
    try {
      await _dio.delete<void>('/api/v1/auth/account');
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }
}

/// The type the API checks the photo's bytes against. The picker hands back
/// JPEG on iOS and the original format on Android.
String photoContentType(String path) {
  final ext = path.split('.').last.toLowerCase();
  return switch (ext) {
    'png' => 'image/png',
    'webp' => 'image/webp',
    _ => 'image/jpeg',
  };
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(dioProvider)),
);

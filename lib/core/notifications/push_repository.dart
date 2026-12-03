import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_exception.dart';
import '../network/network_providers.dart';

/// The API's side of push: which phones a user can be reached on, and what
/// happened to each alert once it arrived.
class PushRepository {
  const PushRepository(this._dio);

  final Dio _dio;

  /// `POST /devices`. The API keys registrations by token, so calling this
  /// again with the same token updates the row instead of adding one.
  ///
  /// [platform] is the API's `PushPlatform`: `Android` or `Ios`.
  Future<String?> registerDevice({
    required String token,
    required String platform,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/api/v1/devices',
        data: {'token': token, 'platform': platform},
      );
      return res.data?['id'] as String?;
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }

  /// `DELETE /devices/{id}`: stop sending to this phone.
  Future<void> removeDevice(String id) async {
    try {
      await _dio.delete<void>('/api/v1/devices/$id');
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }

  /// `POST /notifications/{id}/ack` with `delivered` or `opened`, which feeds
  /// the admins' delivery and open counts.
  Future<void> acknowledge(String notificationId, String state) async {
    try {
      await _dio.post<void>(
        '/api/v1/notifications/$notificationId/ack',
        data: {'state': state},
      );
    } on DioException catch (e) {
      throw ApiException.from(e);
    }
  }
}

final pushRepositoryProvider = Provider<PushRepository>(
  (ref) => PushRepository(ref.watch(dioProvider)),
);

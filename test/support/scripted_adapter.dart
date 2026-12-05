import 'dart:convert';
import 'dart:typed_data';

import 'package:campus_update/features/profile/data/profile_repository.dart';
import 'package:dio/dio.dart';

/// Answers every request with [status] and [body], and remembers each one.
class ScriptedAdapter implements HttpClientAdapter {
  ScriptedAdapter(this.status, [this.body]);

  final int status;
  final Map<String, dynamic>? body;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      body == null ? '' : jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// A [ProfileRepository] whose requests all go to [adapter].
ProfileRepository scriptedProfileRepo(ScriptedAdapter adapter) =>
    ProfileRepository(
      Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = adapter,
    );

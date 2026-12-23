import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../features/events/domain/event_item.dart';
import '../../features/news/domain/news_item.dart';

/// The website shared links live on. A link to a post opens the app on
/// that post; without the app it opens a page that points to the stores.
const shareSite = 'https://campusupdate.divacatech.com';

/// The link shared with a news article. Its path is the app's own route to
/// the article, which is how the app finds the post when the link is opened.
String newsShareLink(String id) => '$shareSite/news/${Uri.encodeComponent(id)}';

/// The link shared with an event.
String eventShareLink(String id) =>
    '$shareSite/events/${Uri.encodeComponent(id)}';

/// Opens the platform share sheet for articles and events, with the post's
/// picture attached when it has one, falling back to copying the formatted
/// text to the clipboard if sharing is unavailable.
class ShareService {
  const ShareService({
    SharePlus? sharePlus,
    Future<XFile?> Function(String url)? fetchImage,
  }) : _sharePlus = sharePlus,
       _fetchImage = fetchImage ?? downloadShareImage;

  final SharePlus? _sharePlus;
  final Future<XFile?> Function(String url) _fetchImage;

  SharePlus get _client => _sharePlus ?? SharePlus.instance;

  /// Shares a news [article] via the native share sheet.
  Future<void> shareNews(BuildContext context, NewsItem article) {
    return shareText(
      context: context,
      text: formatNews(article),
      subject: article.title.trim(),
      imageUrl: article.imageUrl,
    );
  }

  /// Shares an [event] via the native share sheet.
  Future<void> shareEvent(BuildContext context, EventItem event) {
    return shareText(
      context: context,
      text: formatEvent(event),
      subject: event.title.trim(),
      imageUrl: event.imageUrl,
    );
  }

  /// Formats a news [article] into a readable share message.
  static String formatNews(NewsItem article) {
    final parts = <String>[article.title.trim()];
    final detail = (article.body ?? article.summary).trim();
    if (detail.isNotEmpty) {
      parts.add(_truncate(detail, 350));
    }
    final author = article.author.trim();
    if (author.isNotEmpty) {
      parts.add('Source: $author');
    }
    parts.add('Shared via Campus Update\n${newsShareLink(article.id)}');
    return parts.join('\n\n');
  }

  /// Formats an [event] into a readable share message.
  static String formatEvent(EventItem event) {
    final parts = <String>[event.title.trim()];
    final when = [
      event.dateFormatted.trim(),
      if (event.time.trim().isNotEmpty) event.time.trim(),
    ].where((s) => s.isNotEmpty).join(' · ');
    final where = event.location.trim();
    final regUrl = (event.registrationUrl ?? '').trim();

    final meta = <String>[
      if (when.isNotEmpty) 'When: $when',
      if (where.isNotEmpty) 'Where: $where',
      if (regUrl.isNotEmpty) 'Register: $regUrl',
    ];
    if (meta.isNotEmpty) {
      parts.add(meta.join('\n'));
    }
    final desc = event.description.trim();
    if (desc.isNotEmpty) {
      parts.add(_truncate(desc, 250));
    }
    parts.add('Shared via Campus Update\n${eventShareLink(event.id)}');
    return parts.join('\n\n');
  }

  /// Invokes the OS share sheet and falls back to clipboard on failure or
  /// unsupported platforms. The picture at [imageUrl] goes along when it can
  /// be downloaded; otherwise the text is shared alone.
  Future<void> shareText({
    required BuildContext context,
    required String text,
    String? subject,
    String? imageUrl,
  }) async {
    final origin = _shareOrigin(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final image = imageUrl != null && imageUrl.startsWith('http')
        ? await _fetchImage(imageUrl)
        : null;
    try {
      final result = await _client.share(
        ShareParams(
          text: text,
          subject: subject,
          title: subject,
          files: image == null ? null : [image],
          sharePositionOrigin: origin,
        ),
      );
      if (result.status == ShareResultStatus.unavailable) {
        await _copyFallback(text, messenger);
      }
    } on PlatformException {
      await _copyFallback(text, messenger);
    } on MissingPluginException {
      await _copyFallback(text, messenger);
    }
  }

  /// Downloads the picture at [url] to a temporary file for the share
  /// sheet. Null when it can't be fetched in a few seconds, as with an
  /// expired link or no connection.
  static Future<XFile?> downloadShareImage(String url) async {
    try {
      final res = await Dio().get<List<int>>(
        url,
        options: Options(
          responseType: ResponseType.bytes,
          sendTimeout: const Duration(seconds: 6),
          receiveTimeout: const Duration(seconds: 6),
        ),
      );
      final bytes = res.data;
      if (bytes == null || bytes.isEmpty) return null;
      final type = res.headers.value(Headers.contentTypeHeader) ?? '';
      final (ext, mime) = type.contains('png')
          ? ('png', 'image/png')
          : type.contains('webp')
          ? ('webp', 'image/webp')
          : ('jpg', 'image/jpeg');
      final file = File(
        '${Directory.systemTemp.path}/campus-update-share.$ext',
      );
      await file.writeAsBytes(bytes, flush: true);
      return XFile(file.path, mimeType: mime);
    } catch (_) {
      return null;
    }
  }

  static Future<void> _copyFallback(
    String text,
    ScaffoldMessengerState? messenger,
  ) async {
    await Clipboard.setData(ClipboardData(text: text));
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Copied to clipboard'),
          duration: Duration(seconds: 2),
        ),
      );
  }

  static Rect? _shareOrigin(BuildContext context) {
    final renderObject = context.findRenderObject();
    if (renderObject is RenderBox &&
        renderObject.hasSize &&
        renderObject.size.width > 0 &&
        renderObject.size.height > 0) {
      return renderObject.localToGlobal(Offset.zero) & renderObject.size;
    }
    return null;
  }

  static String _truncate(String value, int maxLength) {
    if (value.length <= maxLength) return value;
    final cut = value.lastIndexOf(RegExp(r'\s'), maxLength);
    final end = cut > maxLength ~/ 2 ? cut : maxLength;
    return '${value.substring(0, end).trimRight()}...';
  }
}

final shareServiceProvider = Provider<ShareService>(
  (ref) => const ShareService(),
);

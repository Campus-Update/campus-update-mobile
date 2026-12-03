import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../features/events/domain/event_item.dart';
import '../../features/news/domain/news_item.dart';

/// Opens the platform share sheet for articles and events, falling back to
/// copying the formatted text to the clipboard if sharing is unavailable.
class ShareService {
  const ShareService({SharePlus? sharePlus}) : _sharePlus = sharePlus;

  final SharePlus? _sharePlus;

  SharePlus get _client => _sharePlus ?? SharePlus.instance;

  /// Shares a news [article] via the native share sheet.
  Future<void> shareNews(BuildContext context, NewsItem article) {
    return shareText(
      context: context,
      text: formatNews(article),
      subject: article.title.trim(),
    );
  }

  /// Shares an [event] via the native share sheet.
  Future<void> shareEvent(BuildContext context, EventItem event) {
    return shareText(
      context: context,
      text: formatEvent(event),
      subject: event.title.trim(),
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
    parts.add('Shared via Campus Update');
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
    parts.add('Shared via Campus Update');
    return parts.join('\n\n');
  }

  /// Invokes the OS share sheet and falls back to clipboard on failure or
  /// unsupported platforms.
  Future<void> shareText({
    required BuildContext context,
    required String text,
    String? subject,
  }) async {
    final origin = _shareOrigin(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final result = await _client.share(
        ShareParams(
          text: text,
          subject: subject,
          title: subject,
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

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/feed_freshness.dart';
import '../../app/theme/app_colors.dart';
import 'skeleton.dart';

/// A picture from the feed: shimmers while it loads, shows [fallbackIcon]
/// if it can't be loaded, and is decoded at the size it is drawn rather
/// than at the size it was uploaded.
///
/// A failed load may mean the API's signed link has expired, so it asks for
/// the feed to be fetched again when the links are old enough for that.
class FeedImage extends ConsumerWidget {
  const FeedImage(
    this.url, {
    super.key,
    this.fit = BoxFit.cover,
    this.fallbackIcon = Icons.crop_original_outlined,
    this.iconSize = 24,
    this.fallback,
  });

  final String url;
  final BoxFit fit;
  final IconData fallbackIcon;
  final double iconSize;

  /// Drawn instead of the icon when the picture can't be loaded.
  final Widget? fallback;

  /// The width to decode at, in pixels, for a box of [box] logical pixels.
  ///
  /// A covering picture wider than its box is scaled to the box's height, so
  /// its decoded width must allow for that. Pictures up to twice as wide as
  /// they are tall stay sharp.
  static int? decodeWidth(BoxConstraints box, double pixelRatio) {
    if (!box.hasBoundedWidth) return null;
    final logical = box.hasBoundedHeight
        ? math.max(box.maxWidth, box.maxHeight * 2)
        : box.maxWidth;
    final pixels = (logical * pixelRatio).round();
    return pixels > 0 ? pixels : null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, box) => Image.network(
        url,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        cacheWidth: decodeWidth(box, pixelRatio),
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : const Shimmer(child: SkeletonBox(height: double.infinity)),
        errorBuilder: (context, error, stack) {
          // Not during build: reloading changes providers.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              ref.read(feedFreshnessProvider.notifier).refreshIfStale();
            }
          });
          return fallback ??
              ColoredBox(
                color: AppColors.indigoSurface,
                child: Center(
                  child: Icon(
                    fallbackIcon,
                    size: iconSize,
                    color: AppColors.indigo.withValues(alpha: 0.25),
                  ),
                ),
              );
        },
      ),
    );
  }
}

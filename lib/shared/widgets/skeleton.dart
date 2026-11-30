import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// Sweeps a soft band of light across its [child], left to right, on a loop.
///
/// The child should be drawn from [SkeletonBox]es: the sweep is masked onto
/// whatever is painted, so the placeholder shapes shimmer and the gaps
/// between them stay blank.
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child});

  final Widget child;

  static const _period = Duration(milliseconds: 1400);

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: Shimmer._period,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Respect the system's reduce-motion setting: plain blocks, no sweep.
    if (MediaQuery.of(context).disableAnimations) return widget.child;

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) => LinearGradient(
            colors: const [
              AppColors.skeletonBase,
              AppColors.skeletonHighlight,
              AppColors.skeletonBase,
            ],
            stops: const [0.35, 0.5, 0.65],
            begin: const Alignment(-1, -0.3),
            end: const Alignment(1, 0.3),
            // The band travels from fully off the left edge to fully off the
            // right.
            transform: _Slide(_controller.value * 2 - 1),
          ).createShader(bounds),
          child: child,
        );
      },
    );
  }
}

/// Shifts a gradient sideways by a fraction of the box's width.
class _Slide extends GradientTransform {
  const _Slide(this.fraction);

  final double fraction;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * fraction, 0, 0);
}

/// A grey placeholder block, in the shape of what it stands in for.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = 6,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.skeletonBase,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// A loading stand-in for a [ContentCard]: the thumbnail, label, two title
/// lines and the footer, at the card's own sizes so nothing jumps when the
/// real cards arrive.
class ContentCardSkeleton extends StatelessWidget {
  const ContentCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonBox(width: 120, height: 80, radius: 12),
        SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 64, height: 10),
                SizedBox(height: 10),
                SkeletonBox(height: 12),
                SizedBox(height: 7),
                FractionallySizedBox(
                  widthFactor: 0.7,
                  child: SkeletonBox(height: 12),
                ),
                SizedBox(height: 12),
                SkeletonBox(width: 80, height: 9),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// [count] shimmering [ContentCardSkeleton]s, spaced like a content list.
class ContentListSkeleton extends StatelessWidget {
  const ContentListSkeleton({super.key, this.count = 3, this.gap = 16});

  final int count;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      child: Shimmer(
        child: Column(
          children: [
            for (var i = 0; i < count; i++) ...[
              if (i > 0) SizedBox(height: gap),
              const ContentCardSkeleton(),
            ],
          ],
        ),
      ),
    );
  }
}

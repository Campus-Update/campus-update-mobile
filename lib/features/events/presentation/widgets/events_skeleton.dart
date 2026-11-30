import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../shared/widgets/widgets.dart';

/// What the Events tab shows while it loads: a featured card and two event
/// rows in grey, at the sizes of [FeaturedEventCard] and [EventCard], with a
/// light sweeping across them.
class EventsSkeleton extends StatelessWidget {
  const EventsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      child: const Shimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _FeaturedEventSkeleton(),
            SizedBox(height: 28),
            SkeletonBox(width: 120, height: 16),
            SizedBox(height: 10),
            _EventRowSkeleton(),
            SizedBox(height: 6),
            _EventRowSkeleton(),
          ],
        ),
      ),
    );
  }
}

/// [FeaturedEventCard]: 180pt picture, date line, title, two lines of
/// description, venue and the 48pt Register button.
class _FeaturedEventSkeleton extends StatelessWidget {
  const _FeaturedEventSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonBox(height: 180, radius: AppSpacing.radiusLg),
        SizedBox(height: 14),
        SkeletonBox(width: 110, height: 10),
        SizedBox(height: 10),
        FractionallySizedBox(widthFactor: 0.75, child: SkeletonBox(height: 16)),
        SizedBox(height: 10),
        SkeletonBox(height: 11),
        SizedBox(height: 6),
        FractionallySizedBox(widthFactor: 0.55, child: SkeletonBox(height: 11)),
        SizedBox(height: 10),
        SkeletonBox(width: 140, height: 10),
        SizedBox(height: 16),
        SkeletonBox(height: 48, radius: 24),
      ],
    );
  }
}

/// [EventCard]: 130pt square picture beside a title, date, venue and the
/// 34pt button at the bottom.
class _EventRowSkeleton extends StatelessWidget {
  const _EventRowSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(width: 130, height: 130, radius: AppSpacing.radiusLg),
          SizedBox(width: 14),
          Expanded(
            child: SizedBox(
              height: 130,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 2),
                  SkeletonBox(height: 13),
                  SizedBox(height: 7),
                  FractionallySizedBox(
                    widthFactor: 0.6,
                    child: SkeletonBox(height: 13),
                  ),
                  Spacer(),
                  SkeletonBox(width: 100, height: 9),
                  SizedBox(height: 7),
                  SkeletonBox(width: 80, height: 9),
                  SizedBox(height: 12),
                  SkeletonBox(height: 34, radius: 17),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

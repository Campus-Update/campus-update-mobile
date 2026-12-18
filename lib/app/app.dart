import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/notifications/push_service.dart';
import 'router.dart';
import 'theme/app_theme.dart';
import 'feed_freshness.dart';

class CampusUpdateApp extends ConsumerWidget {
  const CampusUpdateApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(pushBootstrapProvider);
    ref.watch(feedFreshnessProvider);
    return MaterialApp.router(
      title: 'Campus Update',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      // The screens are designed light-only and most paint a white
      // background, so following a phone's dark mode would put light text on
      // white. Bring back dark mode only with a dark design for every screen.
      themeMode: ThemeMode.light,
      routerConfig: ref.watch(routerProvider),
    );
  }
}

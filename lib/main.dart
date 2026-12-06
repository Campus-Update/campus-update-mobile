import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/env/env.dart';
import 'core/notifications/push_service.dart';
import 'core/storage/storage_providers.dart';
import 'firebase_options_prod.dart' as prod;
import 'firebase_options_staging.dart' as staging;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // iOS launches with the status bar hidden (Info.plist) so the native splash
  // fills the screen. Show it again for the app itself: the splash screen
  // restores it only when it is disposed, and a launch that skips building
  // it would leave the time and battery hidden everywhere.
  await SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.edgeToEdge,
    overlays: SystemUiOverlay.values,
  );

  // Loaded here so preferences can be read synchronously everywhere else —
  // the router needs to know on the first frame whether onboarding was seen.
  final prefs = await SharedPreferences.getInstance();

  // Firebase carries push notifications and nothing else. If it fails to
  // start, the app runs as before, just without alerts.
  try {
    await Firebase.initializeApp(
      // Each app (staging / store) is its own Firebase app.
      options: Env.isProd
          ? prod.DefaultFirebaseOptions.currentPlatform
          : staging.DefaultFirebaseOptions.currentPlatform,
    );
    PushService.firebaseReady = true;
  } catch (e) {
    debugPrint('Firebase failed to start: $e');
  }

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const CampusUpdateApp(),
    ),
  );
}

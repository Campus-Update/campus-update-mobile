import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/notifications/push_service.dart';
import 'core/storage/storage_providers.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Loaded here so preferences can be read synchronously everywhere else —
  // the router needs to know on the first frame whether onboarding was seen.
  final prefs = await SharedPreferences.getInstance();

  // Firebase carries push notifications and nothing else. If it fails to
  // start, the app runs as before, just without alerts.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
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

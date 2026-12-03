import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router.dart';
import '../auth/auth_state.dart';
import '../storage/storage_providers.dart';
import 'push_repository.dart';

/// Push notifications, from permission to the screen an alert opens.
///
/// The API decides who is alerted and when — on publish, to the post's
/// audience, and for emergency alerts whatever the user's setting. The app's
/// part is to hand the API a token it can send to, take it back on sign-out,
/// and open the right post when an alert is tapped.
class PushService {
  PushService(this._ref);

  final Ref _ref;

  /// Set by main() once Firebase has started. Stays false in tests and if
  /// Firebase fails to start, and then everything here does nothing.
  static bool firebaseReady = false;

  bool _started = false;
  final _subscriptions = <StreamSubscription<Object?>>[];

  /// Whether the API has this phone's token for the current session.
  bool _registered = false;

  /// Alerts already opened. iOS can report one tap twice, which would push
  /// the same post twice and make Back land on it again.
  final _opened = <String>{};

  /// Tries registering again when the app comes back to the front, for when
  /// it could not at sign-in: no network, or alerts allowed later in the
  /// phone's settings.
  AppLifecycleListener? _lifecycle;

  /// Android shows nothing for a push that arrives while the app is open, so
  /// the app posts it itself, the same notification a closed app would get.
  /// iOS shows its own banner and does not use this.
  final _local = FlutterLocalNotificationsPlugin();
  bool _localReady = false;

  /// Where every alert goes on Android. The manifest names it as FCM's
  /// default, so alerts sent while the app is closed use it too.
  static const _channel = AndroidNotificationChannel(
    'campus_alerts',
    'Campus alerts',
    description: 'News, events and announcements from your school.',
    importance: Importance.high,
  );

  PushRepository get _api => _ref.read(pushRepositoryProvider);

  /// Starts push for a signed-in user. Safe to call more than once.
  Future<void> start() async {
    if (!firebaseReady || _started) return;
    _started = true;
    final messaging = FirebaseMessaging.instance;

    try {
      // iOS hides alerts while the app is open unless told otherwise.
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
      if (Platform.isAndroid) await _startLocal();
      _subscriptions
        ..add(FirebaseMessaging.onMessageOpenedApp.listen((m) => _open(m.data)))
        ..add(FirebaseMessaging.onMessage.listen(_showInApp));

      // The app was started by tapping an alert.
      final initial = await messaging.getInitialMessage();
      if (initial != null) unawaited(_open(initial.data));

      // ignore: deprecated_member_use, see _token.
      _subscriptions.add(messaging.onTokenRefresh.listen(_register));
      _lifecycle = AppLifecycleListener(onResume: _registerIfMissing);

      final settings = await messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;
      final token = await _token(messaging);
      if (token != null) await _register(token);
    } catch (e) {
      debugPrint('Push setup failed: $e');
    }
  }

  Future<void> _registerIfMissing() async {
    if (!_started || _registered) return;
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.getNotificationSettings();
      if (settings.authorizationStatus != AuthorizationStatus.authorized &&
          settings.authorizationStatus != AuthorizationStatus.provisional) {
        return;
      }
      final token = await _token(messaging);
      if (token != null) await _register(token);
    } catch (e) {
      debugPrint('Push retry failed: $e');
    }
  }

  /// Stops alerts to this phone for the account that is leaving.
  ///
  /// Call before the session's tokens are cleared: removing the registration
  /// is an authenticated call. Pass `removeFromServer: false` when the account
  /// itself is gone and the API has dropped its devices already.
  Future<void> stop({bool removeFromServer = true}) async {
    if (!firebaseReady) return;
    // Cleared first: a failed call below can end the session, and signing out
    // again must not come back through here and try once more.
    final wasStarted = _started;
    _started = false;
    _registered = false;
    _lifecycle?.dispose();
    _lifecycle = null;
    for (final s in _subscriptions) {
      await s.cancel();
    }
    _subscriptions.clear();

    final prefs = _ref.read(prefsStorageProvider);
    final deviceId = prefs.pushDeviceId;
    await prefs.setPushDeviceId(null);
    if (deviceId != null && removeFromServer) {
      try {
        await _api.removeDevice(deviceId);
      } catch (_) {
        // Deleting the token below stops delivery to this phone regardless.
      }
    }
    if (wasStarted || deviceId != null) {
      try {
        // ignore: deprecated_member_use, see _token.
        await FirebaseMessaging.instance.deleteToken();
      } catch (_) {}
    }
  }

  /// The FCM registration token. On iOS it exists only once Apple has issued the phone's
  /// push token, which can take a moment after permission and never comes on
  /// a simulator.
  Future<String?> _token(FirebaseMessaging messaging) async {
    if (Platform.isIOS) {
      for (var attempt = 0; attempt < 10; attempt++) {
        if (await messaging.getAPNSToken() != null) break;
        await Future<void>.delayed(const Duration(seconds: 1));
      }
      if (await messaging.getAPNSToken() == null) return null;
    }
    // The classic FCM registration token, which is what the API sends to
    // (FirebaseAdmin `Message.Token`). firebase_messaging 17 deprecates it for
    // register()/onRegistered, which hand out a Firebase Installation ID for
    // a newer send model; move both sides together if the backend adopts it.
    // ignore: deprecated_member_use
    return messaging.getToken();
  }

  Future<void> _register(String token) async {
    try {
      final id = await _api.registerDevice(
        token: token,
        platform: Platform.isIOS ? 'Ios' : 'Android',
      );
      _registered = true;
      if (id != null) {
        await _ref.read(prefsStorageProvider).setPushDeviceId(id);
      }
    } catch (e) {
      debugPrint('Push registration failed: $e');
    }
  }

  /// Sets up the notifications the app posts itself, and opens the post when
  /// the app was started by tapping one.
  Future<void> _startLocal() async {
    // Once per app run: signing out and in again must not set it up twice or
    // reopen the alert the app was launched from.
    if (_localReady) return;
    _localReady = true;
    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_notification'),
      ),
      onDidReceiveNotificationResponse: (r) => _open(_decode(r.payload)),
    );
    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);
    final launch = await _local.getNotificationAppLaunchDetails();
    final response = launch?.notificationResponse;
    if (launch?.didNotificationLaunchApp == true && response != null) {
      unawaited(_open(_decode(response.payload)));
    }
  }

  /// An alert arrived while the app was open. iOS shows its own banner;
  /// Android shows nothing, so the app posts the notification itself.
  void _showInApp(RemoteMessage message) {
    _acknowledge(message.data, 'delivered');
    final alert = message.notification;
    if (!Platform.isAndroid || !_localReady || alert == null) return;
    unawaited(
      _local.show(
        id: message.messageId.hashCode,
        title: alert.title,
        body: alert.body,
        payload: jsonEncode(message.data),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            importance: Importance.high,
            priority: Priority.high,
            color: const Color(0xFF4F46E5),
            styleInformation: BigTextStyleInformation(alert.body ?? ''),
          ),
        ),
      ),
    );
  }

  static Map<String, dynamic> _decode(String? payload) {
    if (payload == null || payload.isEmpty) return const {};
    try {
      return Map<String, dynamic>.from(jsonDecode(payload) as Map);
    } catch (_) {
      return const {};
    }
  }

  /// Opens the post an alert is about.
  Future<void> _open(Map<String, dynamic> data) async {
    final key = data['notificationId']?.toString() ?? jsonEncode(data);
    if (!_opened.add(key)) return;
    _acknowledge(data, 'opened');
    final router = _ref.read(routerProvider);
    // Started from a tap, the app may still be restoring the session on the
    // splash screen; opening the post over it would leave Back nowhere useful.
    for (var i = 0; i < 20; i++) {
      if (_ref.read(authProvider) == AuthStatus.signedIn &&
          router.routerDelegate.currentConfiguration.uri.path !=
              Routes.splash) {
        break;
      }
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    unawaited(router.push(routeFor(data)));
  }

  void _acknowledge(Map<String, dynamic> data, String state) {
    final id = data['notificationId'];
    if (id is! String || id.isEmpty) return;
    unawaited(_api.acknowledge(id, state).catchError((Object _) {}));
  }

  /// Where an alert leads, from the `type` and `contentId` the API sends.
  /// Anything it cannot place opens the alerts list.
  static String routeFor(Map<String, dynamic> data) {
    final id = data['contentId'];
    if (id is! String || id.isEmpty) return Routes.notifications;
    return switch (data['type']) {
      'News' => '${Routes.news}/$id',
      'Event' => '${Routes.events}/$id',
      'Announcement' => '${Routes.announcements}/$id',
      _ => Routes.notifications,
    };
  }

  void dispose() {
    _lifecycle?.dispose();
    for (final s in _subscriptions) {
      s.cancel();
    }
  }
}

final pushServiceProvider = Provider<PushService>((ref) {
  final service = PushService(ref);
  ref.onDispose(service.dispose);
  return service;
});

/// Starts push whenever a session begins, including one restored at launch.
/// Watched by the app root so it lives as long as the app.
final pushBootstrapProvider = Provider<void>((ref) {
  final push = ref.watch(pushServiceProvider);
  ref.listen<AuthStatus>(authProvider, (_, status) {
    if (status == AuthStatus.signedIn) push.start();
  }, fireImmediately: true);
});

import 'package:flutter/services.dart' show appFlavor;

/// App environment, taken from the build flavor.
///
/// There are two apps, built from the same code:
///
/// - `staging`: the team's test app, "Campus STG" on the home screen. It has
///   its own app ID, goes to TestFlight and Play internal testing, and always
///   talks to the staging API. A plain `flutter run` builds this one (pubspec.yaml's
///   default-flavor).
/// - `prod`: the store app, "Campus Update". Build it with `--flavor prod`.
///
/// A build can still override the API without editing code:
/// `--dart-define=API_BASE_URL=https://...`
enum Flavor { staging, prod }

abstract final class Env {
  /// Whether the prod app talks to the production API.
  ///
  /// False for now: the production database holds no schools or posts yet, so
  /// the store app stays on staging until the backend team has set production
  /// up and copied the staging data across. Flip this to true then, and ship
  /// it as a store build (and a Shorebird patch).
  static const bool _prodApiReady = false;

  /// The deployed staging API, on Google Cloud Run. Running the backend on
  /// your own machine instead needs a different host: `10.0.2.2` from the
  /// Android emulator, or `adb reverse tcp:5124 tcp:5124` and `localhost` from
  /// a real phone, which cannot see the laptop's loopback on its own.
  static const _stagingUrl =
      'https://campus-update-api-staging-182508374043.us-east1.run.app';

  /// The production API on Google Cloud Run, live since 4 Dec 2026.
  static const _prodUrl =
      'https://campus-update-api-production-182508374043.us-east1.run.app';

  /// The flavor this binary was built with. A build with no flavor at all
  /// (unit tests) counts as staging, so nothing ever reaches production by
  /// accident.
  static final Flavor flavor = appFlavor == 'prod'
      ? Flavor.prod
      : Flavor.staging;

  static const String _urlOverride = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl {
    if (_urlOverride.isNotEmpty) return _urlOverride;
    return flavor == Flavor.prod && _prodApiReady ? _prodUrl : _stagingUrl;
  }

  static bool get isProd => flavor == Flavor.prod;

  /// Network logging is on in the staging app and off in the store app.
  static bool get isDev => !isProd;
}

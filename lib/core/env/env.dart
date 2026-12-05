/// App environment.
///
/// To switch environments, change [_active] below — that is the only line you
/// need to touch. A build can still override it without editing code:
/// `flutter build apk --dart-define=API_BASE_URL=https://...`
enum Flavor { dev, staging, prod }

abstract final class Env {
  // ---------------------------------------------------------------------------
  // Change this one line to switch environment.
  static const Flavor _active = Flavor.dev;
  // ---------------------------------------------------------------------------

  /// The API to develop against. The backend team's staging deployment is the
  /// one carrying current work, so dev and staging share it. Running the
  /// backend on your own machine instead needs a different host: `10.0.2.2`
  /// from the Android emulator, or `adb reverse tcp:5124 tcp:5124` and
  /// `localhost` from a real phone, which cannot see the laptop's loopback on
  /// its own.
  static const _devUrl = _stagingUrl;

  /// The deployed staging API, on Google Cloud Run. The old Vercel staging
  /// deployment is disabled (402).
  static const _stagingUrl =
      'https://campus-update-api-staging-182508374043.us-east1.run.app';

  /// The production API on Google Cloud Run, live since 4 Dec 2026. Its
  /// database was reset then and holds no schools or posts yet, so the store
  /// build stays on staging until the backend team has set production up.
  static const _prodUrl =
      'https://campus-update-api-production-182508374043.us-east1.run.app';

  static const Flavor flavor = bool.hasEnvironment('FLAVOR')
      ? _flavorFromDefine
      : _active;

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: _urlFor,
  );

  static const String _urlFor = flavor == Flavor.prod
      ? _prodUrl
      : flavor == Flavor.staging
      ? _stagingUrl
      : _devUrl;

  static const _flavorName = String.fromEnvironment('FLAVOR');
  static const Flavor _flavorFromDefine = _flavorName == 'prod'
      ? Flavor.prod
      : _flavorName == 'staging'
      ? Flavor.staging
      : Flavor.dev;

  static bool get isDev => flavor == Flavor.dev;
}

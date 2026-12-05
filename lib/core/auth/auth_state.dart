import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/profile/data/profile_providers.dart';
import '../../features/profile/data/profile_repository.dart';
import '../network/api_exception.dart';
import '../notifications/push_service.dart';
import '../storage/storage_providers.dart';

/// Which auth zone the router should show.
///
/// [unknown] is the splash state: the session is being restored from secure
/// storage and neither zone should be shown yet.
enum AuthStatus { unknown, signedOut, signedIn }

/// Session state.
///
/// Restoring is currently a token and session presence check. Once the auth repository
/// lands it should also validate the token and fetch the profile.
class AuthNotifier extends Notifier<AuthStatus> {
  @override
  AuthStatus build() {
    _restore();
    return AuthStatus.unknown;
  }

  Future<void> _restore() async {
    try {
      final token = await ref.read(secureStorageProvider).readAccessToken();
      final currentEmail = ref.read(prefsStorageProvider).currentUserEmail;
      state = (token != null || currentEmail != null)
          ? AuthStatus.signedIn
          : AuthStatus.signedOut;
    } catch (_) {
      // Keychain unavailable (tests, or a device that denies it): treat the
      // user as signed out rather than hanging on the splash screen forever.
      state = AuthStatus.signedOut;
    }
  }

  void signedIn({String? email, String? firstName, String? lastName}) {
    if (email != null && email.isNotEmpty) {
      ref
          .read(userProfileProvider.notifier)
          .signIn(email: email, firstName: firstName, lastName: lastName);
    }
    state = AuthStatus.signedIn;
  }

  /// Sets the state without touching storage. Used by the router tests and by
  /// the dev-only shortcut on the login screen.
  void signedOut() => state = AuthStatus.signedOut;

  Future<void> signOut() async {
    // Before the tokens go: taking this phone off the account is an
    // authenticated call.
    await ref.read(pushServiceProvider).stop();
    await ref.read(secureStorageProvider).clear();
    await ref.read(userProfileProvider.notifier).signOut();
    state = AuthStatus.signedOut;
  }

  /// The API refused to refresh the session. Like [signOut], but without the
  /// server call to take this phone off the account: it runs inside the
  /// failed refresh, so an authenticated call here would wait on that same
  /// refresh and never finish. Deleting the push token still stops alerts.
  Future<void> sessionExpired() async {
    await ref.read(pushServiceProvider).stop(removeFromServer: false);
    await ref.read(secureStorageProvider).clear();
    await ref.read(userProfileProvider.notifier).signOut();
    state = AuthStatus.signedOut;
  }

  /// Permanently deletes the account on the server, wipes local credentials
  /// and cached user profile data, and transitions back to [AuthStatus.signedOut].
  ///
  /// Throws [ApiException] when the server did not delete the account. The
  /// user then stays signed in, so the app never claims a deletion that did
  /// not happen.
  Future<void> deleteAccount() async {
    await ref.read(profileRepositoryProvider).deleteAccount();
    await ref.read(pushServiceProvider).stop(removeFromServer: false);
    await ref.read(secureStorageProvider).clear();
    await ref.read(userProfileProvider.notifier).deleteAccount();
    state = AuthStatus.signedOut;
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthStatus>(
  AuthNotifier.new,
);

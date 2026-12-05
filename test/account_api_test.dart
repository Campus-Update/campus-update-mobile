import 'package:campus_update/core/auth/auth_state.dart';
import 'package:campus_update/core/network/api_exception.dart';
import 'package:campus_update/core/storage/secure_storage.dart';
import 'package:campus_update/core/storage/storage_providers.dart';
import 'package:campus_update/features/profile/data/profile_providers.dart';
import 'package:campus_update/features/profile/data/profile_repository.dart';
import 'package:campus_update/features/profile/domain/user_profile.dart';
import 'package:campus_update/features/profile/presentation/widgets/delete_account_dialog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/scripted_adapter.dart';

class _FakeSecureStorage implements SecureStorage {
  bool cleared = false;

  @override
  Future<void> clear() async => cleared = true;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  group('ProfileRepository.deleteAccount', () {
    test('calls DELETE /api/v1/auth/account', () async {
      final adapter = ScriptedAdapter(204);
      await scriptedProfileRepo(adapter).deleteAccount();

      expect(adapter.requests.single.method, 'DELETE');
      expect(adapter.requests.single.path, '/api/v1/auth/account');
    });

    for (final status in [403, 404, 405, 409, 500]) {
      test('throws on $status instead of pretending it worked', () async {
        final adapter = ScriptedAdapter(status, {'title': 'No'});
        await expectLater(
          scriptedProfileRepo(adapter).deleteAccount(),
          throwsA(
            isA<ApiException>().having((e) => e.statusCode, 'status', status),
          ),
        );
      });
    }
  });

  group('AuthNotifier.deleteAccount when the server refuses', () {
    test('keeps the user signed in and their data on the phone', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final secure = _FakeSecureStorage();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          secureStorageProvider.overrideWithValue(secure),
          profileRepositoryProvider.overrideWithValue(
            scriptedProfileRepo(ScriptedAdapter(409, {'title': 'Has content'})),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(userProfileProvider.notifier)
          .setProfile(const UserProfile(email: 'author@example.com'));
      container
          .read(authProvider.notifier)
          .signedIn(email: 'author@example.com');

      await expectLater(
        container.read(authProvider.notifier).deleteAccount(),
        throwsA(isA<ApiException>()),
      );

      expect(container.read(authProvider), AuthStatus.signedIn);
      expect(secure.cleared, isFalse);
      expect(container.read(userProfileProvider)?.email, 'author@example.com');
    });
  });

  group('deleteAccountErrorMessage', () {
    test('points accounts the API will not delete at support', () {
      for (final status in [403, 409]) {
        final message = deleteAccountErrorMessage(
          ApiException(statusCode: status, message: 'x'),
        );
        expect(message, contains('divacacampusupdate@gmail.com'));
      }
    });

    test('says plainly that nothing was deleted otherwise', () {
      expect(
        deleteAccountErrorMessage(
          const ApiException(statusCode: 500, message: 'x'),
        ),
        'Your account was not deleted. Please try again.',
      );
    });
  });
}

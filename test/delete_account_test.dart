import 'package:campus_update/app/theme/app_theme.dart';
import 'package:campus_update/core/auth/auth_state.dart';
import 'package:campus_update/core/storage/prefs_storage.dart';
import 'package:campus_update/core/storage/secure_storage.dart';
import 'package:campus_update/core/storage/storage_providers.dart';
import 'package:campus_update/features/auth/data/school_repository.dart';
import 'package:campus_update/features/profile/data/profile_providers.dart';
import 'package:campus_update/features/profile/data/profile_repository.dart';
import 'package:campus_update/features/profile/domain/user_profile.dart';
import 'package:campus_update/features/profile/presentation/screens/profile_screen.dart';
import 'package:campus_update/features/profile/presentation/screens/settings_screen.dart';
import 'package:campus_update/features/profile/presentation/widgets/delete_account_dialog.dart';
import 'package:campus_update/shared/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/default_institution.dart';

class _FakeProfileRepo implements ProfileRepository {
  bool deleteAccountCalled = false;

  @override
  Future<void> deleteAccount() async {
    deleteAccountCalled = true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _FakeSecureStorage implements SecureStorage {
  bool cleared = false;

  @override
  Future<void> clear() async {
    cleared = true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;
  late PrefsStorage storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    storage = PrefsStorage(prefs);
  });

  group('PrefsStorage.deleteUserData', () {
    test('clears profile, saved articles, and current user email', () async {
      await storage.setCurrentUserEmail('test@example.com');
      await storage.saveUserProfile(
        const UserProfile(
          email: 'test@example.com',
          firstName: 'John',
          lastName: 'Doe',
        ),
      );
      await storage.setSavedArticleIds(['art-1', 'art-2']);

      expect(storage.getUserProfile('test@example.com'), isNotNull);
      expect(storage.savedArticleIds, ['art-1', 'art-2']);
      expect(storage.currentUserEmail, 'test@example.com');

      await storage.deleteUserData('test@example.com');

      expect(storage.getUserProfile('test@example.com'), isNull);
      expect(storage.savedArticleIds, isEmpty);
      expect(storage.currentUserEmail, isNull);
    });
  });

  group('AuthNotifier.deleteAccount', () {
    test('calls repository, clears storage, and resets auth status', () async {
      final fakeRepo = _FakeProfileRepo();
      final fakeStorage = _FakeSecureStorage();

      await storage.setCurrentUserEmail('test@example.com');
      await storage.saveUserProfile(
        const UserProfile(
          email: 'test@example.com',
          firstName: 'John',
          lastName: 'Doe',
        ),
      );

      final container = ProviderContainer(
        overrides: [
          prefsStorageProvider.overrideWithValue(storage),
          secureStorageProvider.overrideWithValue(fakeStorage),
          profileRepositoryProvider.overrideWithValue(fakeRepo),
        ],
      );

      container.read(authProvider.notifier).signedIn(email: 'test@example.com');
      expect(container.read(authProvider), AuthStatus.signedIn);

      await container.read(authProvider.notifier).deleteAccount();

      expect(fakeRepo.deleteAccountCalled, isTrue);
      expect(fakeStorage.cleared, isTrue);
      expect(container.read(authProvider), AuthStatus.signedOut);
      expect(container.read(userProfileProvider), isNull);
    });
  });

  group('DeleteAccountDialog', () {
    testWidgets('shows warning and pops false on Cancel', (tester) async {
      bool? result;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await DeleteAccountDialog.show(context);
              },
              child: const Text('Open Dialog'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      expect(find.text('Delete Account?'), findsOneWidget);
      expect(
        find.textContaining('This action is permanent and cannot be undone'),
        findsOneWidget,
      );

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(result, isFalse);
      expect(find.text('Delete Account?'), findsNothing);
    });

    testWidgets('pops true on Delete Account button', (tester) async {
      bool? result;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await DeleteAccountDialog.show(context);
              },
              child: const Text('Open Dialog'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      final deleteBtn = find.widgetWithText(AppButton, 'Delete Account');
      expect(deleteBtn, findsOneWidget);
      await tester.tap(deleteBtn);
      await tester.pumpAndSettle();

      expect(result, isTrue);
      expect(find.text('Delete Account?'), findsNothing);
    });
  });

  group('ProfileScreen delete account button', () {
    testWidgets(
      'displays Delete account and shows confirmation dialog on tap',
      (tester) async {
        final fakeRepo = _FakeProfileRepo();
        final fakeStorage = _FakeSecureStorage();

        final container = ProviderContainer(
          overrides: [
            prefsStorageProvider.overrideWithValue(storage),
            secureStorageProvider.overrideWithValue(fakeStorage),
            profileRepositoryProvider.overrideWithValue(fakeRepo),
            schoolsProvider.overrideWith(
              (ref) => Future.value([defaultLeadCityUniversity]),
            ),
          ],
        );

        await container
            .read(userProfileProvider.notifier)
            .setProfile(
              const UserProfile(
                firstName: 'Jane',
                lastName: 'Doe',
                email: 'jane@example.com',
              ),
            );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.light(),
              home: const ProfileScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Find the Delete account button below Sign out
        final deleteBtn = find.text('Delete account');
        expect(deleteBtn, findsOneWidget);

        await tester.ensureVisible(deleteBtn);
        await tester.tap(deleteBtn);
        await tester.pumpAndSettle();

        expect(find.text('Delete Account?'), findsOneWidget);
      },
    );
  });

  group('SettingsScreen delete account button', () {
    testWidgets(
      'displays Delete account and shows confirmation dialog on tap',
      (tester) async {
        final fakeRepo = _FakeProfileRepo();
        final fakeStorage = _FakeSecureStorage();

        final container = ProviderContainer(
          overrides: [
            prefsStorageProvider.overrideWithValue(storage),
            secureStorageProvider.overrideWithValue(fakeStorage),
            profileRepositoryProvider.overrideWithValue(fakeRepo),
          ],
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.light(),
              home: const SettingsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Find the Delete account link under active sessions
        final deleteBtn = find.text('Delete account');
        expect(deleteBtn, findsOneWidget);

        await tester.ensureVisible(deleteBtn);
        await tester.tap(deleteBtn);
        await tester.pumpAndSettle();

        expect(find.text('Delete Account?'), findsOneWidget);
      },
    );
  });
}

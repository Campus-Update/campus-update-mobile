import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/storage_providers.dart';
import '../../auth/data/school_repository.dart';
import '../../auth/domain/institution.dart';
import '../domain/user_profile.dart';
import 'profile_repository.dart';

/// Manages whether the user has a pending profile to complete.
///
/// When true, the Home screen displays the profile completion banner.
/// When false, the Home screen displays the feed directly without the banner.
class PendingProfileNotifier extends Notifier<bool> {
  @override
  bool build() {
    try {
      return ref.watch(prefsStorageProvider).hasPendingProfile;
    } catch (_) {
      // In unit/widget tests where SharedPreferences may not be initialized.
      return true;
    }
  }

  void setHasPendingProfile(bool value) {
    state = value;
    try {
      ref.read(prefsStorageProvider).setHasPendingProfile(value);
    } catch (_) {}
  }

  void dismiss() => setHasPendingProfile(false);
  void complete() => setHasPendingProfile(false);
  void reset() => setHasPendingProfile(true);
}

final pendingProfileProvider = NotifierProvider<PendingProfileNotifier, bool>(
  PendingProfileNotifier.new,
);

/// Manages the authenticated user's profile and identity.
class UserProfileNotifier extends Notifier<UserProfile?> {
  @override
  UserProfile? build() {
    try {
      return ref.watch(prefsStorageProvider).getCurrentUserProfile();
    } catch (_) {
      return null;
    }
  }

  Future<void> setProfile(UserProfile profile) async {
    state = profile;
    try {
      await ref.read(prefsStorageProvider).saveUserProfile(profile);
      if (profile.email != null && profile.email!.isNotEmpty) {
        await ref.read(prefsStorageProvider).setCurrentUserEmail(profile.email);
      }
    } catch (_) {}
  }

  Future<void> updateProfile({
    String? firstName,
    String? lastName,
    String? matriculationOrStaffNumber,
    String? institutionId,
    String? facultyId,
    String? departmentId,
    String? programmeId,
    String? academicLevelId,
    String? institutionName,
    String? facultyName,
    String? departmentName,
    String? programmeName,
    String? academicLevelName,
    String? avatarPath,
    bool clearAvatar = false,
  }) async {
    final current = state ?? const UserProfile();
    final updated = current.copyWith(
      firstName: firstName ?? current.firstName,
      lastName: lastName ?? current.lastName,
      matriculationOrStaffNumber:
          matriculationOrStaffNumber ?? current.matriculationOrStaffNumber,
      institutionId: institutionId ?? current.institutionId,
      facultyId: facultyId ?? current.facultyId,
      departmentId: departmentId ?? current.departmentId,
      programmeId: programmeId ?? current.programmeId,
      academicLevelId: academicLevelId ?? current.academicLevelId,
      institutionName: institutionName ?? current.institutionName,
      facultyName: facultyName ?? current.facultyName,
      departmentName: departmentName ?? current.departmentName,
      programmeName: programmeName ?? current.programmeName,
      academicLevelName: academicLevelName ?? current.academicLevelName,
      avatarPath: clearAvatar ? null : (avatarPath ?? current.avatarPath),
      clearAvatar: clearAvatar,
    );
    await setProfile(updated);
  }

  /// Saves Edit profile to the API: the name and number with
  /// `PUT /auth/profile`, then the academic choice with
  /// `PUT /auth/academic-settings`. The phone keeps what the API returns.
  ///
  /// Throws [ApiException] when either call fails, leaving the stored
  /// profile as it was.
  Future<void> saveDetails({
    required String firstName,
    required String lastName,
    Institution? institution,
    Faculty? faculty,
    Department? department,
    Programme? programme,
    AcademicLevel? level,
  }) async {
    final current = state ?? const UserProfile();
    final repo = ref.read(profileRepositoryProvider);

    final afterDetails = await repo.updateDetails(
      firstName: firstName,
      lastName: lastName,
      matriculationOrStaffNumber: current.matriculationOrStaffNumber,
    );
    final chosen = current
        .mergedWith(afterDetails)
        .copyWith(
          institutionId: institution?.id,
          facultyId: faculty?.id,
          departmentId: department?.id,
          programmeId: programme?.id,
          academicLevelId: level?.id,
          institutionName: institution?.name,
          facultyName: faculty?.name,
          departmentName: department?.name,
          programmeName: programme?.name,
          academicLevelName: level?.name,
        );
    final saved = await repo.updateAcademicSettings(chosen);
    await setProfile(chosen.mergedWith(saved));
  }

  /// Saves the feed settings from Preferences and Settings with
  /// `PUT /auth/academic-settings`, sending the academic IDs unchanged
  /// alongside, since the endpoint replaces the whole set.
  ///
  /// Throws [ApiException] when the call fails.
  Future<void> saveFeedSettings({
    bool? allCampusFeed,
    bool? pushNotificationsEnabled,
  }) async {
    final current = state;
    if (current == null) return;
    final wanted = current.copyWith(
      allCampusFeed: allCampusFeed,
      pushNotificationsEnabled: pushNotificationsEnabled,
    );
    final saved = await ref
        .read(profileRepositoryProvider)
        .updateAcademicSettings(wanted);
    await setProfile(wanted.mergedWith(saved));
  }

  /// Uploads [path] as the profile photo and shows the server's copy.
  ///
  /// Throws [ApiException] when the upload fails, leaving the photo as it was.
  Future<void> uploadPhoto(String path) async {
    final saved = await ref.read(profileRepositoryProvider).uploadPhoto(path);
    final current = state ?? const UserProfile();
    // The server's photo replaces one an older build kept on the phone.
    await setProfile(current.mergedWith(saved).copyWith(clearAvatar: true));
  }

  /// Reads the profile from the API again. The photo link the API gives out
  /// expires after about 15 minutes, so the profile screens call this each
  /// time they open. Failures are ignored: the screen shows what it has.
  Future<void> refreshFromServer() async {
    final current = state;
    if (current == null) return;
    try {
      final server = await ref.read(profileRepositoryProvider).fetch();
      if (state?.email != current.email) return; // signed out meanwhile
      await setProfile(current.mergedWith(server));
    } catch (_) {}
  }

  Future<void> signIn({
    required String email,
    String? firstName,
    String? lastName,
  }) async {
    try {
      final prefs = ref.read(prefsStorageProvider);
      var profile = prefs.getUserProfile(email);
      if (profile != null) {
        if ((firstName != null && firstName.isNotEmpty) ||
            (lastName != null && lastName.isNotEmpty)) {
          profile = profile.copyWith(
            firstName: firstName ?? profile.firstName,
            lastName: lastName ?? profile.lastName,
          );
          await prefs.saveUserProfile(profile);
        }
      } else {
        profile = UserProfile(
          email: email,
          firstName: firstName,
          lastName: lastName,
        );
        await prefs.saveUserProfile(profile);
      }
      await prefs.setCurrentUserEmail(email);
      state = profile;
    } catch (_) {
      state = UserProfile(
        email: email,
        firstName: firstName,
        lastName: lastName,
      );
    }
  }

  Future<void> signOut() async {
    state = null;
    try {
      await ref.read(prefsStorageProvider).clearCurrentUser();
    } catch (_) {}
  }

  /// Wipes all cached profile data and settings for the active user upon
  /// account deletion.
  Future<void> deleteAccount() async {
    final currentEmail =
        state?.email ?? ref.read(prefsStorageProvider).currentUserEmail;
    state = null;
    if (currentEmail != null && currentEmail.isNotEmpty) {
      try {
        await ref.read(prefsStorageProvider).deleteUserData(currentEmail);
      } catch (_) {}
    } else {
      try {
        await ref.read(prefsStorageProvider).clearCurrentUser();
      } catch (_) {}
    }
  }
}

/// Feature flag controlling whether the Delete Account entry points are shown.
/// Enabled by default for App Store Guideline 5.1.1(v) compliance.
final deleteAccountEnabledProvider = Provider<bool>((ref) => true);

/// Watched by the profile screens so each visit fetches a fresh photo link.
final profileRefreshProvider = FutureProvider.autoDispose<void>(
  (ref) => ref.read(userProfileProvider.notifier).refreshFromServer(),
);

final userProfileProvider = NotifierProvider<UserProfileNotifier, UserProfile?>(
  UserProfileNotifier.new,
);

/// The names of the signed-in user's own school, faculty, department,
/// programme and level.
///
/// The profile carries only their IDs. `GET /schools` returns every school
/// with its whole tree, so this finds the user's school in it by
/// [UserProfile.institutionId] and walks down by the other IDs. Until the
/// schools have loaded, or for an ID it cannot find, a name already stored on
/// the profile stands in, and otherwise null.
class AcademicPlacement {
  const AcademicPlacement({
    this.institution,
    this.faculty,
    this.department,
    this.programme,
    this.level,
  });

  /// The names [profile] already carries, without looking anything up.
  factory AcademicPlacement.stored(UserProfile profile) => AcademicPlacement(
    institution: profile.institutionName,
    faculty: profile.facultyName,
    department: profile.departmentName,
    programme: profile.programmeName,
    level: profile.academicLevelName,
  );

  final String? institution;
  final String? faculty;
  final String? department;
  final String? programme;
  final String? level;
}

final academicPlacementProvider = Provider<AcademicPlacement>((ref) {
  final user = ref.watch(userProfileProvider);
  if (user == null) return const AcademicPlacement();

  final schools = ref.watch(schoolsProvider).value ?? const <Institution>[];
  final school = schools.where((s) => s.id == user.institutionId).firstOrNull;
  final faculty = school?.faculties
      .where((f) => f.id == user.facultyId)
      .firstOrNull;
  final department = faculty?.departments
      .where((d) => d.id == user.departmentId)
      .firstOrNull;
  final programme = department?.programmes
      .where((p) => p.id == user.programmeId)
      .firstOrNull;
  final level = programme?.levels
      .where((l) => l.id == user.academicLevelId)
      .firstOrNull;

  return AcademicPlacement(
    institution: school?.name ?? user.institutionName,
    faculty: faculty?.name ?? user.facultyName,
    department: department?.name ?? user.departmentName,
    programme: programme?.name ?? user.programmeName,
    level: level?.name ?? user.academicLevelName,
  );
});

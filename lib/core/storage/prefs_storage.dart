import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../features/profile/domain/user_preferences.dart';
import '../../features/profile/domain/user_profile.dart';

/// Non-sensitive local settings.
class PrefsStorage {
  const PrefsStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _onboardingSeen = 'onboarding_seen';
  static const _feedScope = 'feed_scope';
  static const _pushDeviceId = 'push_device_id';

  /// The id the API gave this phone's push registration, kept so signing out
  /// can remove it and the next account on the phone gets no stray alerts.
  String? get pushDeviceId => _prefs.getString(_pushDeviceId);
  Future<void> setPushDeviceId(String? id) async {
    if (id == null) {
      await _prefs.remove(_pushDeviceId);
    } else {
      await _prefs.setString(_pushDeviceId, id);
    }
  }

  bool get onboardingSeen => _prefs.getBool(_onboardingSeen) ?? false;
  Future<void> setOnboardingSeen(bool value) =>
      _prefs.setBool(_onboardingSeen, value);

  /// `personalised` or `allCampus` — the PRD's two feed modes.
  String get feedScope => _prefs.getString(_feedScope) ?? 'personalised';
  Future<void> setFeedScope(String value) =>
      _prefs.setString(_feedScope, value);

  static const _hasPendingProfile = 'has_pending_profile';

  /// Whether the user has a pending profile to complete. Defaults to true.
  bool get hasPendingProfile => _prefs.getBool(_hasPendingProfile) ?? true;
  Future<void> setHasPendingProfile(bool value) =>
      _prefs.setBool(_hasPendingProfile, value);

  static const _currentUserEmail = 'current_user_email';

  String? get currentUserEmail => _prefs.getString(_currentUserEmail);

  Future<void> setCurrentUserEmail(String? email) async {
    if (email == null || email.isEmpty) {
      await _prefs.remove(_currentUserEmail);
    } else {
      await _prefs.setString(_currentUserEmail, email.toLowerCase().trim());
    }
  }

  static String _profileKeyFor(String email) =>
      'user_profile_${email.toLowerCase().trim()}';

  UserProfile? getUserProfile(String email) {
    final raw = _prefs.getString(_profileKeyFor(email));
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return UserProfile.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    final email = profile.email?.toLowerCase().trim();
    if (email != null && email.isNotEmpty) {
      final jsonStr = jsonEncode(profile.toJson());
      await _prefs.setString(_profileKeyFor(email), jsonStr);
    }
  }

  UserProfile? getCurrentUserProfile() {
    final email = currentUserEmail;
    if (email == null || email.isEmpty) return null;
    return getUserProfile(email);
  }

  Future<void> clearCurrentUser() async {
    await _prefs.remove(_currentUserEmail);
  }

  /// Completely removes all stored user data for [email], including their
  /// cached profile and saved articles list.
  Future<void> deleteUserData(String email) async {
    final normalized = email.toLowerCase().trim();
    await _prefs.remove(_profileKeyFor(normalized));
    await _prefs.remove('saved_articles_$normalized');
    if (currentUserEmail?.toLowerCase().trim() == normalized) {
      await _prefs.remove(_currentUserEmail);
    }
  }

  /// Saved articles are kept per account, so two people signing in on one
  /// phone keep separate lists.
  String get _savedArticlesKey =>
      'saved_articles_${currentUserEmail ?? 'signed_out'}';

  /// Ids of the articles saved on this phone, most recently saved first. Only
  /// ids are kept: the articles themselves are read from the API.
  List<String> get savedArticleIds =>
      _prefs.getStringList(_savedArticlesKey) ?? const [];

  Future<void> setSavedArticleIds(List<String> ids) =>
      _prefs.setStringList(_savedArticlesKey, ids);

  static const _userPreferencesKey = 'user_preferences';

  UserPreferences getUserPreferences() {
    final raw = _prefs.getString(_userPreferencesKey);
    if (raw == null || raw.isEmpty) return const UserPreferences();
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return UserPreferences.fromJson(map);
    } catch (_) {
      return const UserPreferences();
    }
  }

  Future<void> saveUserPreferences(UserPreferences preferences) async {
    await _prefs.setString(
      _userPreferencesKey,
      jsonEncode(preferences.toJson()),
    );
  }
}

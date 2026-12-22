import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/models.dart';

/// Persistence helper backed by [SharedPreferences].
///
/// Stores non-sensitive client preferences and offline user data so the app
/// works smoothly without a live backend and remembers state across restarts.
class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  static const String _kThemeMode = 'festivo_theme_mode';
  static const String _kLocale = 'festivo_locale';
  static const String _kFavorites = 'festivo_favorites';
  static const String _kPlans = 'festivo_plans';
  static const String _kActivities = 'festivo_personal_activities';
  static const String _kReminderPrefs = 'festivo_reminder_prefs';
  static const String _kScheduledIds = 'festivo_scheduled_reminders';
  static const String _kProfile = 'festivo_profile';

  String get themeMode => _prefs.getString(_kThemeMode) ?? 'light';
  Future<void> setThemeMode(String mode) =>
      _prefs.setString(_kThemeMode, mode);

  String get localeCode => _prefs.getString(_kLocale) ?? 'en';
  Future<void> setLocaleCode(String code) => _prefs.setString(_kLocale, code);

  Set<String> getFavorites() =>
      (_prefs.getStringList(_kFavorites) ?? <String>[]).toSet();

  Future<void> setFavorites(Set<String> ids) =>
      _prefs.setStringList(_kFavorites, ids.toList()..sort());

  List<FestivalPlan> getPlans() {
    final String? raw = _prefs.getString(_kPlans);
    if (raw == null || raw.isEmpty) return <FestivalPlan>[];
    try {
      final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => FestivalPlan.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return <FestivalPlan>[];
    }
  }

  Future<void> savePlans(List<FestivalPlan> plans) => _prefs.setString(
        _kPlans,
        jsonEncode(plans.map((p) => p.toMap()).toList()),
      );

  List<PersonalActivity> getActivities() {
    final String? raw = _prefs.getString(_kActivities);
    if (raw == null || raw.isEmpty) return <PersonalActivity>[];
    try {
      final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => PersonalActivity.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return <PersonalActivity>[];
    }
  }

  Future<void> saveActivities(List<PersonalActivity> activities) =>
      _prefs.setString(
        _kActivities,
        jsonEncode(activities.map((a) => a.toMap()).toList()),
      );

  ReminderPreferences getReminderPreferences() {
    final String? raw = _prefs.getString(_kReminderPrefs);
    if (raw == null || raw.isEmpty) return const ReminderPreferences();
    try {
      return ReminderPreferences.fromMap(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      return const ReminderPreferences();
    }
  }

  Future<void> saveReminderPreferences(ReminderPreferences prefs) =>
      _prefs.setString(_kReminderPrefs, jsonEncode(prefs.toMap()));

  Set<String> getScheduledReminderKeys() =>
      (_prefs.getStringList(_kScheduledIds) ?? <String>[]).toSet();

  Future<void> saveScheduledReminderKeys(Set<String> keys) =>
      _prefs.setStringList(_kScheduledIds, keys.toList()..sort());

  /// Local (never synced) personal profile; empty until the user saves one.
  UserProfile getProfile() {
    final String? raw = _prefs.getString(_kProfile);
    if (raw == null || raw.isEmpty) return UserProfile.empty;
    try {
      return UserProfile.fromMap(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return UserProfile.empty;
    }
  }

  Future<void> saveProfile(UserProfile profile) =>
      _prefs.setString(_kProfile, jsonEncode(profile.toMap()));
}

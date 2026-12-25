import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/app_preferences.dart';
import '../../domain/repositories/preferences_repository.dart';

/// Implementasi preferensi lokal memakai SharedPreferences.
class PreferencesRepositoryImpl implements PreferencesRepository {
  const PreferencesRepositoryImpl();

  static const _bookmarksKey = 'bookmarked_announcement_ids';
  static const _readKey = 'read_announcement_ids';
  static const _darkModeKey = 'dark_mode_enabled';
  static const _notificationsKey = 'notifications_enabled';

  @override
  Future<AppPreferences> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppPreferences(
      bookmarkedIds: (prefs.getStringList(_bookmarksKey) ?? const <String>[])
          .toSet(),
      readIds: (prefs.getStringList(_readKey) ?? const <String>[]).toSet(),
      darkMode: prefs.getBool(_darkModeKey) ?? false,
      notificationsEnabled: prefs.getBool(_notificationsKey) ?? true,
    );
  }

  @override
  Future<void> save(AppPreferences preferences) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _bookmarksKey,
      preferences.bookmarkedIds.toList()..sort(),
    );
    await prefs.setStringList(_readKey, preferences.readIds.toList()..sort());
    await prefs.setBool(_darkModeKey, preferences.darkMode);
    await prefs.setBool(_notificationsKey, preferences.notificationsEnabled);
  }
}

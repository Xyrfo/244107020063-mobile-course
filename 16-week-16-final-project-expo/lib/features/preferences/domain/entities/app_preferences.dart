/// Preferensi lokal pengguna yang persisten di perangkat.
class AppPreferences {
  const AppPreferences({
    this.bookmarkedIds = const <String>{},
    this.readIds = const <String>{},
    this.darkMode = false,
    this.notificationsEnabled = true,
  });

  final Set<String> bookmarkedIds;
  final Set<String> readIds;
  final bool darkMode;
  final bool notificationsEnabled;

  bool isBookmarked(String id) => bookmarkedIds.contains(id);
  bool isRead(String id) => readIds.contains(id);

  AppPreferences copyWith({
    Set<String>? bookmarkedIds,
    Set<String>? readIds,
    bool? darkMode,
    bool? notificationsEnabled,
  }) {
    return AppPreferences(
      bookmarkedIds: bookmarkedIds ?? this.bookmarkedIds,
      readIds: readIds ?? this.readIds,
      darkMode: darkMode ?? this.darkMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }
}

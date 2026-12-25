import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:campus_notify/features/preferences/data/repositories/preferences_repository_impl.dart';
import 'package:campus_notify/features/preferences/domain/entities/app_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const repository = PreferencesRepositoryImpl();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('preferensi default aman saat belum ada data', () async {
    final prefs = await repository.load();
    expect(prefs.bookmarkedIds, isEmpty);
    expect(prefs.readIds, isEmpty);
    expect(prefs.darkMode, isFalse);
    expect(prefs.notificationsEnabled, isTrue);
  });

  test('save lalu load mengembalikan nilai yang sama', () async {
    const prefs = AppPreferences(
      bookmarkedIds: {'1', '3'},
      readIds: {'2'},
      darkMode: true,
      notificationsEnabled: false,
    );
    await repository.save(prefs);
    final loaded = await repository.load();
    expect(loaded.bookmarkedIds, {'1', '3'});
    expect(loaded.readIds, {'2'});
    expect(loaded.darkMode, isTrue);
    expect(loaded.notificationsEnabled, isFalse);
  });

  test('load membaca nilai yang sudah tersimpan', () async {
    SharedPreferences.setMockInitialValues({
      'bookmarked_announcement_ids': ['4'],
      'read_announcement_ids': ['1', '2'],
      'dark_mode_enabled': true,
      'notifications_enabled': false,
    });
    final loaded = await repository.load();
    expect(loaded.isBookmarked('4'), isTrue);
    expect(loaded.isRead('2'), isTrue);
    expect(loaded.isRead('3'), isFalse);
    expect(loaded.darkMode, isTrue);
    expect(loaded.notificationsEnabled, isFalse);
  });

  test('copyWith hanya mengubah field yang diberikan', () async {
    const initial = AppPreferences(
      bookmarkedIds: {'1'},
      readIds: {'2'},
      darkMode: false,
    );
    final updated = initial.copyWith(darkMode: true, bookmarkedIds: {'1', '5'});
    expect(updated.darkMode, isTrue);
    expect(updated.readIds, {'2'});
    expect(updated.notificationsEnabled, isTrue);
    expect(updated.isBookmarked('5'), isTrue);
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/preferences_repository_impl.dart';
import '../../domain/entities/app_preferences.dart';
import '../../domain/repositories/preferences_repository.dart';

final preferencesRepositoryProvider = Provider<PreferencesRepository>(
  (ref) => const PreferencesRepositoryImpl(),
);

final preferencesProvider =
    AsyncNotifierProvider<PreferencesNotifier, AppPreferences>(
      PreferencesNotifier.new,
    );

class PreferencesNotifier extends AsyncNotifier<AppPreferences> {
  PreferencesRepository get _repository =>
      ref.read(preferencesRepositoryProvider);

  @override
  Future<AppPreferences> build() => _repository.load();

  Future<void> toggleBookmark(String id) async {
    final current = state.asData?.value;
    if (current == null) return;
    final ids = {...current.bookmarkedIds};
    if (!ids.add(id)) ids.remove(id);
    await _update(current.copyWith(bookmarkedIds: ids));
  }

  Future<void> markRead(String id) async {
    final current = state.asData?.value;
    if (current == null || current.isRead(id)) return;
    await _update(current.copyWith(readIds: {...current.readIds, id}));
  }

  Future<void> setDarkMode(bool enabled) async {
    final current = state.asData?.value;
    if (current == null) return;
    await _update(current.copyWith(darkMode: enabled));
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    final current = state.asData?.value;
    if (current == null) return;
    await _update(current.copyWith(notificationsEnabled: enabled));
  }

  Future<void> _update(AppPreferences next) async {
    state = AsyncData(next);
    await _repository.save(next);
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routes.dart';
import '../../../preferences/domain/entities/app_preferences.dart';
import '../../../preferences/presentation/providers/preferences_providers.dart';
import '../../domain/entities/announcement.dart';
import '../providers/announcement_providers.dart';
import '../widgets/announcement_card.dart';

class SavedPage extends ConsumerWidget {
  const SavedPage({super.key});

  Future<void> _removeWithUndo(
    BuildContext context,
    WidgetRef ref,
    Announcement announcement,
  ) async {
    await ref
        .read(preferencesProvider.notifier)
        .toggleBookmark(announcement.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('"${announcement.title}" dihapus dari tersimpan.'),
          action: SnackBarAction(
            label: 'Urungkan',
            onPressed: () {
              if (context.mounted) {
                ref
                    .read(preferencesProvider.notifier)
                    .toggleBookmark(announcement.id);
              }
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final announcementsAsync = ref.watch(announcementsProvider);
    final preferences =
        ref.watch(preferencesProvider).asData?.value ?? const AppPreferences();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tersimpan'),
            Text(
              'Koleksi pengumuman pilihan Anda',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: announcementsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.cloud_off_rounded, size: 42, color: scheme.error),
                const SizedBox(height: 12),
                Text(
                  'Gagal memuat pengumuman tersimpan.',
                  style: theme.textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  '$error',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.tonalIcon(
                  onPressed: () => ref.invalidate(announcementsProvider),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        ),
        data: (announcements) {
          final saved = announcements
              .where((item) => preferences.isBookmarked(item.id))
              .toList(growable: false);
          return LayoutBuilder(
            builder: (context, constraints) {
              final horizontal = constraints.maxWidth > 760
                  ? (constraints.maxWidth - 720) / 2
                  : 20.0;
              if (saved.isEmpty) {
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(horizontal, 20, horizontal, 28),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          children: [
                            Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                color: scheme.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.bookmark_border_rounded,
                                size: 32,
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Belum ada pengumuman tersimpan.',
                              style: theme.textTheme.titleMedium,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Tap ikon bookmark pada pengumuman untuk '
                              'menyimpannya di halaman ini.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 18),
                            FilledButton.tonalIcon(
                              onPressed: () => context.go(AppRoutes.home),
                              icon: const Icon(Icons.explore_outlined),
                              label: const Text('Jelajahi pengumuman'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }
              return RefreshIndicator(
                onRefresh: () => ref.refresh(announcementsProvider.future),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 28),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${saved.length} pengumuman tersimpan',
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        Icon(
                          Icons.bookmarks_outlined,
                          color: scheme.onSurfaceVariant,
                          size: 20,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (final announcement in saved)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: AnnouncementCard(
                          key: ValueKey('saved-${announcement.id}'),
                          announcement: announcement,
                          isBookmarked: true,
                          isRead: preferences.isRead(announcement.id),
                          onToggleBookmark: () =>
                              _removeWithUndo(context, ref, announcement),
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

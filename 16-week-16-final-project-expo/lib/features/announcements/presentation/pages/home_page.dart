import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/format.dart';
import '../../../../core/routes.dart';
import '../../../preferences/domain/entities/app_preferences.dart';
import '../../../preferences/presentation/providers/preferences_providers.dart';
import '../../domain/entities/announcement.dart';
import '../../domain/usecases/filter_announcements.dart';
import '../providers/announcement_providers.dart';
import '../widgets/announcement_card.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _searchController = TextEditingController();
  String _query = '';
  AnnouncementCategory? _category;
  bool _onlyUnread = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref.invalidate(announcementsProvider);
    await ref.read(announcementsProvider.future);
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _category = null;
      _onlyUnread = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final announcementsAsync = ref.watch(announcementsProvider);
    final preferences =
        ref.watch(preferencesProvider).asData?.value ?? const AppPreferences();
    final announcements = announcementsAsync.asData?.value ?? const [];
    final unreadCount = announcements
        .where((item) => !preferences.isRead(item.id))
        .length;
    final hasActiveFilter =
        _query.trim().isNotEmpty || _category != null || _onlyUnread;
    final filtered = announcements.isEmpty
        ? const <Announcement>[]
        : filterAnnouncements(
            announcements,
            query: _query,
            category: _category,
            readIds: preferences.readIds,
            onlyUnread: _onlyUnread,
          );

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                Icons.campaign_rounded,
                size: 20,
                color: scheme.onPrimary,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Campus Notify',
              style: theme.textTheme.titleLarge?.copyWith(fontSize: 20),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => context.push(AppRoutes.chat),
            icon: const Icon(Icons.auto_awesome_outlined),
            tooltip: 'Asisten AI',
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontal = constraints.maxWidth > 760
                ? (constraints.maxWidth - 720) / 2
                : 20.0;
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(horizontal, 8, horizontal, 28),
              children: [
                _HeroPanel(
                  greeting: sapaanWaktu(DateTime.now().hour),
                  dateLabel: formatTanggal(DateTime.now()),
                  totalCount: announcements.length,
                  unreadCount: unreadCount,
                  savedCount: preferences.bookmarkedIds.length,
                  onOpenChat: () => context.push(AppRoutes.chat),
                ),
                const SizedBox(height: 22),
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onChanged: (value) => setState(() => _query = value),
                  onSubmitted: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  decoration: InputDecoration(
                    hintText: 'Cari pengumuman, kategori, atau topik...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Hapus pencarian',
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Semua'),
                      selected: _category == null,
                      onSelected: (_) => setState(() => _category = null),
                    ),
                    for (final category in AnnouncementCategory.values)
                      ChoiceChip(
                        label: Text(category.label),
                        selected: _category == category,
                        onSelected: (_) => setState(() => _category = category),
                      ),
                    FilterChip(
                      avatar: const Icon(
                        Icons.mark_email_unread_outlined,
                        size: 16,
                      ),
                      label: const Text('Belum dibaca'),
                      selected: _onlyUnread,
                      onSelected: (value) =>
                          setState(() => _onlyUnread = value),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        'Pengumuman terbaru',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    if (announcements.isNotEmpty)
                      Text(
                        hasActiveFilter
                            ? '${filtered.length} dari '
                                  '${announcements.length} pengumuman'
                            : '${announcements.length} pengumuman',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                announcementsAsync.when(
                  loading: () => const _LoadingList(),
                  error: (error, _) => _ErrorCard(
                    message: '$error',
                    onRetry: () => ref.invalidate(announcementsProvider),
                  ),
                  data: (items) {
                    if (items.isEmpty) {
                      return const _EmptyState(
                        icon: Icons.inbox_outlined,
                        title: 'Belum ada pengumuman.',
                        subtitle: 'Pengumuman kampus baru akan tampil di halaman ini.',
                      );
                    }
                    if (filtered.isEmpty) {
                      return _EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'Pengumuman tidak ditemukan.',
                        subtitle: 'Coba kata kunci lain atau reset filter yang aktif.',
                        action: OutlinedButton.icon(
                          onPressed: _resetFilters,
                          icon: const Icon(Icons.restart_alt_rounded),
                          label: const Text('Reset filter'),
                        ),
                      );
                    }
                    return Column(
                      children: [
                        for (final announcement in filtered)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: AnnouncementCard(
                              key: ValueKey('announcement-${announcement.id}'),
                              announcement: announcement,
                              isBookmarked: preferences.isBookmarked(
                                announcement.id,
                              ),
                              isRead: preferences.isRead(announcement.id),
                              onToggleBookmark: () => ref
                                  .read(preferencesProvider.notifier)
                                  .toggleBookmark(announcement.id),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({
    required this.greeting,
    required this.dateLabel,
    required this.totalCount,
    required this.unreadCount,
    required this.savedCount,
    required this.onOpenChat,
  });

  final String greeting;
  final String dateLabel;
  final int totalCount;
  final int unreadCount;
  final int savedCount;
  final VoidCallback onOpenChat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final background = isDark ? scheme.primaryContainer : scheme.primary;
    final foreground = isDark ? scheme.onPrimaryContainer : scheme.onPrimary;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [background, Color.lerp(background, Colors.black, 0.18)!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: background.withValues(alpha: 0.26),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dateLabel,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: foreground.withValues(alpha: 0.78),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$greeting, Mahasiswa!',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: foreground,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: foreground.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.school_rounded, color: foreground, size: 24),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Pantau informasi terbaru dan tanyakan apa saja kepada asisten kampus.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: foreground.withValues(alpha: 0.88),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _HeroStat(
                  label: 'Pengumuman',
                  value: totalCount == 0 ? '—' : '$totalCount',
                  foreground: foreground,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HeroStat(
                  label: 'Belum dibaca',
                  value: totalCount == 0 ? '—' : '$unreadCount',
                  foreground: foreground,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HeroStat(
                  label: 'Tersimpan',
                  value: '$savedCount',
                  foreground: foreground,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onOpenChat,
            style: FilledButton.styleFrom(
              backgroundColor: foreground,
              foregroundColor: background,
              minimumSize: const Size.fromHeight(46),
            ),
            icon: const Icon(Icons.auto_awesome_rounded, size: 18),
            label: const Text('Tanya Asisten AI'),
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.label,
    required this.value,
    required this.foreground,
  });

  final String label;
  final String value;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: foreground.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: foreground,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: foreground.withValues(alpha: 0.82),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingList extends StatelessWidget {
  const _LoadingList();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    return Semantics(
      label: 'Memuat pengumuman',
      child: Column(
        children: [
          for (var index = 0; index < 3; index++)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 86,
                      height: 22,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      height: 18,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 200,
                      height: 14,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: 140,
                      height: 12,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.cloud_off_rounded, size: 42, color: scheme.error),
            const SizedBox(height: 12),
            Text(
              'Belum bisa memuat pengumuman.',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 30, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

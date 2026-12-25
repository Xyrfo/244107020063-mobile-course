import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/format.dart';
import '../../../../core/routes.dart';
import '../../../preferences/domain/entities/app_preferences.dart';
import '../../../preferences/presentation/providers/preferences_providers.dart';
import '../../domain/entities/announcement.dart';
import '../providers/announcement_providers.dart';
import '../widgets/category_pill.dart';

class AnnouncementDetailPage extends ConsumerStatefulWidget {
  const AnnouncementDetailPage({required this.id, super.key});

  final String id;

  @override
  ConsumerState<AnnouncementDetailPage> createState() =>
      _AnnouncementDetailPageState();
}

class _AnnouncementDetailPageState
    extends ConsumerState<AnnouncementDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(preferencesProvider.notifier).markRead(widget.id);
    });
  }

  Future<void> _toggleBookmark(
    BuildContext context,
    Announcement announcement,
    bool wasSaved,
  ) async {
    await ref
        .read(preferencesProvider.notifier)
        .toggleBookmark(announcement.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            wasSaved
                ? 'Pengumuman dihapus dari tersimpan.'
                : 'Pengumuman disimpan ke tersimpan.',
          ),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final detailAsync = ref.watch(announcementDetailProvider(widget.id));
    final preferences =
        ref.watch(preferencesProvider).asData?.value ?? const AppPreferences();
    final allAnnouncements =
        ref.watch(announcementsProvider).asData?.value ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pengumuman')),
      body: detailAsync.when(
        loading: () => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 14),
              Text(
                'Memuat pengumuman...',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.cloud_off_rounded, size: 44, color: scheme.error),
                const SizedBox(height: 12),
                Text(
                  'Pengumuman tidak dapat dimuat.',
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
                  onPressed: () =>
                      ref.invalidate(announcementDetailProvider(widget.id)),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        ),
        data: (announcement) {
          final isSaved = preferences.isBookmarked(announcement.id);
          final isRead = preferences.isRead(announcement.id);
          final related =
              allAnnouncements
                  .where((item) => item.id != announcement.id)
                  .toList()
                ..sort((a, b) {
                  final aSame = a.category == announcement.category ? 0 : 1;
                  final bSame = b.category == announcement.category ? 0 : 1;
                  if (aSame != bSame) return aSame.compareTo(bSame);
                  return b.isPinned == a.isPinned ? 0 : (a.isPinned ? -1 : 1);
                });

          return LayoutBuilder(
            builder: (context, constraints) {
              final horizontal = constraints.maxWidth > 760
                  ? (constraints.maxWidth - 720) / 2
                  : 20.0;
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(horizontal, 8, horizontal, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CategoryPill(category: announcement.category),
                        if (announcement.isPinned) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.errorContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.push_pin_rounded,
                                  size: 13,
                                  color: scheme.onErrorContainer,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Penting',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: scheme.onErrorContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const Spacer(),
                        IconButton.filledTonal(
                          onPressed: () =>
                              _toggleBookmark(context, announcement, isSaved),
                          tooltip: isSaved
                              ? 'Hapus dari tersimpan'
                              : 'Simpan pengumuman',
                          icon: Icon(
                            isSaved
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      announcement.title,
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        _MetaItem(
                          icon: Icons.calendar_today_outlined,
                          label: formatTanggal(announcement.publishedAt),
                        ),
                        _MetaItem(
                          icon: Icons.schedule_rounded,
                          label: '${announcement.readMinutes} menit baca',
                        ),
                        _MetaItem(
                          icon: isRead
                              ? Icons.check_circle_rounded
                              : Icons.mark_email_unread_outlined,
                          label: isRead ? 'Sudah dibaca' : 'Belum dibaca',
                          color: isRead ? scheme.primary : null,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              announcement.body,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontSize: 16,
                                height: 1.7,
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Divider(),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Icon(
                                  Icons.verified_rounded,
                                  size: 20,
                                  color: scheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Pengumuman resmi kampus',
                                    style: theme.textTheme.labelLarge,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (related.isNotEmpty) ...[
                      const SizedBox(height: 26),
                      Text(
                        'Pengumuman lainnya',
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      for (final item in related.take(3))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _RelatedCard(
                            announcement: item,
                            onTap: () => context.push(
                              AppRoutes.announcementDetail(item.id),
                            ),
                          ),
                        ),
                    ],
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

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = color ?? scheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: foreground),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: foreground, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _RelatedCard extends StatelessWidget {
  const _RelatedCard({required this.announcement, required this.onTap});

  final Announcement announcement;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = CategoryStyle.of(announcement.category, theme.colorScheme);
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: style.background,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(style.icon, size: 21, color: style.foreground),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      announcement.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${announcement.category.label} · '
                      '${formatTanggal(announcement.publishedAt)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

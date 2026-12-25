import '../entities/announcement.dart';

/// Filter murni daftar pengumuman: pencarian teks, kategori, dan status baca.
/// Dipisah dari UI agar mudah diuji tanpa widget.
List<Announcement> filterAnnouncements(
  List<Announcement> items, {
  String query = '',
  AnnouncementCategory? category,
  Set<String> readIds = const <String>{},
  bool onlyUnread = false,
}) {
  final keyword = query.trim().toLowerCase();
  final filtered = items.where((item) {
    if (category != null && item.category != category) return false;
    if (onlyUnread && readIds.contains(item.id)) return false;
    if (keyword.isEmpty) return true;
    return item.title.toLowerCase().contains(keyword) ||
        item.body.toLowerCase().contains(keyword) ||
        item.category.label.toLowerCase().contains(keyword);
  }).toList();

  filtered.sort((a, b) {
    if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
    final aDate = a.publishedAt;
    final bDate = b.publishedAt;
    if (aDate == null && bDate == null) return 0;
    if (aDate == null) return 1;
    if (bDate == null) return -1;
    return bDate.compareTo(aDate);
  });
  return List.unmodifiable(filtered);
}

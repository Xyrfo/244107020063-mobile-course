/// Kategori pengumuman kampus yang dipakai untuk filter dan label UI.
enum AnnouncementCategory { akademik, sistem, kegiatan, umum }

extension AnnouncementCategoryX on AnnouncementCategory {
  String get label => switch (this) {
    AnnouncementCategory.akademik => 'Akademik',
    AnnouncementCategory.sistem => 'Sistem',
    AnnouncementCategory.kegiatan => 'Kegiatan',
    AnnouncementCategory.umum => 'Umum',
  };

  static AnnouncementCategory fromName(String? value) {
    return AnnouncementCategory.values.firstWhere(
      (category) => category.name == value,
      orElse: () => AnnouncementCategory.umum,
    );
  }
}

/// Entity pengumuman murni Dart.
class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    this.category = AnnouncementCategory.umum,
    this.publishedAt,
    this.isPinned = false,
    this.readMinutes = 2,
  });

  final String id;
  final String title;
  final String body;
  final AnnouncementCategory category;
  final DateTime? publishedAt;
  final bool isPinned;
  final int readMinutes;
}

import 'package:flutter_test/flutter_test.dart';

import 'package:campus_notify/features/announcements/domain/entities/announcement.dart';
import 'package:campus_notify/features/announcements/domain/usecases/filter_announcements.dart';

void main() {
  final items = [
    Announcement(
      id: '1',
      title: 'Jadwal kuliah semester ini',
      body: 'Perkuliahan berjalan sesuai jadwal.',
      category: AnnouncementCategory.akademik,
      publishedAt: DateTime(2026, 12, 20),
      isPinned: true,
    ),
    Announcement(
      id: '2',
      title: 'Pemeliharaan sistem akademik',
      body: 'Layanan dipelihara malam ini.',
      category: AnnouncementCategory.sistem,
      publishedAt: DateTime(2026, 12, 25),
    ),
    Announcement(
      id: '3',
      title: 'Seminar karier',
      body: 'Seminar diadakan Sabtu pagi.',
      category: AnnouncementCategory.kegiatan,
      publishedAt: DateTime(2026, 12, 22),
    ),
  ];

  test('mengutamakan pengumuman penting lalu tanggal terbaru', () {
    final result = filterAnnouncements(items);
    expect(result.map((item) => item.id).toList(), ['1', '2', '3']);
  });

  test('pencarian mencocokkan judul, isi, dan kategori', () {
    expect(
      filterAnnouncements(items, query: 'seminar').map((item) => item.id),
      ['3'],
    );
    expect(
      filterAnnouncements(items, query: 'dipelihara').map((item) => item.id),
      ['2'],
    );
    expect(
      filterAnnouncements(items, query: 'akademik').map((item) => item.id),
      ['1', '2'],
    );
  });

  test('filter kategori menyaring dan mempertahankan urutan prioritas', () {
    final result = filterAnnouncements(
      items,
      category: AnnouncementCategory.akademik,
    );
    expect(result.map((item) => item.id).toList(), ['1']);
  });

  test('filter belum dibaca mengabaikan id yang sudah dibaca', () {
    final result = filterAnnouncements(
      items,
      readIds: const {'2'},
      onlyUnread: true,
    );
    expect(result.map((item) => item.id).toList(), ['1', '3']);
  });
}

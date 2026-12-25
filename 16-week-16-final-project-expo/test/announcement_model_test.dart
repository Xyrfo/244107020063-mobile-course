import 'package:flutter_test/flutter_test.dart';

import 'package:campus_notify/features/announcements/data/models/announcement_model.dart';
import 'package:campus_notify/features/announcements/domain/entities/announcement.dart';

void main() {
  test('fromJson memetakan semua field pengumuman', () {
    final model = AnnouncementModel.fromJson({
      'id': 7,
      'title': 'Pengisian KRS',
      'body': 'Dibuka awal Januari.',
      'category': 'akademik',
      'publishedAt': '2026-12-22T10:15:00',
      'isPinned': true,
      'readMinutes': 3,
    });
    expect(model.id, '7');
    expect(model.category, AnnouncementCategory.akademik);
    expect(model.publishedAt, DateTime(2026, 12, 22, 10, 15));
    expect(model.isPinned, isTrue);
    expect(model.readMinutes, 3);
  });

  test('fromJson memakai default aman untuk field yang hilang', () {
    final model = AnnouncementModel.fromJson({
      'id': '9',
      'title': 'Pengumuman',
      'body': 'Isi',
      'category': 'tidak-dikenal',
    });
    expect(model.category, AnnouncementCategory.umum);
    expect(model.publishedAt, isNull);
    expect(model.isPinned, isFalse);
    expect(model.readMinutes, 2);
  });
}

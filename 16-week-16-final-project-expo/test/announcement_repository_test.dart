import 'package:flutter_test/flutter_test.dart';

import 'package:campus_notify/core/failures.dart';
import 'package:campus_notify/features/announcements/data/repositories/announcement_repository_impl.dart';

void main() {
  final repository = AnnouncementRepositoryImpl();

  test('fetchAnnouncements mengembalikan daftar pengumuman', () async {
    final result = await repository.fetchAnnouncements();
    expect(result.failure, isNull);
    expect(result.announcements, isNotEmpty);
    expect(result.announcements.first.id, '1');
  });

  test('fetchAnnouncement menemukan id yang tersedia', () async {
    final result = await repository.fetchAnnouncement('1');
    expect(result.failure, isNull);
    expect(result.announcement, isNotNull);
    expect(result.announcement!.id, '1');
  });

  test('fetchAnnouncement id tidak dikenal mengembalikan failure', () async {
    final result = await repository.fetchAnnouncement('999');
    expect(result.announcement, isNull);
    expect(result.failure, isA<AnnouncementFailure>());
  });
}

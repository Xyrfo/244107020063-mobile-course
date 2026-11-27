import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week7_campus_notify/core/failures.dart';
import 'package:week7_campus_notify/features/announcements/domain/entities/announcement.dart';
import 'package:week7_campus_notify/features/announcements/domain/usecases/get_announcements.dart';
import 'package:week7_campus_notify/features/announcements/presentation/pages/home_page.dart';
import 'package:week7_campus_notify/features/announcements/presentation/providers/announcement_providers.dart';

import 'fakes/fake_announcement_repository.dart';

Widget buildHomePage(FakeAnnouncementRepository repository) {
  return ProviderScope(
    overrides: [
      getAnnouncementsProvider.overrideWithValue(GetAnnouncements(repository)),
    ],
    child: const MaterialApp(home: HomePage()),
  );
}

void main() {
  testWidgets('menampilkan daftar pengumuman', (tester) async {
    await tester.pumpWidget(
      buildHomePage(
        const FakeAnnouncementRepository(
          items: [
            Announcement(
              id: '1',
              title: 'Jadwal Week 12',
              body: 'Belajar test.',
            ),
            Announcement(
              id: '2',
              title: 'Libur kampus',
              body: 'Tidak ada kelas.',
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Jadwal Week 12'), findsOneWidget);
    expect(find.text('Libur kampus'), findsOneWidget);
  });

  testWidgets('menampilkan empty state ketika tidak ada pengumuman', (
    tester,
  ) async {
    await tester.pumpWidget(buildHomePage(const FakeAnnouncementRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada pengumuman.'), findsOneWidget);
  });

  testWidgets('menampilkan error dan tombol coba lagi', (tester) async {
    await tester.pumpWidget(
      buildHomePage(
        const FakeAnnouncementRepository(
          failure: AnnouncementFailure('Gagal memuat data.'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Gagal memuat'), findsWidgets);
    expect(find.text('Coba lagi'), findsOneWidget);
  });
}

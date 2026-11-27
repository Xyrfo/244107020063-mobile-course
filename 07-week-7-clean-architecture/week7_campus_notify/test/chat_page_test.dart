import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week7_campus_notify/core/failures.dart';
import 'package:week7_campus_notify/features/ai_chat/domain/repositories/ai_repository.dart';
import 'package:week7_campus_notify/features/ai_chat/presentation/pages/chat_page.dart';
import 'package:week7_campus_notify/features/ai_chat/presentation/providers/ai_providers.dart';
import 'package:week7_campus_notify/features/announcements/domain/entities/announcement.dart';
import 'package:week7_campus_notify/features/announcements/domain/repositories/announcement_repository.dart';
import 'package:week7_campus_notify/features/announcements/domain/usecases/get_announcements.dart';
import 'package:week7_campus_notify/features/announcements/presentation/providers/announcement_providers.dart';

class FakeAiRepository implements AiRepository {
  FakeAiRepository({this.failure, this.reply = 'Jawaban uji.'});

  final Failure? failure;
  final String reply;

  @override
  Future<({String? reply, Failure? failure})> ask({
    required String prompt,
    required String systemPrompt,
    required List<String> context,
  }) async {
    if (failure != null) return (reply: null, failure: failure);
    return (reply: reply, failure: null);
  }
}

class FakeAnnouncementRepository implements AnnouncementRepository {
  const FakeAnnouncementRepository(this.items);

  final List<Announcement> items;

  @override
  Future<({List<Announcement> announcements, Failure? failure})>
  fetchAnnouncements() async => (announcements: items, failure: null);

  @override
  Future<({Announcement? announcement, Failure? failure})> fetchAnnouncement(
    String id,
  ) async {
    final match = items.where((item) => item.id == id).toList();
    if (match.isEmpty) {
      return (
        announcement: null,
        failure: const AnnouncementFailure('Tidak ditemukan.'),
      );
    }
    return (announcement: match.first, failure: null);
  }
}

Widget buildChatApp(AiRepository repository) {
  return ProviderScope(
    overrides: [
      aiRepositoryProvider.overrideWithValue(repository),
      getAnnouncementsProvider.overrideWithValue(
        GetAnnouncements(
          const FakeAnnouncementRepository([
            Announcement(id: '1', title: 'Jadwal', body: 'Praktikum Week 10.'),
          ]),
        ),
      ),
    ],
    child: const MaterialApp(home: ChatPage()),
  );
}

void main() {
  testWidgets('empty state ditampilkan sebelum percakapan', (tester) async {
    await tester.pumpWidget(buildChatApp(FakeAiRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada percakapan.'), findsOneWidget);
  });

  testWidgets('pesan terkirim dan jawaban AI tampil', (tester) async {
    await tester.pumpWidget(buildChatApp(FakeAiRepository()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Apa jadwal?');
    await tester.pump();
    await tester.tap(find.byTooltip('Kirim'));
    await tester.pumpAndSettle();

    expect(find.text('Apa jadwal?'), findsOneWidget);
    expect(find.text('Jawaban uji.'), findsOneWidget);
    expect(find.text('Belum ada percakapan.'), findsNothing);
  });

  testWidgets('error AI menampilkan pesan dan tombol coba lagi', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildChatApp(
        FakeAiRepository(failure: const AiFailure('Layanan AI sibuk.')),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'jadwal?');
    await tester.pump();
    await tester.tap(find.byTooltip('Kirim'));
    await tester.pumpAndSettle();

    expect(find.text('Layanan AI sibuk.'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
  });
}

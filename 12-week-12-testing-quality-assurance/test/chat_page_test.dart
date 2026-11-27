import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week7_campus_notify/core/failures.dart';
import 'package:week7_campus_notify/features/ai_chat/presentation/pages/chat_page.dart';
import 'package:week7_campus_notify/features/ai_chat/presentation/providers/ai_providers.dart';
import 'package:week7_campus_notify/features/announcements/domain/usecases/get_announcements.dart';
import 'package:week7_campus_notify/features/announcements/presentation/providers/announcement_providers.dart';

import 'fakes/fake_ai_repository.dart';
import 'fakes/fake_announcement_repository.dart';

Widget buildChatPage(FakeAiRepository aiRepository) {
  return ProviderScope(
    overrides: [
      aiRepositoryProvider.overrideWithValue(aiRepository),
      getAnnouncementsProvider.overrideWithValue(
        GetAnnouncements(const FakeAnnouncementRepository()),
      ),
    ],
    child: const MaterialApp(home: ChatPage()),
  );
}

void main() {
  testWidgets('empty state muncul sebelum percakapan', (tester) async {
    await tester.pumpWidget(buildChatPage(FakeAiRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada percakapan.'), findsOneWidget);
  });

  testWidgets('input sensitif ditolak dan pesan kesalahan tampil', (
    tester,
  ) async {
    await tester.pumpWidget(buildChatPage(FakeAiRepository()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'NIK 1234567890123456');
    await tester.pump();
    await tester.tap(find.byTooltip('Kirim'));
    await tester.pumpAndSettle();

    expect(find.textContaining('data sensitif'), findsOneWidget);
  });

  testWidgets('pertanyaan valid menghasilkan balasan AI', (tester) async {
    await tester.pumpWidget(buildChatPage(FakeAiRepository()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'jadwal?');
    await tester.pump();
    await tester.tap(find.byTooltip('Kirim'));
    await tester.pumpAndSettle();

    expect(find.text('Jawaban uji.'), findsOneWidget);
  });

  testWidgets('kegagalan AI menampilkan pesan dan tombol coba lagi', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildChatPage(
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

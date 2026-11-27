import 'package:flutter_test/flutter_test.dart';
import 'package:week7_campus_notify/core/failures.dart';
import 'package:week7_campus_notify/features/ai_chat/domain/usecases/send_chat_message.dart';

import 'fakes/fake_ai_repository.dart';

void main() {
  group('SendChatMessage', () {
    test('meneruskan prompt yang sudah di-trim ke repository', () async {
      final repository = FakeAiRepository();

      final result = await SendChatMessage(repository)(
        '  jadwal kuliah?  ',
        const ['Pengumuman: Jadwal'],
      );

      expect(result.failure, isNull);
      expect(result.reply, 'Jawaban uji.');
      expect(repository.lastPrompt, 'jadwal kuliah?');
      expect(repository.lastContext, ['Pengumuman: Jadwal']);
    });

    test('menolak query kosong tanpa memanggil repository', () async {
      final repository = FakeAiRepository();

      final result = await SendChatMessage(repository)('   ', const []);

      expect(result.failure, isA<AiFailure>());
      expect(repository.lastPrompt, isNull);
    });

    test('menolak data sensitif tanpa memanggil repository', () async {
      final repository = FakeAiRepository();

      final result = await SendChatMessage(repository)(
        'NIK saya 1234567890123456',
        const [],
      );

      expect(result.failure, isA<AiFailure>());
      expect(repository.lastPrompt, isNull);
    });

    test('meneruskan failure repository', () async {
      final repository = FakeAiRepository(
        failure: const AiFailure('Layanan AI sibuk.'),
      );

      final result = await SendChatMessage(repository)('jadwal?', const []);

      expect(result.reply, isNull);
      expect(result.failure, isA<AiFailure>());
      expect(result.failure!.message, 'Layanan AI sibuk.');
    });

    test('membatasi konteks publik maksimal tiga item', () async {
      final repository = FakeAiRepository();

      await SendChatMessage(repository)('pengumuman?', const [
        'satu',
        'dua',
        'tiga',
        'empat',
      ]);

      expect(repository.lastContext, ['satu', 'dua', 'tiga']);
    });
  });
}

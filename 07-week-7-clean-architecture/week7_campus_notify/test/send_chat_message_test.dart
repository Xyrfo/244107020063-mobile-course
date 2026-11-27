import 'package:flutter_test/flutter_test.dart';
import 'package:week7_campus_notify/core/failures.dart';
import 'package:week7_campus_notify/features/ai_chat/domain/repositories/ai_repository.dart';
import 'package:week7_campus_notify/features/ai_chat/domain/usecases/send_chat_message.dart';

class FakeAiRepository implements AiRepository {
  FakeAiRepository({this.failure, this.reply = 'Jawaban uji.'});

  final Failure? failure;
  final String reply;

  String? lastPrompt;
  List<String>? lastContext;

  @override
  Future<({String? reply, Failure? failure})> ask({
    required String prompt,
    required String systemPrompt,
    required List<String> context,
  }) async {
    lastPrompt = prompt;
    lastContext = context;
    if (failure != null) return (reply: null, failure: failure);
    return (reply: reply, failure: null);
  }
}

void main() {
  test('prompt sukses diteruskan ke repository', () async {
    final repository = FakeAiRepository();
    final useCase = SendChatMessage(repository);

    final result = await useCase('  jadwal kuliah?  ', ['Pengumuman: Jadwal']);

    expect(result.failure, isNull);
    expect(result.reply, 'Jawaban uji.');
    expect(repository.lastPrompt, 'jadwal kuliah?');
    expect(repository.lastContext, ['Pengumuman: Jadwal']);
  });

  test('failure repository diteruskan', () async {
    final useCase = SendChatMessage(
      FakeAiRepository(failure: const AiFailure('Layanan AI sibuk.')),
    );

    final result = await useCase('jadwal?', const []);

    expect(result.reply, isNull);
    expect(result.failure, isA<AiFailure>());
    expect(result.failure!.message, 'Layanan AI sibuk.');
  });

  test('input sensitif ditolak tanpa memanggil AI', () async {
    final repository = FakeAiRepository();
    final useCase = SendChatMessage(repository);

    final result = await useCase('NIK saya 1234567890123456', const []);

    expect(result.failure, isA<AiFailure>());
    expect(repository.lastPrompt, isNull);
  });

  test('query kosong ditolak', () async {
    final repository = FakeAiRepository();
    final result = await SendChatMessage(repository)('   ', const []);

    expect(result.failure, isA<AiFailure>());
    expect(repository.lastPrompt, isNull);
  });

  test('konteks publik dibatasi tiga item', () async {
    final repository = FakeAiRepository();
    await SendChatMessage(repository)('pengumuman?', [
      'satu',
      'dua',
      'tiga',
      'empat',
    ]);

    expect(repository.lastContext, ['satu', 'dua', 'tiga']);
  });
}

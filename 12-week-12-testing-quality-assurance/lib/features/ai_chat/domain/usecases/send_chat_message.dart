import '../../../../core/failures.dart';
import '../repositories/ai_repository.dart';

class SendChatMessage {
  const SendChatMessage(this._repository);

  final AiRepository _repository;

  static const systemPrompt =
      'Kamu asisten kampus yang ramah. Jawab dalam Bahasa Indonesia, maksimal '
      'dua kalimat. Gunakan hanya konteks pengumuman publik yang diberikan. '
      'Jangan meminta atau mengulang NIK, nomor telepon, alamat, email, '
      'atau token.';

  static final RegExp _sensitivePattern = RegExp(
    r'(\b\d{16}\b)|(\+?\d[\d\s-]{7,}\d)|([\w.+-]+@[\w.-]+\.\w+)',
  );

  Future<({String? reply, Failure? failure})> call(
    String input,
    List<String> publicContext,
  ) async {
    final prompt = input.trim();
    if (prompt.isEmpty) {
      return (
        reply: null,
        failure: const AiFailure('Pertanyaan tidak boleh kosong.'),
      );
    }
    if (_sensitivePattern.hasMatch(prompt)) {
      return (
        reply: null,
        failure: const AiFailure(
          'Pertanyaan mengandung data sensitif. Gunakan informasi publik '
          'atau ID internal tanpa data pribadi.',
        ),
      );
    }

    final safeContext = publicContext
        .take(3)
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty && !_sensitivePattern.hasMatch(item))
        .toList(growable: false);

    return _repository.ask(
      prompt: prompt,
      systemPrompt: systemPrompt,
      context: safeContext,
    );
  }
}

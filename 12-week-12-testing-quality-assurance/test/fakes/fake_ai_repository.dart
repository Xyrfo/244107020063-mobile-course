import 'package:week7_campus_notify/core/failures.dart';
import 'package:week7_campus_notify/features/ai_chat/domain/repositories/ai_repository.dart';

class FakeAiRepository implements AiRepository {
  FakeAiRepository({this.reply = 'Jawaban uji.', this.failure});

  final String reply;
  final Failure? failure;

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

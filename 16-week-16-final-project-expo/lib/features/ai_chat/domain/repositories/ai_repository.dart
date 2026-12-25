import '../../../../core/failures.dart';

abstract class AiRepository {
  Future<({String? reply, Failure? failure})> ask({
    required String prompt,
    required String systemPrompt,
    required List<String> context,
  });
}

import '../../../../core/failures.dart';
import '../../domain/repositories/ai_repository.dart';
import '../datasources/gemini_api_client.dart';

class AiRepositoryImpl implements AiRepository {
  const AiRepositoryImpl(this._client);

  final GeminiApiClient _client;

  @override
  Future<({String? reply, Failure? failure})> ask({
    required String prompt,
    required String systemPrompt,
    required List<String> context,
  }) async {
    try {
      final reply = await _client.ask(
        prompt: prompt,
        systemPrompt: systemPrompt,
        context: context,
      );
      return (reply: reply, failure: null);
    } on AiFailure catch (error) {
      return (reply: null, failure: error);
    } catch (_) {
      return (
        reply: null,
        failure: const AiFailure(
          'Layanan AI tidak tersedia. Periksa koneksi atau API key.',
        ),
      );
    }
  }
}

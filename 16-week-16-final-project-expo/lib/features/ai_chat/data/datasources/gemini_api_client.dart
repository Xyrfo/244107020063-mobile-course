import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/failures.dart';
import '../datasources/api_key_store.dart';

class GeminiApiClient {
  GeminiApiClient(this._dio, this._keyStore);

  static const _endpoint =
      'https://generativelanguage.googleapis.com/v1beta/models/'
      'gemini-3.5-flash-lite:generateContent';

  final Dio _dio;
  final ApiKeyStore _keyStore;

  Future<String> ask({
    required String prompt,
    required String systemPrompt,
    required List<String> context,
  }) async {
    final apiKey = await _keyStore.read();
    if (apiKey == null || apiKey.isEmpty) {
      throw const AiFailure(
        'API key belum diatur. Buka tombol kunci di halaman asisten.',
      );
    }

    final parts = <Map<String, dynamic>>[];
    if (context.isNotEmpty) {
      parts.add({'text': 'Konteks pengumuman publik: ${context.join('\n- ')}'});
    }
    parts.add({'text': prompt});

    final response = await _dio.post<String>(
      _endpoint,
      options: Options(
        headers: {'x-goog-api-key': apiKey, 'Content-Type': 'application/json'},
      ),
      data: jsonEncode({
        'systemInstruction': {
          'parts': [
            {'text': systemPrompt},
          ],
        },
        'contents': [
          {'role': 'user', 'parts': parts},
        ],
        'generationConfig': {'maxOutputTokens': 256},
      }),
    );

    final data = jsonDecode(response.data ?? '{}') as Map<String, dynamic>;
    final text =
        data['candidates']?.first?['content']?['parts']?.first?['text']
            as String?;
    if (text == null || text.trim().isEmpty) {
      throw const AiFailure('AI tidak mengembalikan jawaban.');
    }
    return text.trim();
  }
}

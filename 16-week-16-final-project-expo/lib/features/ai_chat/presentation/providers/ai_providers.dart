import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../infrastructure/http_client.dart';
import '../../../announcements/presentation/providers/announcement_providers.dart';
import '../../data/datasources/api_key_store.dart';
import '../../data/datasources/gemini_api_client.dart';
import '../../data/repositories/ai_repository_impl.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/ai_repository.dart';
import '../../domain/usecases/send_chat_message.dart';

final apiKeyStoreProvider = Provider<ApiKeyStore>((ref) => ApiKeyStore());

final geminiApiClientProvider = Provider<GeminiApiClient>(
  (ref) =>
      GeminiApiClient(createGeminiHttpClient(), ref.watch(apiKeyStoreProvider)),
);

final aiRepositoryProvider = Provider<AiRepository>(
  (ref) => AiRepositoryImpl(ref.watch(geminiApiClientProvider)),
);

final sendChatMessageProvider = Provider<SendChatMessage>(
  (ref) => SendChatMessage(ref.watch(aiRepositoryProvider)),
);

class ChatState {
  const ChatState({
    this.messages = const <ChatMessage>[],
    this.loading = false,
    this.error,
    this.query = '',
  });

  final List<ChatMessage> messages;
  final bool loading;
  final String? error;
  final String query;

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? loading,
    String? error,
    bool clearError = false,
    String? query,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      loading: loading ?? this.loading,
      error: clearError ? null : error ?? this.error,
      query: query ?? this.query,
    );
  }
}

class ChatNotifier extends Notifier<ChatState> {
  static const _maxMessages = 20;

  final _responseCache = <String, String>{};

  @override
  ChatState build() => const ChatState();

  Future<void> send(String input) async {
    final text = input.trim();
    if (text.isEmpty || state.loading) return;

    final userMessage = ChatMessage(
      role: ChatRole.user,
      text: text,
      createdAt: DateTime.now(),
    );
    final messages = <ChatMessage>[...state.messages, userMessage];

    final cached = _responseCache[text];
    if (cached != null) {
      state = state.copyWith(
        messages: [
          ...messages,
          ChatMessage(
            role: ChatRole.assistant,
            text: cached,
            createdAt: DateTime.now(),
          ),
        ],
        query: text,
        clearError: true,
      );
      return;
    }

    if (messages.length >= _maxMessages) {
      state = state.copyWith(
        messages: messages,
        error: 'Batas $_maxMessages pesan tercapai. Mulai percakapan baru.',
      );
      return;
    }

    state = state.copyWith(
      messages: messages,
      loading: true,
      query: text,
      clearError: true,
    );

    final context = await _publicContext();
    final result = await ref.read(sendChatMessageProvider).call(text, context);

    if (result.failure != null) {
      state = state.copyWith(loading: false, error: result.failure!.message);
      return;
    }

    final reply = result.reply!;
    _responseCache[text] = reply;
    state = state.copyWith(
      loading: false,
      messages: [
        ...state.messages,
        ChatMessage(
          role: ChatRole.assistant,
          text: reply,
          createdAt: DateTime.now(),
        ),
      ],
    );
  }

  Future<void> retry() async {
    final query = state.query;
    if (query.isEmpty || state.loading) return;
    final messages = state.messages
        .where(
          (message) =>
              !(message.role == ChatRole.user && message.text == query),
        )
        .toList();
    state = state.copyWith(messages: messages, clearError: true);
    await send(query);
  }

  void clear() => state = const ChatState();

  Future<List<String>> _publicContext() async {
    final result = await ref.read(getAnnouncementsProvider).call();
    if (result.failure != null) return const <String>[];
    return result.announcements
        .map((announcement) => '${announcement.title}: ${announcement.body}')
        .toList(growable: false);
  }
}

final chatProvider = NotifierProvider<ChatNotifier, ChatState>(
  ChatNotifier.new,
);

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/models/paginated.dart';
import '../../core/network/api_client.dart';
import '../../core/providers.dart';
import 'chat_model.dart';

class ChatRepository {
  ChatRepository(this._api);
  final ApiClient _api;

  Future<Chat> startOrGet(int masterId) async {
    final res = await _api.post('/chats', body: {'masterId': masterId});
    return Chat.fromJson(unwrap(res));
  }

  Future<Paginated<Chat>> myChats({int page = 1, int limit = 20}) async {
    final res = await _api.get(
      '/chats/my',
      query: {'page': page, 'limit': limit},
    );
    return Paginated.parse(res, Chat.fromJson);
  }

  Future<Paginated<ChatMessage>> messages(
    int chatId, {
    int page = 1,
    int limit = 30,
  }) async {
    final res = await _api.get(
      '/chats/$chatId/messages',
      query: {'page': page, 'limit': limit},
    );
    return Paginated.parse(res, ChatMessage.fromJson);
  }

  Future<ChatMessage> sendText(int chatId, String content) async {
    final res = await _api.post(
      '/chats/$chatId/messages',
      body: {'content': content},
    );
    return ChatMessage.fromJson(unwrap(res));
  }

  /// Ko'rilgan xabarlarni o'qilgan deb belgilash (max 100 ta id)
  /// (`POST /chats/{id}/read`).
  Future<void> markRead(int chatId, List<int> messageIds) async {
    if (messageIds.isEmpty) return;
    await _api.post(
      '/chats/$chatId/read',
      body: {'messageIds': messageIds.take(100).toList()},
    );
  }


  /// Chat fayli baytlari — faqat suhbat ishtirokchilari (`GET /chats/{id}/files/{filename}`).
  Future<List<int>> fileBytes(int chatId, String filename) =>
      _api.getBytes('/chats/$chatId/files/${Uri.encodeComponent(filename)}');

}

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => ChatRepository(ref.watch(apiClientProvider)),
);

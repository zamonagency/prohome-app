import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/models/paginated.dart';
import '../../core/network/api_client.dart';
import '../../core/network/image_upload.dart';
import '../../core/providers.dart';
import 'chat_model.dart';

class ChatRepository {
  ChatRepository(this._api);
  final ApiClient _api;

  Future<Chat> startOrGet(int masterId) async {
    final res = await _api.post('/chats', body: {'masterId': masterId});
    return Chat.fromJson(unwrap(res));
  }

  /// Ish e'loni egasi bilan suhbat (backend 30.11: `POST /chats {jobId}`).
  Future<Chat> startForJob(int jobId) async {
    final res = await _api.post('/chats', body: {'jobId': jobId});
    return Chat.fromJson(unwrap(res));
  }

  Future<Paginated<Chat>> myChats({int page = 1, int limit = 20}) async {
    final res = await _api.get(
      '/chats/my',
      // E'lon va ish bo'yicha suhbatlar ham (backend 30.11).
      query: {'page': page, 'limit': limit, 'includeListingChats': true},
    );
    return Paginated.parse(res, Chat.fromJson);
  }

  Future<Paginated<ChatMessage>> messages(
    int chatId, {
    int page = 1,
    int limit = 30,
    int? afterId,
  }) async {
    final res = await _api.get(
      '/chats/$chatId/messages',
      // afterId: faqat shu ID dan keyingi xabarlar, ID o'sish tartibida.
      query: {'page': page, 'limit': limit, 'afterId': ?afterId},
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

  Future<ChatMessage> sendImage(
    int chatId,
    String path, {
    String? content,
  }) async {
    final form = FormData.fromMap({
      'file': await imageMultipartFromPath(path),
      if (content != null && content.isNotEmpty) 'content': content,
    });
    final res = await _api.multipart('/chats/$chatId/messages', form: form);
    return ChatMessage.fromJson(unwrap(res));
  }

  Future<void> markRead(int chatId, List<int> messageIds) async {
    if (messageIds.isEmpty) return;
    await _api.post(
      '/chats/$chatId/read',
      body: {'messageIds': messageIds.take(100).toList()},
    );
  }

  Future<List<int>> fileBytes(int chatId, String filename) =>
      _api.getBytes('/chats/$chatId/files/${Uri.encodeComponent(filename)}');
}

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => ChatRepository(ref.watch(apiClientProvider)),
);

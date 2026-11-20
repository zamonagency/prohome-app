import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/providers.dart';
import 'support_model.dart';

/// Support chat (foydalanuvchi tomoni). Endpointlar `api-b2c` serverida.
class SupportRepository {
  SupportRepository(this._api);
  final ApiClient _api;

  /// Foydalanuvchining o'z support suhbati (eng so'nggi yangilangani), yo'q bo'lsa null.
  Future<SupportChat?> myChat() async {
    final res = await _api.get(
      '/support-chats/my',
      query: {'page': 1, 'limit': 1},
    );
    final data = res is Map ? res['data'] : null;
    if (data is! List || data.isEmpty || data.first is! Map) return null;
    return SupportChat.fromJson(expectMap(data.first));
  }

  /// Tarix: server `id DESC` qaytaradi, bu yerda eski→yangi tartibga keltiriladi.
  Future<List<SupportMessage>> messages(int chatId, {int limit = 50}) async {
    final res = await _api.get(
      '/support-chats/$chatId/messages',
      query: {'page': 1, 'limit': limit},
    );
    final data = res is Map ? res['data'] : null;
    if (data is! List) return const [];
    final items = data
        .whereType<Map>()
        .map((m) => SupportMessage.fromJson(Map<String, dynamic>.from(m)))
        .toList();
    return items.reversed.toList();
  }

  /// Matn yuborish. [chatId] null bo'lsa yangi suhbat ochiladi.
  Future<SupportSendResult> sendText(String content, {int? chatId}) async {
    final path = chatId == null
        ? '/support-chats'
        : '/support-chats/$chatId/messages';
    final res = await _api.post(path, body: {'content': content});
    return _parseSend(res);
  }

  /// Rasm yuborish (multipart, `file` maydoni). Matn ixtiyoriy.
  Future<SupportSendResult> sendImage(
    File file, {
    String? content,
    int? chatId,
  }) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: file.uri.pathSegments.last,
      ),
      if (content != null && content.isNotEmpty) 'content': content,
    });
    final path = chatId == null
        ? '/support-chats'
        : '/support-chats/$chatId/messages';
    final res = await _api.multipart(path, form: form);
    return _parseSend(res);
  }

  SupportSendResult _parseSend(dynamic res) {
    final map = expectMap(res);
    return SupportSendResult(
      chat: SupportChat.fromJson(expectMap(map['chat'])),
      message: SupportMessage.fromJson(expectMap(map['message'])),
    );
  }

  /// Support rasmi baytlari — faqat egasi va admin (`GET /support-chats/{id}/files/{filename}`).
  Future<List<int>> fileBytes(int chatId, String filename) => _api.getBytes(
    '/support-chats/$chatId/files/${Uri.encodeComponent(filename)}',
  );

}

final supportRepositoryProvider = Provider<SupportRepository>(
  (ref) => SupportRepository(ref.watch(apiClientProvider)),
);

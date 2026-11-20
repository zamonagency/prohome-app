import '../../common/models/paginated.dart';
import '../../core/config/env.dart';

/// Support xabari. `senderRole`: USER | MASTER | ADMIN | SUPERADMIN.
class SupportMessage {
  const SupportMessage({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.senderRole,
    this.content,
    this.fileUrl,
    this.fileType = 'TEXT',
    this.createdAt,
  });

  final int id;
  final int chatId;
  final int senderId;
  final String senderRole;
  final String? content;
  final String? fileUrl;
  final String fileType;
  final String? createdAt;

  bool get isImage => fileType == 'IMAGE' && (fileUrl?.isNotEmpty ?? false);
  bool get isFromAdmin => senderRole == 'ADMIN' || senderRole == 'SUPERADMIN';

  factory SupportMessage.fromJson(Map<String, dynamic> j) => SupportMessage(
    id: asInt(j['id']) ?? 0,
    chatId: asInt(j['chatId']) ?? 0,
    senderId: asInt(j['senderId']) ?? 0,
    senderRole: asString(j['senderRole'], 'USER'),
    content: j['content']?.toString(),
    fileUrl: j['fileUrl']?.toString(),
    fileType: asString(j['fileType'], 'TEXT'),
    createdAt: j['createdAt']?.toString(),
  );
}

class SupportChat {
  const SupportChat({required this.id, required this.userId, this.type});

  final int id;
  final int userId;
  final String? type;

  factory SupportChat.fromJson(Map<String, dynamic> j) => SupportChat(
    id: asInt(j['id']) ?? 0,
    userId: asInt(j['userId']) ?? 0,
    type: j['type']?.toString(),
  );
}

/// `POST /support-chats` va `POST /support-chats/:id/messages` javobi.
class SupportSendResult {
  const SupportSendResult({required this.chat, required this.message});
  final SupportChat chat;
  final SupportMessage message;
}

/// Rasm URL'i — nisbiy `fileUrl` (masalan `support-chats/2/files/x.webp`).
/// Bearer token bilan yuklanadi (oddiy `<img>` header qo'sha olmaydi).
String supportFileUrl(String fileUrl) =>
    '${Env.b2cApiBaseUrl}/${fileUrl.replaceFirst(RegExp(r'^/+'), '')}';

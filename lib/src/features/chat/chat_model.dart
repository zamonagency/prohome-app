import '../../common/models/paginated.dart';
import '../../common/models/user.dart';
import '../../core/config/env.dart';
import '../../core/utils/media.dart';
import '../masters/master_model.dart';

class ChatMessage {
  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
    id: asInt(j['id']) ?? 0,
    chatId: asInt(j['chatId']) ?? 0,
    senderId: asInt(j['senderId']) ?? 0,
    senderType: asString(j['senderType'], 'USER'),
    content: j['content']?.toString(),
    fileUrl: j['fileUrl']?.toString(),
    fileType: asString(j['fileType'], 'TEXT'),
    // readAt (backend 30.11) yoki eski isRead.
    isRead: asBool(j['isRead']) || (j['readAt'] != null),
    createdAt: j['createdAt']?.toString(),
  );
  const ChatMessage({
    required this.id,
    required this.chatId,
    required this.senderId,
    this.senderType = 'USER',
    this.content,
    this.fileUrl,
    this.fileType = 'TEXT',
    this.isRead = false,
    this.createdAt,
  });

  final int id;
  final int chatId;
  final int senderId;
  final String senderType;
  final String? content;
  final String? fileUrl;
  final String fileType;
  final bool isRead;
  final String? createdAt;

  bool get isMedia => fileType != 'TEXT' && (fileUrl?.isNotEmpty ?? false);
  String get mediaUrl => chatMediaUrl(fileUrl);

  bool get isProtectedFile =>
      RegExp(r'(^|/)chats/\d+/files/').hasMatch(fileUrl ?? '');
  String get protectedFileUrl {
    final raw = fileUrl ?? '';
    if (raw.startsWith('http')) return raw;
    return '${Env.apiBaseUrl}/${raw.replaceFirst(RegExp(r'^/+'), '')}';
  }
}

class Chat {
  factory Chat.fromJson(Map<String, dynamic> j) {
    final msgs = j['messages'];
    ChatMessage? last;
    if (msgs is List && msgs.isNotEmpty && msgs.last is Map) {
      last = ChatMessage.fromJson(Map<String, dynamic>.from(msgs.last));
    } else if (j['lastMessage'] is Map) {
      last = ChatMessage.fromJson(Map<String, dynamic>.from(j['lastMessage']));
    }
    return Chat(
      id: asInt(j['id']) ?? 0,
      userId: asInt(j['userId']) ?? 0,
      masterId: asInt(j['masterId']) ?? 0,
      master: j['master'] is Map
          ? Master.fromJson(Map<String, dynamic>.from(j['master']))
          : null,
      user: j['user'] is Map
          ? AppUser.fromJson(Map<String, dynamic>.from(j['user']))
          : null,
      lastMessage: last,
      createdAt: j['createdAt']?.toString(),
      realEstateId: asInt(j['realEstateId']),
      jobId: asInt(j['jobId']),
      unreadCount: asInt(j['unreadCount']) ?? 0,
      listingOwnerId: asInt(j['listingOwnerId']),
      listingOwner: j['listingOwner'] is Map
          ? AppUser.fromJson(Map<String, dynamic>.from(j['listingOwner']))
          : null,
      listingTitle:
          ((j['job'] is Map ? j['job']['title'] : null) ??
                  (j['realEstate'] is Map ? j['realEstate']['title'] : null))
              ?.toString(),
    );
  }
  const Chat({
    required this.id,
    required this.userId,
    required this.masterId,
    this.master,
    this.user,
    this.lastMessage,
    this.createdAt,
    this.realEstateId,
    this.jobId,
    this.unreadCount = 0,
    this.listingOwnerId,
    this.listingOwner,
    this.listingTitle,
  });

  final int id;
  final int userId;
  final int masterId;
  final Master? master;
  final AppUser? user;
  final ChatMessage? lastMessage;
  final String? createdAt;

  /// E'lon yoki ish bo'yicha suhbat (backend 30.11). Bunda masterId yo'q,
  /// suhbatdosh — e'lon/ish egasi ([listingOwner]).
  final int? realEstateId;
  final int? jobId;
  final int unreadCount;
  final int? listingOwnerId;
  final AppUser? listingOwner;
  final String? listingTitle;

  bool get isListingChat => realEstateId != null || jobId != null;

  String get title => master?.name ?? user?.fullName ?? 'Suhbat';
  String get avatar => mediaUrl(master?.profileImg ?? master?.user?.profileImg);

  bool _iAmMaster(AppUser? me) =>
      me?.masterId != null && me!.masterId == masterId;

  bool isSelf(AppUser? me) => me != null && _iAmMaster(me) && userId == me.id;

  String titleFor(AppUser? me) {
    if (isListingChat) {
      final iOwn = me != null && me.id == listingOwnerId;
      final other = iOwn ? user : listingOwner;
      final name = (other?.fullName ?? '').trim();
      return name.isNotEmpty ? name : (listingTitle ?? 'Suhbat');
    }
    return _iAmMaster(me)
        ? ((user?.fullName ?? '').trim().isNotEmpty ? user!.fullName : title)
        : title;
  }

  String avatarFor(AppUser? me) {
    if (isListingChat) {
      final iOwn = me != null && me.id == listingOwnerId;
      return mediaUrl((iOwn ? user : listingOwner)?.profileImg);
    }
    return _iAmMaster(me) ? mediaUrl(user?.profileImg) : avatar;
  }
}

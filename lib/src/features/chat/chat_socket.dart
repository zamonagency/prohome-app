import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../core/config/env.dart';
import '../../core/providers.dart';
import '../../core/storage/token_storage.dart';
import '../auth/auth_controller.dart';

class ChatSocketEvent {
  const ChatSocketEvent({required this.chatId, required this.raw});

  final int? chatId;
  final Map<String, dynamic> raw;

  Map<String, dynamic>? get message {
    final m = raw['message'];
    if (m is Map) return Map<String, dynamic>.from(m);
    if (raw.containsKey('content') || raw.containsKey('senderId')) return raw;
    return null;
  }
}

class ChatSocket {
  ChatSocket(this._tokens);

  final TokenStorage _tokens;
  final _events = StreamController<ChatSocketEvent>.broadcast();
  final connected = ValueNotifier<bool>(false);
  io.Socket? _socket;
  Timer? _retry;
  int _attempts = 0;
  bool _disposed = false;
  static const _maxAttempts = 6;

  Stream<ChatSocketEvent> get events => _events.stream;

  Future<void> connect() async {
    if (_socket != null || _disposed) return;
    final token = await _tokens.readAccess();
    if (_socket != null || _disposed) return;
    if (token == null || token.isEmpty) {
      // Login endigina tugagan bo'lsa token hali yozilmagan bo'lishi mumkin —
      // bir martalik urinish bilan to'xtab qolmasdan, oraliq bilan qayta uramiz.
      if (_attempts++ < _maxAttempts) {
        _retry?.cancel();
        _retry = Timer(Duration(seconds: 2 * _attempts), connect);
      }
      return;
    }
    final socket = io.io(
      '${Env.apiBaseUrl}/chat',
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .setExtraHeaders({'Authorization': 'Bearer $token'})
          .enableReconnection()
          .disableAutoConnect()
          .build(),
    );
    socket
      ..onConnect((_) {
        connected.value = true;
        debugPrint('[chat-socket] connected');
      })
      ..onDisconnect((_) => connected.value = false)
      ..onConnectError((e) async {
        connected.value = false;
        debugPrint('[chat-socket] connect error: $e');
        final fresh = await _tokens.readAccess();
        if (fresh != null && fresh != token) {
          socket
            ..auth = {'token': fresh}
            ..io.options?['extraHeaders'] = {'Authorization': 'Bearer $fresh'};
        }
      })
      ..on('new_message', _onMessage)
      ..on('newMessage', _onMessage)
      ..on('message', _onMessage);
    _socket = socket;
    socket.connect();
  }

  void _onMessage(dynamic data) {
    if (data is! Map) return;
    final raw = Map<String, dynamic>.from(data);
    final chat = raw['chat'];
    final msg = raw['message'];
    final id =
        _asInt(raw['chatId']) ??
        (chat is Map ? _asInt(chat['id']) : null) ??
        (msg is Map ? _asInt(msg['chatId']) : null);
    _events.add(ChatSocketEvent(chatId: id, raw: raw));
  }

  static int? _asInt(Object? v) => v is int ? v : int.tryParse('${v ?? ''}');

  void dispose() {
    _disposed = true;
    _retry?.cancel();
    _socket
      ?..clearListeners()
      ..dispose();
    _socket = null;
    connected.value = false;
    unawaited(_events.close());
    connected.dispose();
  }
}

final chatSocketProvider = Provider<ChatSocket?>((ref) {
  final authed = ref.watch(isAuthenticatedProvider);
  if (!authed) return null;
  final socket = ChatSocket(ref.watch(tokenStorageProvider));
  unawaited(socket.connect());
  ref.onDispose(socket.dispose);
  return socket;
});

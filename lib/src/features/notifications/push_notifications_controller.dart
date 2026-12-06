import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router.dart';
import '../auth/auth_controller.dart';
import 'notifications_repository.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

const _androidChannel = AndroidNotificationChannel(
  'prohome_default_channel',
  'ProHome bildirishnomalari',
  description: 'Yangi xabar, mos e’lon va boshqa bildirishnomalar',
  importance: Importance.high,
);

class PushNotificationsController {
  PushNotificationsController(this._ref);

  final Ref _ref;
  final _local = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  String? _fid;

  String get _platform =>
      defaultTargetPlatform == TargetPlatform.iOS ? 'IOS' : 'ANDROID';

  Future<void> _sendFid() async {
    final fid = _fid;
    if (fid == null || !_ref.read(isAuthenticatedProvider)) return;
    try {
      await _repo.registerInstallation(fid, _platform);
    } catch (_) {}
  }

  NotificationsRepository get _repo =>
      _ref.read(notificationsRepositoryProvider);

  Future<void> setup() async {
    if (_ready) return;
    _ready = true;
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        await _local
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.createNotificationChannel(_androidChannel);
      }
      await _local.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@drawable/ic_notification'),
          // Ruxsat bu yerda emas, login'dan keyin registerToken() da
          // so'raladi — aks holda iOS ilova ochilishi bilanoq so'raydi.
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (resp) {
          final raw = resp.payload;
          if (raw == null || raw.isEmpty) return;
          try {
            _handlePayload(Map<String, dynamic>.from(jsonDecode(raw) as Map));
          } catch (_) {}
        },
      );

      FirebaseMessaging.onMessage.listen(_showForeground);
      FirebaseMessaging.onMessageOpenedApp.listen(
        (m) => _handlePayload(m.data),
      );

      final initial = await FirebaseMessaging.instance.getInitialMessage();
      if (initial != null) _handlePayload(initial.data);

      FirebaseMessaging.instance.onRegistered.listen((fid) {
        _fid = fid;
        unawaited(_sendFid());
      });

      // ignore: deprecated_member_use
      FirebaseMessaging.instance.onTokenRefresh.listen((_) {
        if (_ref.read(isAuthenticatedProvider)) unawaited(registerToken());
      });

      unawaited(
        FirebaseMessaging.instance
            .subscribeToTopic('all')
            .then((_) {}, onError: (_) {}),
      );

      if (kDebugMode) {
        // ignore: deprecated_member_use
        debugPrint('FCM TOKEN: ${await FirebaseMessaging.instance.getToken()}');
      }
    } catch (e) {
      if (kDebugMode) debugPrint('FCM setup xatosi: $e');
    }
  }

  Future<void> _showForeground(RemoteMessage message) async {
    final n = message.notification;
    if (n == null) return;
    await _local.show(
      id: message.hashCode,
      title: n.title,
      body: n.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _androidChannel.id,
          _androidChannel.name,
          channelDescription: _androidChannel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@drawable/ic_notification',
          color: const Color(0xFF0BA678),
          largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
          styleInformation: BigTextStyleInformation(
            n.body ?? '',
            contentTitle: n.title,
          ),
          ticker: n.title,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: jsonEncode(message.data),
    );
  }

  void _handlePayload(Map<String, dynamic> data) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _navigate(data));
    WidgetsBinding.instance.scheduleFrame();
  }

  void _navigate(Map<String, dynamic> data) {
    final router = _ref.read(routerProvider);
    final type = (data['entityType'] ?? '').toString().toLowerCase();
    final id = int.tryParse('${data['entityId'] ?? ''}');
    if (id == null) {
      if (_ref.read(authControllerProvider).isAuthenticated) {
        router.push(Routes.notifications);
      }
      return;
    }
    switch (type) {
      case 'chat':
        router.push(Routes.chat(id));
      case 'realestate':
      case 'real_estate':
      case 'real-estate':
        router.push(Routes.estate(id));
      case 'master':
        router.push(Routes.master(id));
      case 'job':
        router.push(Routes.job(id));
      default:
        router.push(Routes.notifications);
    }
  }

  Future<void> registerToken() async {
    try {
      final settings = await FirebaseMessaging.instance
          .getNotificationSettings();
      if (settings.authorizationStatus == AuthorizationStatus.notDetermined) {
        await FirebaseMessaging.instance.requestPermission();
      }
      // ignore: deprecated_member_use
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null) return;
      if (kDebugMode) debugPrint('FCM TOKEN: $token');
      await _repo.registerDeviceToken(token, _platform);
    } catch (_) {}
    // New FID flow: onRegistered delivers the FID → /notifications/installations.
    try {
      if (_fid != null) unawaited(_sendFid());
      await FirebaseMessaging.instance.register();
    } catch (_) {}
  }

  Future<void> unregisterToken() async {
    try {
      // ignore: deprecated_member_use
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null) return;
      await _repo.deleteDeviceToken(token);
    } catch (_) {}
  }
}

final pushNotificationsControllerProvider =
    Provider<PushNotificationsController>(PushNotificationsController.new);

import 'dart:async';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../core/constants/app_constants.dart';
import 'user_repository.dart';

/// Push notifications for both roles.
///
/// Every push the Cloud Functions send carries data {type: 'order', orderId}.
/// Tapping one (from the tray, or a foreground banner) calls [onOpenOrder].
class MessagingService {
  MessagingService(this._users);

  final UserRepository _users;
  // Lazy, so the app can run without Firebase (demo mode) until register() is called.
  late final _messaging = FirebaseMessaging.instance;
  late final _local = FlutterLocalNotificationsPlugin();

  void Function(String orderId)? onOpenOrder;

  bool _initialized = false;
  String? _uid;
  String? _token;
  String? _pendingOrderId;
  final _subs = <StreamSubscription<dynamic>>[];

  static const _channel = AndroidNotificationChannel(
    AppConstants.ordersChannelId,
    AppConstants.ordersChannelName,
    description: 'New orders and order status changes',
    importance: Importance.high,
  );

  Future<void> _init() async {
    if (_initialized) return;
    _initialized = true;

    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (r) {
        final id = r.payload;
        if (id != null && id.isNotEmpty) _open(id);
      },
    );
    await _local
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    // iOS shows the banner itself while the app is open; Android needs a local notification.
    await _messaging.setForegroundNotificationPresentationOptions(alert: true, badge: true, sound: true);

    _subs.add(FirebaseMessaging.onMessage.listen(_showForeground));
    _subs.add(FirebaseMessaging.onMessageOpenedApp.listen(_handleOpened));

    final initial = await _messaging.getInitialMessage();
    if (initial != null) _handleOpened(initial);

    final launch = await _local.getNotificationAppLaunchDetails();
    final payload = launch?.notificationResponse?.payload;
    if ((launch?.didNotificationLaunchApp ?? false) && payload != null && payload.isNotEmpty) {
      _open(payload);
    }
  }

  /// Call once the signed-in user's document has loaded.
  Future<void> register(String uid) async {
    if (_uid == uid) return;
    _uid = uid;
    try {
      await _init();
      final settings = await _messaging.requestPermission(alert: true, badge: true, sound: true);
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;
      if (Platform.isIOS) {
        // The APNs token can arrive a moment after permission is granted.
        await _messaging.getAPNSToken();
      }
      // Token-based sends. FID registration (register/onRegistered) is opt-in per platform
      // and turns this API off, so v1 stays on tokens, which firebase-admin sends to directly.
      // ignore: deprecated_member_use
      _token = await _messaging.getToken();
      if (_token != null) await _users.addFcmToken(uid, _token!);
      _subs.add(
        // ignore: deprecated_member_use
        _messaging.onTokenRefresh.listen((t) async {
          _token = t;
          if (_uid != null) await _users.addFcmToken(_uid!, t);
        }),
      );
    } catch (e, s) {
      // Notifications are a convenience; never block the app on them.
      debugPrint('Messaging setup failed: $e\n$s');
    }
  }

  /// Call before signing out, so this phone stops getting that account's pushes.
  Future<void> unregister() async {
    final uid = _uid, token = _token;
    _uid = null;
    if (uid != null && token != null) {
      try {
        await _users.removeFcmToken(uid, token);
      } catch (_) {}
    }
  }

  void _handleOpened(RemoteMessage m) {
    final id = m.data['orderId'] as String?;
    if (id != null && id.isNotEmpty) _open(id);
  }

  void _open(String orderId) {
    final handler = onOpenOrder;
    if (handler == null) {
      _pendingOrderId = orderId;
    } else {
      handler(orderId);
    }
  }

  /// Delivers a tap that happened before the app was ready to navigate.
  void flushPending() {
    final id = _pendingOrderId;
    if (id != null && onOpenOrder != null) {
      _pendingOrderId = null;
      onOpenOrder!(id);
    }
  }

  Future<void> _showForeground(RemoteMessage m) async {
    if (!Platform.isAndroid) return;
    final n = m.notification;
    if (n == null) return;
    await _local.show(
      id: m.hashCode,
      title: n.title,
      body: n.body,
      payload: m.data['orderId'] as String?,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }
}

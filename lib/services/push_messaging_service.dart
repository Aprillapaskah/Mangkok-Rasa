import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../customer_order_detail_page.dart';
import '../firebase_options.dart';
import '../navigation/app_navigator.dart';
import '../utils/customer_order_notification_utils.dart';
import 'order_notification_sound_service.dart';

const _chefChannelId = 'chef_new_orders';
const _chefChannelName = 'Pesanan Baru Dapur';
const _customerChannelId = 'customer_order_status';
const _customerChannelName = 'Status Pesanan';

const _typeNewOrder = 'new_order';
const _typeOrderStatus = 'order_status';

/// Handler FCM saat aplikasi di background / terminated.
@pragma('vm:entry-point')
Future<void> appPushBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await PushMessagingService.instance.handleBackgroundMessage(message);
}

/// Inti FCM — satu handler untuk koki & pelanggan.
///
/// - Background/terminated: notifikasi sistem via FCM + Cloud Functions.
/// - Foreground koki: popup via [OrderNotificationHub].
/// - Foreground pelanggan: popup via [OrderNotificationListener].
/// - Tap notifikasi pelanggan → [CustomerOrderDetailPage] via [appNavigatorKey].
class PushMessagingService {
  PushMessagingService._();

  static final PushMessagingService instance = PushMessagingService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _localNotificationsReady = false;
  String? _pendingOrderId;

  final Set<String> _handledStatusKeys = {};

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    FirebaseMessaging.onBackgroundMessage(appPushBackgroundHandler);
    await _ensureLocalNotifications();

    FirebaseMessaging.onMessage.listen(_onForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_openFromRemoteMessage);

    final initial = await _messaging.getInitialMessage();
    if (initial != null) {
      _openFromRemoteMessage(initial);
    }
  }

  Future<void> _ensureLocalNotifications() async {
    if (_localNotificationsReady) return;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onLocalNotificationTap,
    );

    if (Platform.isAndroid) {
      final android = _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      await android?.createNotificationChannel(
        const AndroidNotificationChannel(
          _chefChannelId,
          _chefChannelName,
          description: 'Notifikasi pesanan baru untuk koki',
          importance: Importance.max,
          playSound: true,
          sound: RawResourceAndroidNotificationSound('new_order'),
        ),
      );

      await android?.createNotificationChannel(
        const AndroidNotificationChannel(
          _customerChannelId,
          _customerChannelName,
          description: 'Notifikasi status pesanan pelanggan',
          importance: Importance.max,
          playSound: true,
          sound: RawResourceAndroidNotificationSound('new_order'),
        ),
      );

      await android?.requestNotificationsPermission();
    }

    _localNotificationsReady = true;
    _flushPendingNavigation();
  }

  Future<void> requestPermission() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<String?> fetchToken() => _messaging.getToken();

  Future<void> deleteToken() async {
    try {
      await _messaging.deleteToken();
    } catch (e) {
      debugPrint('PushMessaging: deleteToken gagal: $e');
    }
  }

  bool markStatusHandled(String orderId, String status) {
    final key = CustomerOrderNotificationUtils.dedupKey(orderId, status);
    if (_handledStatusKeys.contains(key)) return false;
    _handledStatusKeys.add(key);
    unawaited(
      Future<void>.delayed(const Duration(seconds: 8), () {
        _handledStatusKeys.remove(key);
      }),
    );
    return true;
  }

  bool isStatusHandled(String orderId, String status) =>
      _handledStatusKeys.contains(
        CustomerOrderNotificationUtils.dedupKey(orderId, status),
      );

  Future<void> handleBackgroundMessage(RemoteMessage message) async {
    final type = message.data['type']?.toString();
    if (type != _typeNewOrder && type != _typeOrderStatus) return;
    if (message.notification != null) return;

    await _ensureLocalNotifications();
    await _showLocalNotification(message);
  }

  void _onForegroundMessage(RemoteMessage message) {
    final type = message.data['type']?.toString();

    if (type == _typeNewOrder) {
      // Foreground koki: popup + suara via OrderNotificationHub.
      return;
    }

    if (type != _typeOrderStatus) return;

    final orderId = message.data['orderId']?.toString() ?? '';
    final status = message.data['status']?.toString() ?? '';
    if (orderId.isEmpty || status.isEmpty) return;

    if (!markStatusHandled(orderId, status)) return;

    unawaited(OrderNotificationSoundService.playOrderStatus());
    unawaited(_showLocalNotification(message));
  }

  Future<void> showCustomerStatusNotification({
    required String orderId,
    required String title,
    required String body,
    required String status,
  }) async {
    if (!markStatusHandled(orderId, status)) return;

    await _ensureLocalNotifications();

    final androidDetails = AndroidNotificationDetails(
      _customerChannelId,
      _customerChannelName,
      channelDescription: 'Notifikasi status pesanan pelanggan',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      sound: const RawResourceAndroidNotificationSound('new_order'),
      ticker: title,
      visibility: NotificationVisibility.public,
    );

    await _localNotifications.show(
      orderId.hashCode,
      title,
      body,
      NotificationDetails(android: androidDetails),
      payload: orderId,
    );
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    final data = message.data;
    final type = data['type']?.toString();

    if (type == _typeOrderStatus) {
      final orderId = data['orderId']?.toString() ?? '';
      final status = data['status']?.toString() ?? '';
      if (orderId.isNotEmpty &&
          status.isNotEmpty &&
          !markStatusHandled(orderId, status)) {
        return;
      }
    }

    final orderId = data['orderId']?.toString() ?? '';
    final channelId =
        type == _typeOrderStatus ? _customerChannelId : _chefChannelId;
    final channelName =
        type == _typeOrderStatus ? _customerChannelName : _chefChannelName;
    final channelDescription = type == _typeOrderStatus
        ? 'Notifikasi status pesanan pelanggan'
        : 'Notifikasi pesanan baru untuk koki';

    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      sound: const RawResourceAndroidNotificationSound('new_order'),
      visibility: NotificationVisibility.public,
    );

    await _localNotifications.show(
      orderId.hashCode,
      message.notification?.title ??
          data['title']?.toString() ??
          'Notifikasi pesanan',
      message.notification?.body ??
          data['body']?.toString() ??
          '',
      NotificationDetails(android: androidDetails),
      payload: orderId.isNotEmpty ? orderId : null,
    );
  }

  void _onLocalNotificationTap(NotificationResponse response) {
    final orderId = response.payload?.trim();
    if (orderId == null || orderId.isEmpty) return;
    openOrderDetail(orderId);
  }

  void _openFromRemoteMessage(RemoteMessage message) {
    if (message.data['type'] != _typeOrderStatus) return;
    final orderId = message.data['orderId']?.toString();
    if (orderId == null || orderId.isEmpty) return;
    openOrderDetail(orderId);
  }

  void flushPendingNavigation() => _flushPendingNavigation();

  void openOrderDetail(String orderId) {
    final navigator = appNavigatorKey.currentState;
    if (navigator == null) {
      _pendingOrderId = orderId;
      return;
    }

    _pendingOrderId = null;
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => CustomerOrderDetailPage(orderId: orderId),
      ),
    );
  }

  void _flushPendingNavigation() {
    final orderId = _pendingOrderId;
    if (orderId == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      openOrderDetail(orderId);
    });
  }
}

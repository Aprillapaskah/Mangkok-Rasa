import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'push_messaging_service.dart';

/// Push notification untuk koki — aktivasi token FCM.
class ChefPushNotificationService {
  ChefPushNotificationService._();

  static final ChefPushNotificationService instance =
      ChefPushNotificationService._();

  StreamSubscription<String>? _tokenRefreshSub;
  bool _chefActive = false;

  bool get isChefActive => _chefActive;

  Future<void> initialize() async {
    await PushMessagingService.instance.initialize();
  }

  Future<void> activateForChef() async {
    if (_chefActive) {
      await _syncToken();
      return;
    }
    _chefActive = true;

    await PushMessagingService.instance.requestPermission();
    await _syncToken();
    _tokenRefreshSub ??=
        FirebaseMessaging.instance.onTokenRefresh.listen(_saveToken);
  }

  Future<void> deactivateForChef() async {
    if (!_chefActive) return;
    _chefActive = false;
    _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
    await _clearToken();
  }

  Future<void> _syncToken() async {
    try {
      final token = await PushMessagingService.instance.fetchToken();
      if (token != null) await _saveToken(token);
    } catch (e) {
      debugPrint('ChefPush: gagal ambil token: $e');
    }
  }

  Future<void> _saveToken(String token) async {
    if (!_chefActive) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set(
        {
          'fcm_token': token,
          'fcm_token_updated_at': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      debugPrint('ChefPush: gagal simpan token: $e');
    }
  }

  Future<void> _clearToken() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).update(
        {'fcm_token': FieldValue.delete()},
      );
    } catch (e) {
      debugPrint('ChefPush: gagal hapus token: $e');
    }

    await PushMessagingService.instance.deleteToken();
  }
}

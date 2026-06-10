import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Memutar suara sample saat notifikasi pesanan muncul (in-app).
abstract final class OrderNotificationSoundService {
  static final AudioPlayer _player = AudioPlayer();
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    try {
      await _player.setReleaseMode(ReleaseMode.stop);
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          android: AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: false,
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.notification,
            audioFocus: AndroidAudioFocus.gainTransientMayDuck,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.playback,
            options: {
              AVAudioSessionOptions.mixWithOthers,
              AVAudioSessionOptions.duckOthers,
            },
          ),
        ),
      );
    } catch (e) {
      debugPrint('OrderNotificationSound init: $e');
    }
  }

  /// Selalu putar ulang — tidak di-skip meski notifikasi beruntun.
  static Future<void> play() async {
    await initialize();
    try {
      await _player.stop();
      await _player.play(AssetSource('sounds/new_order.wav'));
    } catch (e) {
      debugPrint('OrderNotificationSound: $e');
    }
  }

  static Future<void> playNewOrder() => play();

  static Future<void> playOrderStatus() => play();
}

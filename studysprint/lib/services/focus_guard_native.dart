import 'package:flutter/services.dart';

/// Native Android/Desktop FocusGuard implementation with MethodChannel bridge
/// to Android UsageStatsManager / Overlay App Blocker.
class FocusGuardPlatform {
  FocusGuardPlatform._();

  static const MethodChannel _channel = MethodChannel('studysprint/app_blocker');

  static bool get isWebPlatform => false;

  static void attachVisibilityListener(void Function() onLeaveApp) {
    // Handled via WidgetsBindingObserver.didChangeAppLifecycleState in UI shell.
  }

  static void detachVisibilityListener() {}

  static Future<void> enterFullscreen() async {}

  static Future<void> exitFullscreen() async {}

  static Future<void> startAmbientSoundscape(String track, {double volume = 0.6}) async {
    try {
      await _channel.invokeMethod<void>('startSoundscape', <String, dynamic>{
        'track': track,
        'volume': volume,
      });
    } catch (_) {}
  }

  static Future<void> stopAmbientSoundscape() async {
    try {
      await _channel.invokeMethod<void>('stopSoundscape');
    } catch (_) {}
  }

  static Future<void> setAmbientVolume(double volume) async {
    try {
      await _channel.invokeMethod<void>('setSoundscapeVolume', <String, dynamic>{
        'volume': volume,
      });
    } catch (_) {}
  }

  static Future<String?> pickAvatarImage() async {
    try {
      return await _channel.invokeMethod<String>('pickAvatarImage');
    } catch (_) {
      return null;
    }
  }

  static Future<bool> shareText({
    required String text,
    String title = 'Share StudySprint',
    bool preferWhatsApp = false,
  }) async {
    try {
      final ok = await _channel.invokeMethod<bool>('shareText', <String, dynamic>{
        'text': text,
        'title': title,
        'preferWhatsApp': preferWhatsApp,
      });
      if (ok == true) return true;
    } catch (_) {}
    await Clipboard.setData(ClipboardData(text: text));
    return false;
  }

  static void playFocusChime({bool warning = false}) {
    SystemSound.play(SystemSoundType.click);
  }

  static Future<bool> hasAndroidUsageAccess() async {
    try {
      final res = await _channel.invokeMethod<bool>('hasUsageAccess');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> openAndroidUsageSettings() async {
    try {
      await _channel.invokeMethod<void>('openUsageAccessSettings');
    } catch (_) {}
  }

  static Future<bool> hasAndroidOverlayPermission() async {
    try {
      final res = await _channel.invokeMethod<bool>('hasOverlayPermission');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> openAndroidOverlaySettings() async {
    try {
      await _channel.invokeMethod<void>('openOverlaySettings');
    } catch (_) {}
  }

  static Future<bool> hasAndroidAccessibilityPermission() async {
    try {
      final res = await _channel.invokeMethod<bool>('hasAccessibilityPermission');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> openAndroidAccessibilitySettings() async {
    try {
      await _channel.invokeMethod<void>('openAccessibilitySettings');
    } catch (_) {}
  }

  static Future<void> openAndroidAppSettings() async {
    try {
      await _channel.invokeMethod<void>('openAppSettings');
    } catch (_) {}
  }

  static void downloadAndroidApk() {}

  static Future<bool> syncNativeAppBlocker({
    required bool active,
    required List<String> blockedPackages,
    required bool blockShorts,
    String subject = 'Focus Sprint',
  }) async {
    try {
      final res = await _channel.invokeMethod<bool>('setFocusShield', <String, dynamic>{
        'active': active,
        'blockedPackages': blockedPackages,
        'blockShorts': blockShorts,
        'subject': subject,
      });
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> downloadTextFile({
    required String filename,
    required String content,
    required String mimeType,
  }) async {
    await Clipboard.setData(ClipboardData(text: content));
    return false;
  }

  static Future<bool> promptPwaInstall() async => false;

  static Future<void> openRazorpayCheckout({
    required String keyId,
    required String orderId,
    required int amountPaise,
    required String description,
    required void Function(String paymentId, String signature) onSuccess,
    required void Function(String error) onError,
  }) async {
    try {
      final res = await _channel.invokeMapMethod<String, dynamic>(
        'openRazorpayCheckout',
        <String, dynamic>{
          'keyId': keyId,
          'orderId': orderId,
          'amountPaise': amountPaise,
          'description': description,
        },
      );
      if (res != null && res['ok'] == true) {
        onSuccess(
          res['paymentId']?.toString() ?? '',
          res['signature']?.toString() ?? '',
        );
      } else {
        onError(res?['error']?.toString() ?? 'Checkout closed');
      }
    } catch (_) {
      onError('Native Razorpay checkout unavailable — using Test Sandbox.');
    }
  }
}

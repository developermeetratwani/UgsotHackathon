import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'package:web/web.dart' as web;

/// Web implementation using Page Visibility API, Fullscreen API, Web Audio,
/// Blob downloads, and optional Razorpay Web Checkout JS interop.
class FocusGuardPlatform {
  FocusGuardPlatform._();

  static web.EventListener? _visListener;

  static bool get isWebPlatform => true;

  static void attachVisibilityListener(void Function() onLeaveApp) {
    detachVisibilityListener();
    _visListener = ((web.Event _) {
      if (web.document.hidden) {
        onLeaveApp();
      }
    }).toJS;
    web.document.addEventListener('visibilitychange', _visListener);
  }

  static void detachVisibilityListener() {
    if (_visListener != null) {
      web.document.removeEventListener('visibilitychange', _visListener);
      _visListener = null;
    }
  }

  static Future<void> enterFullscreen() async {
    try {
      await web.document.documentElement?.requestFullscreen().toDart;
    } catch (_) {}
  }

  static Future<void> exitFullscreen() async {
    try {
      if (web.document.fullscreenElement != null) {
        await web.document.exitFullscreen().toDart;
      }
    } catch (_) {}
  }

  static web.AudioContext? _ambientCtx;
  static web.OscillatorNode? _ambientOscA;
  static web.OscillatorNode? _ambientOscB;
  static web.GainNode? _ambientGain;

  static void startAmbientSoundscape(String track) {
    stopAmbientSoundscape();
    if (track == 'No Music' || track.isEmpty) return;
    try {
      final ctx = web.AudioContext();
      final gain = ctx.createGain();
      gain.gain.setValueAtTime(0.035, ctx.currentTime);
      gain.connect(ctx.destination);

      final oscA = ctx.createOscillator();
      final oscB = ctx.createOscillator();
      switch (track) {
        case 'Binaural 40Hz':
          oscA.type = 'sine';
          oscB.type = 'sine';
          oscA.frequency.setValueAtTime(200, ctx.currentTime);
          oscB.frequency.setValueAtTime(240, ctx.currentTime);
          break;
        case 'Deep Focus':
          oscA.type = 'sine';
          oscB.type = 'triangle';
          oscA.frequency.setValueAtTime(136.1, ctx.currentTime);
          oscB.frequency.setValueAtTime(204.15, ctx.currentTime);
          break;
        case 'Rain Noise':
          oscA.type = 'triangle';
          oscB.type = 'sine';
          oscA.frequency.setValueAtTime(110, ctx.currentTime);
          oscB.frequency.setValueAtTime(165, ctx.currentTime);
          break;
        default: // Lofi Calm / Space
          oscA.type = 'sine';
          oscB.type = 'sine';
          oscA.frequency.setValueAtTime(174, ctx.currentTime);
          oscB.frequency.setValueAtTime(261.63, ctx.currentTime);
      }
      oscA.connect(gain);
      oscB.connect(gain);
      oscA.start();
      oscB.start();

      _ambientCtx = ctx;
      _ambientOscA = oscA;
      _ambientOscB = oscB;
      _ambientGain = gain;
    } catch (_) {}
  }

  static void stopAmbientSoundscape() {
    try {
      _ambientOscA?.stop();
    } catch (_) {}
    try {
      _ambientOscB?.stop();
    } catch (_) {}
    try {
      _ambientGain?.disconnect();
    } catch (_) {}
    try {
      _ambientCtx?.close();
    } catch (_) {}
    _ambientOscA = null;
    _ambientOscB = null;
    _ambientGain = null;
    _ambientCtx = null;
  }

  static void playFocusChime({bool warning = false}) {
    try {
      final ctx = web.AudioContext();
      final osc = ctx.createOscillator();
      final gain = ctx.createGain();
      osc.type = warning ? 'triangle' : 'sine';
      osc.frequency.setValueAtTime(warning ? 320 : 660, ctx.currentTime);
      gain.gain.setValueAtTime(0.14, ctx.currentTime);
      gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + 0.35);
      osc.connect(gain);
      gain.connect(ctx.destination);
      osc.start();
      osc.stop(ctx.currentTime + 0.36);
    } catch (_) {}
  }

  static Future<bool> hasAndroidUsageAccess() async => false;

  static Future<void> openAndroidUsageSettings() async {}

  static Future<bool> hasAndroidOverlayPermission() async => false;

  static Future<void> openAndroidOverlaySettings() async {}

  static Future<bool> hasAndroidAccessibilityPermission() async => false;

  static Future<void> openAndroidAccessibilitySettings() async {}

  static Future<void> openAndroidAppSettings() async {}

  static void downloadAndroidApk() {
    try {
      final anchor = web.document.createElement('a') as web.HTMLAnchorElement;
      anchor.href = '/downloads/studysprint.apk';
      anchor.download = 'StudySprint.apk';
      anchor.click();
    } catch (_) {}
  }

  static Future<bool> syncNativeAppBlocker({
    required bool active,
    required List<String> blockedPackages,
    required bool blockShorts,
    String subject = 'Focus Sprint',
  }) async =>
      false;

  static Future<bool> downloadTextFile({
    required String filename,
    required String content,
    required String mimeType,
  }) async {
    try {
      final parts = <JSString>[content.toJS].toJS;
      final blob = web.Blob(parts, web.BlobPropertyBag(type: mimeType));
      final url = web.URL.createObjectURL(blob);
      final anchor = web.document.createElement('a') as web.HTMLAnchorElement;
      anchor.href = url;
      anchor.download = filename;
      anchor.click();
      web.URL.revokeObjectURL(url);
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> promptPwaInstall() async {
    try {
      final fn = web.window.getProperty('triggerStudySprintInstall'.toJS);
      if (fn.isUndefinedOrNull) return false;
      final promise = (fn as JSFunction).callAsFunction(web.window) as JSPromise<JSAny?>;
      final dartVal = (await promise.toDart)?.dartify();
      return dartVal == true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> openRazorpayCheckout({
    required String keyId,
    required String orderId,
    required int amountPaise,
    required String description,
    required void Function(String paymentId, String signature) onSuccess,
    required void Function(String error) onError,
  }) async {
    try {
      var ctor = web.window.getProperty('Razorpay'.toJS);
      if (ctor.isUndefinedOrNull) {
        // Attempt lazy script load in case mobile network delayed checkout.js
        final script = web.document.createElement('script') as web.HTMLScriptElement;
        script.src = 'https://checkout.razorpay.com/v1/checkout.js';
        web.document.head?.appendChild(script);
        for (var i = 0; i < 20; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 150));
          ctor = web.window.getProperty('Razorpay'.toJS);
          if (!ctor.isUndefinedOrNull) break;
        }
      }
      if (ctor.isUndefinedOrNull) {
        onError('Razorpay checkout script unavailable — using built-in Test Sandbox.');
        return;
      }
      var settled = false;
      final options = <String, Object?>{
        'key': keyId,
        'amount': amountPaise,
        'currency': 'INR',
        'name': 'StudySprint Focus Pledge',
        'description': description,
        'order_id': orderId,
        'theme': <String, String>{'color': '#83D65C'},
        'modal': <String, Object?>{
          'ondismiss': (() {
            if (!settled) {
              settled = true;
              onError('CANCELLED');
            }
          }).toJS,
        },
        'handler': ((JSObject response) {
          if (settled) return;
          settled = true;
          final payId = response.getProperty('razorpay_payment_id'.toJS).dartify()?.toString() ?? '';
          final sig = response.getProperty('razorpay_signature'.toJS).dartify()?.toString() ?? '';
          onSuccess(payId, sig);
        }).toJS,
      }.jsify() as JSObject;

      final instance = (ctor as JSFunction).callAsConstructor<JSObject>(options);
      instance.callMethod(
        'on'.toJS,
        'payment.failed'.toJS,
        ((JSObject resp) {
          if (settled) return;
          settled = true;
          onError('Payment failed');
        }).toJS,
      );
      instance.callMethod('open'.toJS);
    } catch (e) {
      onError('Could not open Razorpay modal: $e');
    }
  }
}

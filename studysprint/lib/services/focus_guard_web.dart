import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:web/web.dart' as web;

/// Web implementation using Page Visibility API, Fullscreen API, Web Audio
/// ambient music synthesizer, Avatar image cropper, WhatsApp/Navigator Share,
/// Blob downloads, and Razorpay Web Checkout JS interop.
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
  static web.GainNode? _ambientGain;
  static final List<web.AudioNode> _activeNodes = <web.AudioNode>[];
  static Timer? _chordTimer;
  static double _ambientVol = 0.6;

  static void setAmbientVolume(double volume) {
    _ambientVol = volume.clamp(0.05, 1.0);
    try {
      final ctx = _ambientCtx;
      final gain = _ambientGain;
      if (ctx != null && gain != null) {
        gain.gain.setTargetAtTime(_ambientVol * 0.14, ctx.currentTime, 0.08);
      }
    } catch (_) {}
  }

  static void startAmbientSoundscape(String track, {double volume = 0.6}) {
    stopAmbientSoundscape();
    _ambientVol = volume.clamp(0.05, 1.0);
    if (track == 'No Music' || track.isEmpty) return;

    try {
      final ctx = web.AudioContext();
      final master = ctx.createGain();
      master.gain.setValueAtTime(_ambientVol * 0.14, ctx.currentTime);
      master.connect(ctx.destination);
      _ambientCtx = ctx;
      _ambientGain = master;

      if (track == 'Soft Rain' || track == 'Forest Wind' || track == 'White Noise') {
        final sr = ctx.sampleRate.toInt().clamp(16000, 48000);
        final len = sr * 3;
        final buffer = ctx.createBuffer(1, len, sr);
        final pcm = Float32List(len);
        final rng = math.Random(42);
        var last = 0.0;
        final smoothing = track == 'White Noise' ? 0.45 : (track == 'Soft Rain' ? 0.86 : 0.93);
        for (var i = 0; i < len; i++) {
          final white = rng.nextDouble() * 2.0 - 1.0;
          last = last * smoothing + white * (1.0 - smoothing);
          pcm[i] = (last * 2.6).clamp(-1.0, 1.0);
        }
        buffer.copyToChannel(pcm.toJS, 0);

        final src = ctx.createBufferSource();
        src.buffer = buffer;
        src.loop = true;

        final filter = ctx.createBiquadFilter();
        filter.type = 'lowpass';
        filter.frequency.setValueAtTime(
          track == 'White Noise' ? 1800 : (track == 'Soft Rain' ? 880 : 520),
          ctx.currentTime,
        );
        src.connect(filter);
        filter.connect(master);
        src.start();
        _activeNodes.addAll([src, filter]);

        if (track == 'Forest Wind') {
          final lfo = ctx.createOscillator();
          final lfoGain = ctx.createGain();
          lfo.frequency.setValueAtTime(0.14, ctx.currentTime);
          lfoGain.gain.setValueAtTime(210, ctx.currentTime);
          lfo.connect(lfoGain);
          lfoGain.connect(filter.frequency);
          lfo.start();
          _activeNodes.addAll([lfo, lfoGain]);
        }
      } else if (track == 'Deep Focus 40Hz') {
        for (final freq in [90.0, 180.0, 220.0]) {
          final osc = ctx.createOscillator();
          osc.type = 'sine';
          osc.frequency.setValueAtTime(freq, ctx.currentTime);
          osc.connect(master);
          osc.start();
          _activeNodes.add(osc);
        }
      } else {
        // Lofi Chords: smooth low-passed warm chord progression
        const chords = <List<double>>[
          [174.61, 220.00, 261.63, 329.63], // Fmaj7
          [196.00, 246.94, 293.66, 329.63], // G6
          [164.81, 196.00, 246.94, 293.66], // Em7
          [220.00, 261.63, 329.63, 392.00], // Am7
        ];
        final filter = ctx.createBiquadFilter();
        filter.type = 'lowpass';
        filter.frequency.setValueAtTime(520, ctx.currentTime);
        filter.connect(master);
        _activeNodes.add(filter);

        final oscs = <web.OscillatorNode>[];
        for (var i = 0; i < 4; i++) {
          final osc = ctx.createOscillator();
          osc.type = i == 0 ? 'triangle' : 'sine';
          osc.frequency.setValueAtTime(chords[0][i], ctx.currentTime);
          osc.connect(filter);
          osc.start();
          oscs.add(osc);
          _activeNodes.add(osc);
        }
        var step = 0;
        _chordTimer = Timer.periodic(const Duration(seconds: 4), (_) {
          if (_ambientCtx == null) return;
          step = (step + 1) % chords.length;
          final c = chords[step];
          for (var i = 0; i < oscs.length; i++) {
            oscs[i].frequency.setTargetAtTime(c[i], ctx.currentTime, 0.35);
          }
        });
      }
    } catch (_) {}
  }

  static void stopAmbientSoundscape() {
    _chordTimer?.cancel();
    _chordTimer = null;
    for (final node in _activeNodes) {
      try {
        if (node.isA<web.OscillatorNode>()) {
          (node as web.OscillatorNode).stop();
        } else if (node.isA<web.AudioBufferSourceNode>()) {
          (node as web.AudioBufferSourceNode).stop();
        }
        node.disconnect();
      } catch (_) {}
    }
    _activeNodes.clear();
    try {
      _ambientGain?.disconnect();
    } catch (_) {}
    try {
      _ambientCtx?.close();
    } catch (_) {}
    _ambientGain = null;
    _ambientCtx = null;
  }

  static Future<String?> pickAvatarImage() async {
    final completer = Completer<String?>();
    try {
      final input = web.document.createElement('input') as web.HTMLInputElement;
      input.type = 'file';
      input.accept = 'image/*';
      input.onchange = ((web.Event _) {
        final files = input.files;
        if (files == null || files.length == 0) {
          if (!completer.isCompleted) completer.complete(null);
          return;
        }
        final file = files.item(0);
        if (file == null) {
          if (!completer.isCompleted) completer.complete(null);
          return;
        }
        final reader = web.FileReader();
        reader.onload = ((web.Event _) {
          final dataUrl = reader.result?.dartify()?.toString();
          if (dataUrl == null || !dataUrl.startsWith('data:image')) {
            if (!completer.isCompleted) completer.complete(null);
            return;
          }
          final img = web.document.createElement('img') as web.HTMLImageElement;
          img.onload = ((web.Event _) {
            try {
              const target = 144;
              final canvas = web.document.createElement('canvas') as web.HTMLCanvasElement;
              canvas.width = target;
              canvas.height = target;
              final ctx = canvas.getContext('2d') as web.CanvasRenderingContext2D;
              final minSide = math.min(img.width, img.height);
              final sx = (img.width - minSide) / 2;
              final sy = (img.height - minSide) / 2;
              ctx.drawImage(img, sx, sy, minSide, minSide, 0, 0, target, target);
              final resized = canvas.toDataURL('image/jpeg', 0.78.toJS);
              if (!completer.isCompleted) completer.complete(resized);
            } catch (_) {
              if (!completer.isCompleted) completer.complete(dataUrl);
            }
          }).toJS;
          img.onerror = ((web.Event _) {
            if (!completer.isCompleted) completer.complete(null);
          }).toJS;
          img.src = dataUrl;
        }).toJS;
        reader.readAsDataURL(file);
      }).toJS;
      input.click();
    } catch (_) {
      if (!completer.isCompleted) completer.complete(null);
    }
    return completer.future.timeout(
      const Duration(seconds: 60),
      onTimeout: () => null,
    );
  }

  static Future<bool> shareText({
    required String text,
    String title = 'StudySprint',
    bool preferWhatsApp = false,
  }) async {
    if (preferWhatsApp) {
      try {
        final waUrl = 'https://wa.me/?text=${Uri.encodeComponent(text)}';
        web.window.open(waUrl, '_blank');
        return true;
      } catch (_) {}
    }
    try {
      final shareFn = web.window.navigator.getProperty('share'.toJS);
      if (!shareFn.isUndefinedOrNull) {
        final data = <String, Object?>{'title': title, 'text': text}.jsify() as JSObject;
        await (web.window.navigator.callMethod('share'.toJS, data) as JSPromise<JSAny?>).toDart;
        return true;
      }
    } catch (_) {}
    try {
      await web.window.navigator.clipboard.writeText(text).toDart;
    } catch (_) {}
    return false;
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

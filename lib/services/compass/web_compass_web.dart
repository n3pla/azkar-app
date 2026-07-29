// ignore_for_file: non_constant_identifier_names
// JS interop member names below must match browser API property names.

import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'web_compass_stub.dart' show CompassPermission;
export 'web_compass_stub.dart' show CompassPermission;

@JS()
extension type _JSDeviceOrientationEventCtor._(JSObject _)
    implements JSObject {
  external JSPromise<JSString> requestPermission();
}

@JS()
extension type _JSDeviceOrientationEvent._(JSObject _) implements JSObject {
  external double? get alpha;
  external double? get webkitCompassHeading;
  external bool? get absolute;
}

@JS('window.addEventListener')
external void _addEventListener(String type, JSFunction listener);

@JS('window.removeEventListener')
external void _removeEventListener(String type, JSFunction listener);

JSObject? _lookupDeviceOrientationEventCtor() {
  if (!globalContext.has('DeviceOrientationEvent')) return null;
  return globalContext['DeviceOrientationEvent'] as JSObject?;
}

/// Wraps the browser's `DeviceOrientationEvent` API to derive a compass
/// heading on web, where `flutter_compass` has no implementation at all.
///
/// iOS Safari/WKWebView (13+) exposes `webkitCompassHeading` directly (true
/// north, no math needed) but gates it behind `requestPermission()`, which
/// must be called from within a real user-gesture call stack and returns a
/// Promise -- there is no reliable way to call this automatically on load.
/// Other browsers (mainly Android Chrome) need no prompt and derive heading
/// from `deviceorientationabsolute`'s `alpha` via `(360 - alpha) % 360`.
class WebCompass {
  StreamController<double>? _controller;
  JSFunction? _orientationListener;
  JSFunction? _orientationAbsoluteListener;

  bool get isSupported => globalContext.has('DeviceOrientationEvent');

  Future<CompassPermission> requestPermission() async {
    final ctor = _lookupDeviceOrientationEventCtor();
    if (ctor == null) return CompassPermission.unsupported;
    if (!ctor.has('requestPermission')) {
      // Most non-iOS browsers: no permission gate exists at all.
      return CompassPermission.granted;
    }
    final typed = ctor as _JSDeviceOrientationEventCtor;
    final status = (await typed.requestPermission().toDart).toDart;
    return status == 'granted'
        ? CompassPermission.granted
        : CompassPermission.denied;
  }

  Stream<double> get headings {
    var controller = _controller;
    if (controller != null) return controller.stream;

    controller = StreamController<double>.broadcast(
      onCancel: _stopListening,
    );
    _controller = controller;

    void handleEvent(JSAny event) {
      final e = event as _JSDeviceOrientationEvent;
      final webkitHeading = e.webkitCompassHeading;
      if (webkitHeading != null) {
        controller!.add(webkitHeading);
        return;
      }
      final alpha = e.alpha;
      if (alpha != null && e.absolute == true) {
        controller!.add((360 - alpha) % 360);
      }
    }

    _orientationListener = handleEvent.toJS;
    _orientationAbsoluteListener = handleEvent.toJS;
    _addEventListener('deviceorientation', _orientationListener!);
    _addEventListener(
      'deviceorientationabsolute',
      _orientationAbsoluteListener!,
    );

    return controller.stream;
  }

  void _stopListening() {
    final listener = _orientationListener;
    if (listener != null) {
      _removeEventListener('deviceorientation', listener);
    }
    final absoluteListener = _orientationAbsoluteListener;
    if (absoluteListener != null) {
      _removeEventListener('deviceorientationabsolute', absoluteListener);
    }
    _orientationListener = null;
    _orientationAbsoluteListener = null;
  }

  void dispose() {
    _stopListening();
    _controller?.close();
    _controller = null;
  }
}

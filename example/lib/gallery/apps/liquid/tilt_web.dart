import 'dart:js_interop';

@JS('window.addEventListener')
external void _listen(JSString type, JSFunction listener);

@JS('window.removeEventListener')
external void _unlisten(JSString type, JSFunction listener);

@JS('DeviceOrientationEvent')
external JSAny? get _events;

@JS('DeviceOrientationEvent.requestPermission')
external JSAny? get _asks;

@JS('DeviceOrientationEvent.requestPermission')
external JSPromise<JSString> _request();

bool get tiltNeedsAsk {
  try {
    return _events != null && _asks != null;
  } on Object {
    return false;
  }
}

/// Only works from a tap.
Future<bool> askTilt() async {
  try {
    return (await _request().toDart).toDart == 'granted';
  } on Object {
    return false;
  }
}

extension type _Tilt._(JSObject _) implements JSObject {
  external double? get beta;
  external double? get gamma;
}

void Function() listenTilt(void Function(double x, double y) on) {
  final JSFunction heard = (_Tilt e) {
    final double? beta = e.beta, gamma = e.gamma;
    if (beta == null || gamma == null) return;
    // A phone is held leaning back by about 45 degrees.
    on((gamma / 35).clamp(-1, 1), ((beta - 45) / 35).clamp(-1, 1));
  }.toJS;
  _listen('deviceorientation'.toJS, heard);
  return () => _unlisten('deviceorientation'.toJS, heard);
}

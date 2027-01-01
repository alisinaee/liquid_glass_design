import 'dart:js_interop';

@JS('window.history.back')
external void _back();

/// One step back in the history of the browser.
bool browserBack() {
  _back();
  return true;
}

@JS('fetch')
external JSPromise<_Response> _fetch(JSString url, _Options options);

extension type _Options._(JSObject _) implements JSObject {
  external factory _Options({String referrerPolicy});
}

extension type _Response._(JSObject _) implements JSObject {
  external bool get ok;
  external JSPromise<JSString> text();
  external JSPromise<JSObject> blob();
}

@JS('URL.createObjectURL')
external JSString _objectUrl(JSObject blob);

@JS('URL.revokeObjectURL')
external void _revoke(JSString url);

/// The text of a public address, or null when there is no answer.
Future<String?> browserGet(String url) async {
  final res = await _fetch(
    url.toJS,
    _Options(referrerPolicy: 'no-referrer'),
  ).toDart.timeout(const Duration(seconds: 8));
  return res.ok ? (await res.text().toDart).toDart : null;
}

@JS('document.createElement')
external _Anchor _create(JSString tag);

extension type _Anchor._(JSObject _) implements JSObject {
  external set href(String value);
  external set download(String value);
  external void click();
}

/// Saves a file, as a link with `download` does. A file of another site is
/// fetched first: a link to it would only leave the page.
Future<bool> browserDownload(String url) async {
  try {
    final res = await _fetch(
      url.toJS,
      _Options(referrerPolicy: 'no-referrer'),
    ).toDart.timeout(const Duration(seconds: 8));
    if (!res.ok) return false;
    final local = _objectUrl(await res.blob().toDart);
    _create('a'.toJS)
      ..href = local.toDart
      ..download = url.split('/').last
      ..click();
    Future<void>.delayed(const Duration(seconds: 30), () => _revoke(local));
    return true;
  } on Object {
    return false;
  }
}

@JS('window.addEventListener')
external void _listen(JSString type, JSFunction listener);

@JS('DeviceOrientationEvent.requestPermission')
external JSAny? get _asks;

extension type _Tilt._(JSObject _) implements JSObject {
  external double? get gamma;
}

/// Calls [on] with how far the device leans to one side, in degrees. Only on
/// phones that share it without asking.
void browserTilt(void Function(double gamma) on) {
  try {
    if (_asks != null) return;
  } on Object {
    return; // No such events at all.
  }
  _listen(
    'deviceorientation'.toJS,
    (_Tilt e) {
      final gamma = e.gamma;
      if (gamma != null) on(gamma);
    }.toJS,
  );
}

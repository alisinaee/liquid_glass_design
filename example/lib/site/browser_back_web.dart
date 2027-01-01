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
}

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

/// Saves a file of this site, as a link with `download` does.
bool browserDownload(String url) {
  _create('a'.toJS)
    ..href = url
    ..download = ''
    ..click();
  return true;
}

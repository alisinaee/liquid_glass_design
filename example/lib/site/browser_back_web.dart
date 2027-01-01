import 'dart:js_interop';

@JS('window.history.back')
external void _back();

/// One step back in the history of the browser.
bool browserBack() {
  _back();
  return true;
}

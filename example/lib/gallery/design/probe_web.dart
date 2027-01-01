import 'dart:js_interop';

@JS('lgScroll')
external set _scroll(JSNumber offset);

/// Lets a measurement in the browser read where the page is, as `window.lgScroll`.
void reportScroll(double offset) => _scroll = offset.toJS;

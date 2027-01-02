import 'dart:js_interop';

import 'memory.dart';

@JS('localStorage.getItem')
external JSString? _get(JSString key);

@JS('localStorage.setItem')
external void _set(JSString key, JSString value);

const String _key = 'liquid_glass_calendar';

/// The browser's storage, or memory if it is closed to us, as in some private windows.
class WebStore extends MemoryStore {
  bool _blocked = false;

  @override
  String? read() {
    try {
      return _get(_key.toJS)?.toDart ?? text;
    } on Object {
      _blocked = true;
      return text;
    }
  }

  @override
  void write(String text) {
    super.write(text);
    try {
      _set(_key.toJS, text.toJS);
    } on Object {
      _blocked = true;
    }
  }

  @override
  String get where => _blocked ? super.where : 'Saved in this browser';
}

CalendarStore platformStore() => WebStore();

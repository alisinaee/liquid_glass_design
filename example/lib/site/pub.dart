// `shared/pub.js` and `shared/newest.ts`: how often a package was downloaded.
// The content has the last known number, and pub.dev is asked for the one of
// this moment when somebody sees it. Its public API allows that from any page.
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'browser_back_stub.dart'
    if (dart.library.js_interop) 'browser_back_web.dart';

/// The numbers of this moment, as far as pub.dev has answered.
class PubNumbers extends ChangeNotifier {
  PubNumbers([Future<String?> Function(String url)? get])
    : _get = get ?? browserGet;
  final Future<String?> Function(String url) _get;
  final Map<String, int> _now = {};
  final Set<String> _asked = {};

  /// Null while there is no answer: then the stored number stays.
  int? of(String name) => _now[name];

  /// Asks once for each package.
  Future<void> ask(String name) async {
    if (!RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(name) || !_asked.add(name)) {
      return;
    }
    try {
      final body = await _get('https://pub.dev/api/packages/$name/score');
      if (body == null) return;
      final n = (jsonDecode(body) as Map)['downloadCount30Days'];
      if (n is! int || n <= 0) return;
      _now[name] = n;
      notifyListeners();
    } on Object {
      // Without an answer nothing is said.
    }
  }
}

final PubNumbers pubNumbers = PubNumbers();

/// 1204 is "1,204".
String exact(int n) => '$n'.replaceAll(RegExp(r'\B(?=(\d{3})+(?!\d))'), ',');

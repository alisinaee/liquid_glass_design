/// How the device leans, where a browser tells it.
///
/// [tiltNeedsAsk] is true where the user has to allow it, which [askTilt] does from a tap.
/// [listenTilt] calls with -1..1 to the side and towards the user, and gives back how to stop.
library;

export 'tilt_stub.dart' if (dart.library.js_interop) 'tilt_web.dart';

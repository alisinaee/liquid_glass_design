/// Where the calendar is kept between visits: localStorage on the web, a file on macOS and
/// iOS, and otherwise only in memory.
library;

export 'memory.dart';
export 'platform_memory.dart'
    if (dart.library.js_interop) 'platform_web.dart'
    if (dart.library.io) 'platform_io.dart';

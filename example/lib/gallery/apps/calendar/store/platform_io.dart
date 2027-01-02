import 'dart:io';

import 'memory.dart';

/// A file of its own. Without a plugin the folder comes from `HOME`, which on macOS and iOS
/// is the home of the app's own sandbox. If it cannot be written, memory has to do.
class FileStore extends MemoryStore {
  FileStore(this.path);

  final String path;
  bool _failed = false;

  @override
  String? read() {
    try {
      final File file = File(path);
      return file.existsSync() ? file.readAsStringSync() : text;
    } on FileSystemException {
      _failed = true;
      return text;
    }
  }

  @override
  void write(String text) {
    super.write(text);
    try {
      final File file = File(path);
      file.parent.createSync(recursive: true);
      // Written beside it and moved over it, so that it is never half there.
      final File next = File('$path.new')..writeAsStringSync(text);
      next.renameSync(path);
      _failed = false;
    } on FileSystemException {
      _failed = true;
    }
  }

  @override
  String get where => _failed ? super.where : 'Saved on this device';
}

CalendarStore platformStore() {
  final String? home = Platform.environment['HOME'];
  final bool apple = Platform.isMacOS || Platform.isIOS;
  // A test must never touch the files of whoever runs it.
  if (!apple ||
      home == null ||
      home.isEmpty ||
      Platform.environment.containsKey('FLUTTER_TEST')) {
    return MemoryStore();
  }
  return FileStore(
    '$home/Library/Application Support/GlassCalendar/calendar.json',
  );
}

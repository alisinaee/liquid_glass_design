/// A text kept under one name.
abstract class CalendarStore {
  /// The saved text, or null if nothing was saved.
  String? read();

  void write(String text);

  /// Where it goes, said to the user.
  String get where;
}

class MemoryStore implements CalendarStore {
  MemoryStore([this.text]);

  String? text;

  @override
  String? read() => text;

  @override
  void write(String text) => this.text = text;

  @override
  String get where => 'Kept until the app closes';
}

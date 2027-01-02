/// Glass Calendar: a calendar to live in, with the layout of a Mac in a wide window and that
/// of an iPhone in a narrow one.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../shared.dart';
import 'controller.dart';
import 'model/dates.dart';
import 'model/event.dart';
import 'store/store.dart';
import 'ui/host.dart';
import 'ui/mac.dart';
import 'ui/phone.dart';
import 'ui/style.dart';

export 'controller.dart' show CalView, CalendarController;
export 'store/store.dart';
export 'ui/mac.dart' show WindowChrome;

/// Below this width it is a phone.
const double phoneWidth = 700;

class CalendarApp extends StatefulWidget {
  const CalendarApp({
    super.key,
    this.store,
    this.now,
    this.chrome = WindowChrome.drawn,
    this.view = CalView.week,
  });

  /// Where the events are kept; the device's own if null.
  final CalendarStore? store;

  /// The clock, for tests.
  final DateTime Function()? now;

  /// Who draws the window of the wide layout.
  final WindowChrome chrome;

  final CalView view;

  @override
  State<CalendarApp> createState() => CalendarAppState();
}

class CalendarAppState extends State<CalendarApp> {
  late final CalendarController controller = CalendarController(
    store: widget.store,
    now: widget.now,
  )..view = widget.view;
  late final Host host = Host(controller);
  late final Listenable _all = Listenable.merge(<Listenable>[controller, host]);
  final TextEditingController _search = TextEditingController();
  final FocusNode _searchFocus = FocusNode(debugLabel: 'calendar search');
  final FocusNode _node = FocusNode(debugLabel: 'calendar');

  bool _wide = true;

  @override
  void initState() {
    super.initState();
    // The search bar keeps Escape to itself: it empties, then lets go. A Mac's empty
    // search closes once let go.
    _searchFocus.addListener(() {
      if (_wide &&
          !_searchFocus.hasFocus &&
          host.searching &&
          _search.text.isEmpty) {
        host.search(false);
        _node.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    host.dispose();
    controller.dispose();
    _search.dispose();
    _searchFocus.dispose();
    _node.dispose();
    super.dispose();
  }

  bool get _typing =>
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorStateOfType<EditableTextState>() !=
      null;

  void _closeTop() {
    final bool searching = host.searching;
    if (!host.back()) return;
    if (searching && !host.searching) _search.clear();
    _node.requestFocus();
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final LogicalKeyboardKey key = event.logicalKey;
    final HardwareKeyboard keys = HardwareKeyboard.instance;
    final bool command = keys.isMetaPressed || keys.isControlPressed;
    final bool shift = keys.isShiftPressed;
    final bool alt = keys.isAltPressed;
    const KeyEventResult done = KeyEventResult.handled;

    if (key == LogicalKeyboardKey.escape) {
      _closeTop();
      return done;
    }
    if (command) {
      if (key == LogicalKeyboardKey.keyF) {
        host.search(true);
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _searchFocus.requestFocus(),
        );
        return done;
      }
      if (key == LogicalKeyboardKey.enter && controller.draft != null) {
        host.save();
        _node.requestFocus();
        return done;
      }
      // The rest belongs to the text being written.
      if (_typing) return KeyEventResult.ignored;
      if (key == LogicalKeyboardKey.keyZ) {
        shift ? host.redo() : host.undo();
      } else if (key == LogicalKeyboardKey.keyY) {
        host.redo();
      } else if (key == LogicalKeyboardKey.keyN) {
        shift ? host.quickAdd() : host.compose();
      } else if (key == LogicalKeyboardKey.keyD &&
          controller.selectedOccurrence != null) {
        controller.duplicate(controller.selectedOccurrence!);
      } else if (_viewKeys.containsKey(key)) {
        host.zoom(controller.focus, _viewKeys[key]!);
      } else {
        return KeyEventResult.ignored;
      }
      return done;
    }
    if (_typing || host.dialog != null || host.contextMenu != null) {
      return KeyEventResult.ignored;
    }
    final Occurrence? chosen = controller.selectedOccurrence;
    if (alt && chosen != null && !chosen.allDay) {
      // The chosen event by keys: Alt moves it, with Shift it grows or shrinks.
      final int minutes = switch (key) {
        LogicalKeyboardKey.arrowUp => -15,
        LogicalKeyboardKey.arrowDown => 15,
        LogicalKeyboardKey.arrowLeft => -minutesPerDay,
        LogicalKeyboardKey.arrowRight => minutesPerDay,
        _ => 0,
      };
      if (minutes == 0) return KeyEventResult.ignored;
      final int start = shift ? chosen.start : chosen.start + minutes;
      final int end = chosen.end + minutes;
      if (end - start >= 15) host.reschedule(chosen, start, end);
      return done;
    }
    if ((key == LogicalKeyboardKey.delete ||
            key == LogicalKeyboardKey.backspace) &&
        chosen != null) {
      host.delete(chosen);
    } else if (key == LogicalKeyboardKey.enter &&
        chosen != null &&
        node.hasPrimaryFocus) {
      host.edit(chosen);
    } else if (key == LogicalKeyboardKey.keyT) {
      host.goToday();
    } else if (_letters.containsKey(key)) {
      host.zoom(controller.focus, _letters[key]!);
    } else if (key == LogicalKeyboardKey.arrowLeft && node.hasPrimaryFocus) {
      controller.step(-1);
    } else if (key == LogicalKeyboardKey.arrowRight && node.hasPrimaryFocus) {
      controller.step(1);
    } else {
      return KeyEventResult.ignored;
    }
    return done;
  }

  static final Map<LogicalKeyboardKey, CalView> _viewKeys =
      <LogicalKeyboardKey, CalView>{
        LogicalKeyboardKey.digit1: CalView.day,
        LogicalKeyboardKey.digit2: CalView.week,
        LogicalKeyboardKey.digit3: CalView.month,
        LogicalKeyboardKey.digit4: CalView.year,
      };

  static final Map<LogicalKeyboardKey, CalView> _letters =
      <LogicalKeyboardKey, CalView>{
        LogicalKeyboardKey.keyD: CalView.day,
        LogicalKeyboardKey.keyW: CalView.week,
        LogicalKeyboardKey.keyM: CalView.month,
        LogicalKeyboardKey.keyY: CalView.year,
        ..._viewKeys,
      };

  @override
  Widget build(BuildContext context) => AppSurface(
    brightness: Theme.of(context).brightness,
    child: _Family(
      child: Builder(
        builder: (BuildContext context) {
          final Style style = Style.of(context);
          return Focus(
            focusNode: _node,
            autofocus: true,
            onKeyEvent: _key,
            child: Listener(
              // Keys go to the calendar once something in it was touched.
              onPointerDown: (_) {
                if (!_node.hasFocus) _node.requestFocus();
              },
              child: Material(
                color: style.page,
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints room) =>
                      ListenableBuilder(
                        listenable: _all,
                        builder: (BuildContext context, _) =>
                            !(_wide = room.maxWidth >= phoneWidth)
                            ? PhoneLayout(
                                host: host,
                                searchField: _search,
                                searchFocus: _searchFocus,
                              )
                            : MacLayout(
                                host: host,
                                chrome: widget.chrome,
                                searchField: _search,
                                searchFocus: _searchFocus,
                              ),
                      ),
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}

// The kit's own controls write in the same family as the calendar.
class _Family extends StatelessWidget {
  const _Family({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    return AppleTheme(
      data: theme.copyWith(
        typography: AppleTypography.standard(
          fontFamily: 'Roboto',
          color: theme.colors.label,
        ),
      ),
      child: child,
    );
  }
}

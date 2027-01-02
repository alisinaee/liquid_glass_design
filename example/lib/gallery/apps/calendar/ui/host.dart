/// What the app does when a view asks, and what floats above both layouts: menus, dialogs,
/// the facts of an event and the note with "Undo". All of it lies inside the app, so that its
/// glass sees the calendar, and stays in the window it belongs to.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../controller.dart';
import '../model/book.dart';
import '../model/dates.dart';
import '../model/event.dart';
import 'common.dart';
import 'editor.dart';
import 'panels.dart';
import 'style.dart';

enum PhoneTab { month, day, agenda }

class Host extends ChangeNotifier implements CalendarActions {
  Host(this.controller);

  final CalendarController controller;

  /// The event whose facts are shown, and where it is on the screen.
  String? detail;
  Rect from = Rect.zero;

  (List<GlassMenuItem>, Offset)? contextMenu;
  Widget Function(BuildContext context)? dialog;
  Completer<Scope?>? _asking;

  /// A calendar dialog, quick add and the list of calendars.
  bool quick = false;
  bool calendars = false;

  String? toast;
  Timer? _toastTimer;

  PhoneTab tab = PhoneTab.month;
  bool searching = false;
  String query = '';

  /// Null follows the width of the window.
  bool? sidebar;

  /// Where the last change of view grew from.
  Offset? zoomFrom;
  bool zoomIn = true;

  bool _gone = false;

  void changed() {
    if (!_gone) notifyListeners();
  }

  @override
  void dispose() {
    _gone = true;
    _toastTimer?.cancel();
    _asking?.complete(null);
    _asking = null;
    super.dispose();
  }

  /// Closes the topmost thing; false if nothing was open.
  bool back() {
    if (contextMenu != null) {
      contextMenu = null;
    } else if (_asking != null) {
      answer(null);
    } else if (dialog != null) {
      dialog = null;
    } else if (quick) {
      quick = false;
    } else if (controller.draft != null) {
      controller.cancel();
    } else if (detail != null) {
      detail = null;
    } else if (calendars) {
      calendars = false;
    } else if (searching) {
      searching = false;
      query = '';
    } else if (controller.selected != null) {
      controller.select(null);
    } else {
      return false;
    }
    changed();
    return true;
  }

  void dismiss() {
    detail = null;
    contextMenu = null;
    quick = false;
    calendars = false;
    changed();
  }

  @override
  void open(Occurrence occurrence, Rect from) {
    controller.cancel();
    dismiss();
    controller.select(occurrence.key);
    detail = occurrence.key;
    this.from = from;
    changed();
  }

  @override
  void showMenu(List<GlassMenuItem> items, Offset at) {
    GlassMenuItem wrap(GlassMenuItem item) {
      if (item.section != null) {
        return GlassMenuItem.section(
          title: item.label.isEmpty ? null : item.label,
          items: item.section!.map(wrap).toList(),
        );
      }
      if (item.submenu != null) {
        return GlassMenuItem.submenu(
          label: item.label,
          icon: item.icon,
          items: item.submenu!.map(wrap).toList(),
        );
      }
      return GlassMenuItem(
        label: item.label,
        icon: item.icon,
        selected: item.selected,
        enabled: item.enabled,
        destructive: item.destructive,
        onSelected: () {
          contextMenu = null;
          changed();
          item.onSelected();
        },
      );
    }

    detail = null;
    contextMenu = (items.map(wrap).toList(), at);
    changed();
  }

  @override
  void menu(Occurrence occurrence, Offset at) {
    final CalEvent e = occurrence.event;
    showMenu(<GlassMenuItem>[
      GlassMenuItem(
        label: 'Edit',
        icon: const Icon(Icons.edit_outlined),
        onSelected: () => edit(occurrence),
      ),
      GlassMenuItem(
        label: 'Duplicate',
        icon: const Icon(Icons.content_copy_outlined),
        onSelected: () => controller.duplicate(occurrence),
      ),
      GlassMenuItem.submenu(
        label: 'Calendar',
        icon: const Icon(Icons.calendar_month_outlined),
        items: <GlassMenuItem>[
          for (final CalendarInfo c in controller.book.calendars)
            GlassMenuItem(
              label: c.name,
              selected: c.id == e.calendarId,
              onSelected: () => _recalendar(occurrence, c.id),
            ),
        ],
      ),
      GlassMenuItem(
        label: 'Delete',
        icon: const Icon(Icons.delete_outline_rounded),
        destructive: true,
        onSelected: () => delete(occurrence),
      ),
    ], at);
  }

  Future<void> _recalendar(Occurrence o, String calendar) async {
    final Scope? scope = o.event.repeat == null
        ? Scope.all
        : await askScope('Move to another calendar?');
    if (scope == null) return;
    controller.change(
      o,
      o.event.copyWith(calendarId: calendar, start: o.start, end: o.end),
      scope,
      'Change calendar',
    );
  }

  Future<Scope?> askScope(String title) {
    _asking?.complete(null);
    final Completer<Scope?> asking = _asking = Completer<Scope?>();
    detail = null;
    dialog = (BuildContext context) => GlassAlert<Scope>(
      title: title,
      message: 'Choose which events it is for.',
      autofocus: true,
      actions: const <GlassAlertAction<Scope>>[
        GlassAlertAction<Scope>(
          label: 'This event only',
          value: Scope.one,
          isDefault: true,
        ),
        GlassAlertAction<Scope>(label: 'All events', value: Scope.all),
        GlassAlertAction<Scope>(label: 'Cancel', role: GlassActionRole.cancel),
      ],
      onSelected: (GlassAlertAction<Scope>? action) => answer(action?.value),
    );
    changed();
    return asking.future;
  }

  void answer(Scope? scope) {
    final Completer<Scope?>? asking = _asking;
    _asking = null;
    dialog = null;
    changed();
    asking?.complete(scope);
  }

  void editCalendar(CalendarInfo? calendar) {
    dialog = (BuildContext context) => _DialogPanel(
      width: 300,
      child: CalendarForm(
        controller: controller,
        calendar: calendar,
        onDone: () {
          dialog = null;
          changed();
        },
      ),
    );
    changed();
  }

  void quickAdd() {
    controller.cancel();
    dismiss();
    quick = true;
    changed();
  }

  void closeQuick() {
    quick = false;
    changed();
  }

  @override
  Future<void> reschedule(Occurrence occurrence, int start, int end) async {
    final Scope? scope = occurrence.event.repeat == null
        ? Scope.all
        : await askScope('Move a repeating event?');
    if (scope == null) return;
    controller.change(
      occurrence,
      occurrence.event.copyWith(start: start, end: end),
      scope,
      'Move “${occurrence.event.name}”',
    );
  }

  @override
  void compose({int? start, int? end, bool allDay = false}) {
    dismiss();
    controller.compose(start: start, end: end, allDay: allDay);
  }

  @override
  Future<void> delete(Occurrence occurrence) async {
    detail = null;
    final Scope? scope = occurrence.event.repeat == null
        ? Scope.all
        : await askScope('Delete a repeating event?');
    if (scope == null) return;
    controller.delete(occurrence, scope);
    say('Deleted “${occurrence.event.name}”');
  }

  @override
  void edit(Occurrence occurrence) {
    dismiss();
    controller.edit(occurrence);
  }

  Future<void> save() => saveDraft(controller, askScope);

  void say(String message) {
    toast = message;
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(seconds: 5), () {
      toast = null;
      changed();
    });
    changed();
  }

  void undo() {
    toast = null;
    detail = null;
    controller.undo();
    changed();
  }

  void redo() {
    detail = null;
    controller.redo();
    changed();
  }

  @override
  void zoom(int day, CalView view, [Rect? from]) {
    zoomFrom = from?.center;
    zoomIn = view.index < controller.view.index;
    dismiss();
    if (view == CalView.day) tab = PhoneTab.day;
    controller.show(view, day: day);
    changed();
  }

  void setTab(PhoneTab next) {
    tab = next;
    zoomFrom = null;
    zoomIn = next == PhoneTab.day;
    dismiss();
  }

  void search(bool on) {
    searching = on;
    if (!on) query = '';
    dismiss();
  }

  void type(String text) {
    query = text;
    detail = null;
    changed();
  }

  void goToday() {
    controller.goToday();
    changed();
  }

  /// Goes to a search result and shows it.
  void reveal(Occurrence o, Rect where) {
    controller.remember(query);
    searching = false;
    query = '';
    if (controller.view == CalView.year) controller.view = CalView.month;
    controller.goTo(o.startDay);
    open(o, where);
  }

  /// What the menu of settings offers.
  List<GlassMenuItem> settings({required bool window}) => <GlassMenuItem>[
    GlassMenuItem.submenu(
      label: 'Week starts on',
      icon: const Icon(Icons.view_week_outlined),
      items: <GlassMenuItem>[
        for (final int day in <int>[
          DateTime.monday,
          DateTime.sunday,
          DateTime.saturday,
        ])
          GlassMenuItem(
            label: weekdayNames[day - 1],
            selected: controller.firstWeekday == day,
            onSelected: () => controller.settings(firstWeekday: day),
          ),
      ],
    ),
    GlassMenuItem(
      label: '24-hour time',
      selected: controller.use24h,
      onSelected: () => controller.settings(use24h: !controller.use24h),
    ),
    GlassMenuItem(
      label: 'Wallpaper tint',
      selected: controller.tinted,
      onSelected: () => controller.settings(tinted: !controller.tinted),
    ),
    GlassMenuItem.section(
      items: <GlassMenuItem>[
        GlassMenuItem(
          label: 'Undo',
          icon: const Icon(Icons.undo_rounded),
          enabled: controller.canUndo,
          onSelected: undo,
        ),
        GlassMenuItem(
          label: 'Redo',
          icon: const Icon(Icons.redo_rounded),
          enabled: controller.canRedo,
          onSelected: redo,
        ),
        GlassMenuItem(
          label: 'Reset demo data',
          icon: const Icon(Icons.restart_alt_rounded),
          onSelected: () {
            controller.reset();
            say('Demo data is back');
          },
        ),
      ],
    ),
    GlassMenuItem.section(
      title: controller.store.where,
      items: const <GlassMenuItem>[],
    ),
  ];
}

class _DialogPanel extends StatelessWidget {
  const _DialogPanel({required this.child, required this.width});

  final Widget child;
  final double width;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Appear(
      builder: (double t, Widget child) => GlassSurface(
        borderRadius: 26,
        padding: const EdgeInsets.all(18),
        presence: t,
        child: child,
      ),
      child: child,
    ),
  );
}

/// Brings a panel in: its glass by its presence, its content by fading, and it grows a
/// little from [alignment].
class Appear extends StatelessWidget {
  const Appear({
    super.key,
    required this.builder,
    required this.child,
    this.alignment = Alignment.center,
    this.from = 0.86,
  });

  final Widget Function(double presence, Widget child) builder;
  final Widget child;
  final Alignment alignment;
  final double from;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween<double>(begin: 0, end: 1),
    duration: motion(context, 340),
    curve: spring,
    builder: (BuildContext context, double t, _) {
      final double seen = t.clamp(0.0, 1.0);
      return Transform.scale(
        scale: from + (1 - from) * t,
        alignment: alignment,
        child: builder(seen, Opacity(opacity: seen, child: child)),
      );
    },
  );
}

/// The menu, the dialog and the note, above everything.
class Layers extends StatelessWidget {
  const Layers({super.key, required this.host, this.toastBottom = 20});

  final Host host;
  final double toastBottom;

  @override
  Widget build(BuildContext context) {
    final (List<GlassMenuItem>, Offset)? menu = host.contextMenu;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        if (host.toast case final String message)
          Positioned(
            left: 12,
            right: 12,
            bottom: toastBottom,
            child: Center(
              child: Semantics(
                liveRegion: true,
                child: GlassToast(
                  message: message,
                  actionLabel: host.controller.canUndo ? 'Undo' : null,
                  onAction: host.undo,
                ),
              ),
            ),
          ),
        if (menu != null) ...<Widget>[
          _barrier('Close menu', () {
            host.contextMenu = null;
            host.changed();
          }),
          Positioned.fill(
            child: Builder(
              builder: (BuildContext context) {
                final RenderObject? box = context
                    .findAncestorRenderObjectOfType<RenderStack>();
                final Offset at = box is RenderBox && box.attached
                    ? box.globalToLocal(menu.$2)
                    : menu.$2;
                return CustomSingleChildLayout(
                  delegate: _MenuPlace(at),
                  child: FocusScope(
                    autofocus: true,
                    child: Appear(
                      alignment: Alignment.topLeft,
                      builder: (double t, Widget child) => child,
                      child: SingleChildScrollView(
                        child: GlassContextMenu(items: menu.$1, width: 224),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
        if (host.dialog case final WidgetBuilder dialog) ...<Widget>[
          _barrier('Dialog', () => host.back(), dim: 0.35),
          Center(
            child: FocusScope(
              autofocus: true,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Builder(builder: dialog),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _barrier(String label, VoidCallback onTap, {double dim = 0}) =>
      Semantics(
        label: label,
        onTap: onTap,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: onTap,
          onSecondaryTap: onTap,
          child: ColoredBox(color: Colors.black.withValues(alpha: dim)),
        ),
      );
}

class _MenuPlace extends SingleChildLayoutDelegate {
  _MenuPlace(this.at);

  final Offset at;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(
        maxWidth: constraints.maxWidth - 16,
        maxHeight: constraints.maxHeight - 16,
      );

  @override
  Offset getPositionForChild(Size size, Size child) => Offset(
    at.dx.clamp(8, (size.width - child.width - 8).clamp(8, double.infinity)),
    at.dy.clamp(8, (size.height - child.height - 8).clamp(8, double.infinity)),
  );

  @override
  bool shouldRelayout(_MenuPlace old) => old.at != at;
}

/// A change of view as one movement: the new one grows out of where it was asked for, or
/// shrinks back into it.
class Zoom extends StatelessWidget {
  const Zoom({
    super.key,
    required this.id,
    required this.host,
    required this.child,
  });

  final Object id;
  final Host host;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Offset? from = host.zoomFrom;
    Alignment alignment = Alignment.center;
    final RenderObject? box = context.findRenderObject();
    if (from != null && box is RenderBox && box.attached && box.hasSize) {
      final Offset at = box.globalToLocal(from);
      alignment = Alignment(
        (at.dx / box.size.width * 2 - 1).clamp(-1.0, 1.0),
        (at.dy / box.size.height * 2 - 1).clamp(-1.0, 1.0),
      );
    }
    return ClipRect(
      child: AnimatedSwitcher(
        duration: motion(context, 420),
        switchInCurve: settle,
        switchOutCurve: settle.flipped,
        layoutBuilder: (Widget? current, List<Widget> previous) => Stack(
          fit: StackFit.expand,
          children: <Widget>[...previous, ?current],
        ),
        transitionBuilder: (Widget child, Animation<double> animation) {
          final bool incoming = child.key == ValueKey<Object>(id);
          final double far = host.zoomIn == incoming ? 0.86 : 1.14;
          // What leaves is gone early, so that two texts are not read through each other.
          return FadeTransition(
            opacity: incoming
                ? animation
                : CurvedAnimation(
                    parent: animation,
                    curve: const Interval(0.45, 1),
                  ),
            child: ScaleTransition(
              alignment: alignment,
              scale: animation.drive(Tween<double>(begin: far, end: 1)),
              child: IgnorePointer(
                ignoring: !incoming,
                child: ExcludeSemantics(excluding: !incoming, child: child),
              ),
            ),
          );
        },
        child: KeyedSubtree(key: ValueKey<Object>(id), child: child),
      ),
    );
  }
}

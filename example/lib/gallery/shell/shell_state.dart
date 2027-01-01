import 'package:flutter/material.dart';

/// What the bars of the shell need to know of the page that is shown.
@immutable
class PageInfo {
  const PageInfo({
    required this.title,
    required this.controller,
    this.deep = false,
    this.action,
  });

  final String title;

  /// Of the page's scroll view, which the bars follow.
  final ScrollController? controller;

  /// Whether there is a page above it to go back to.
  final bool deep;

  /// A button that floats above the tab bar.
  final Widget? action;
}

/// The page in front, and the part of it that is being read.
class ShellState {
  final ValueNotifier<PageInfo> page = ValueNotifier<PageInfo>(
    const PageInfo(title: '', controller: null),
  );

  /// The category that the catalog has scrolled to, for the sidebar.
  final ValueNotifier<String?> section = ValueNotifier<String?>(null);

  void dispose() {
    page.dispose();
    section.dispose();
  }
}

class ShellScope extends InheritedWidget {
  const ShellScope({super.key, required this.state, required super.child});

  final ShellState state;

  static ShellState? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ShellScope>()?.state;

  @override
  bool updateShouldNotify(ShellScope old) => old.state != state;
}

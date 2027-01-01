/// The scaffold of every page: one smooth scroll view that the bars of the shell follow.
library;

import 'dart:async';

import 'package:flutter/material.dart';
// Needed in older Flutter versions.
// ignore: unnecessary_import
import 'package:flutter/rendering.dart' show ScrollCacheExtent;

import '../design/scroll.dart';
import '../design/tokens.dart';
import '../shell/shell_state.dart';

/// The space at the top of a page, under the floating bar.
double pageTop(BuildContext context) => MediaQuery.paddingOf(context).top + 76;

/// A sliver with [child] in the middle of the content width.
Widget pageBox(
  BuildContext context,
  Widget child, {
  double maxWidth = Measure.content,
  double top = 0,
  double bottom = 0,
}) {
  final double edge = Screen.of(context).edge;
  return SliverToBoxAdapter(
    child: Padding(
      padding: EdgeInsets.fromLTRB(edge, top, edge, bottom),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    ),
  );
}

class SitePage extends StatefulWidget {
  const SitePage({
    super.key,
    required this.title,
    required this.slivers,
    this.deep = false,
    this.action,
    this.side,
    this.onScroll,
    this.bare = false,
  });

  final String title;
  final List<Widget> slivers;
  final bool deep;

  /// Floats above the tab bar.
  final Widget? action;

  /// A column that stays beside the content, such as the controls.
  final Widget? side;
  final ValueChanged<ScrollController>? onScroll;

  /// No bar floats above it, so it needs no room for one.
  final bool bare;

  @override
  State<SitePage> createState() => _SitePageState();
}

class _SitePageState extends State<SitePage> {
  late final SmoothScrollController _scroll = SmoothScrollController(
    debugLabel: pageScroll,
  );

  // How far beyond the screen the page is built. It starts with what shows, so that the
  // page is there at once, and then builds on while nothing moves.
  double _ahead = 0;
  static const double _step = 260;
  static const double _most = 9000;
  Timer? _next;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() => widget.onScroll?.call(_scroll));
    // After the page has come in.
    _next = Timer(Motion.page + const Duration(milliseconds: 80), _build);
  }

  void _build() {
    if (!mounted || _ahead >= _most) return;
    // Never during a scroll, and not behind another page.
    final bool busy =
        !(ModalRoute.isCurrentOf(context) ?? true) ||
        (_scroll.hasClients &&
            _scroll.positions.last.isScrollingNotifier.value);
    if (!busy) {
      final bool all =
          _scroll.hasClients &&
          _scroll.positions.last.extentAfter + _scroll.positions.last.pixels <
              _ahead;
      if (all) return;
      setState(() => _ahead += _step);
    }
    _next = Timer(Duration(milliseconds: busy ? 300 : 48), _build);
  }

  @override
  void dispose() {
    _next?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Only the page in front tells the bars who it is.
    if (ModalRoute.isCurrentOf(context) ?? true) {
      final ShellState? shell = ShellScope.maybeOf(context);
      final PageInfo info = PageInfo(
        title: widget.title,
        controller: _scroll,
        deep: widget.deep,
        action: widget.action,
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) shell?.page.value = info;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Shade shade = Shade.of(context);
    Widget view = ScrollKeys(
      controller: _scroll,
      child: CustomScrollView(
        controller: _scroll,
        scrollCacheExtent: ScrollCacheExtent.pixels(_ahead),
        slivers: <Widget>[
          SliverPadding(
            padding: EdgeInsets.only(
              top: widget.bare
                  ? MediaQuery.paddingOf(context).top + Gap.l
                  : pageTop(context),
            ),
          ),
          ...widget.slivers,
          SliverPadding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom + 120,
            ),
          ),
        ],
      ),
    );
    if (widget.side != null) {
      view = Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(child: view),
          widget.side!,
        ],
      );
    }
    return Title(
      title: widget.title.isEmpty
          ? 'Liquid Glass Design'
          : '${widget.title} · Liquid Glass Design',
      color: shade.accent,
      child: Material(type: MaterialType.transparency, child: view),
    );
  }
}

/// A heading of a part of a page.
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {super.key, this.note});

  final String title;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final Shade shade = Shade.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(header: true, child: Text(title, style: Type.h2(shade.ink))),
        if (note != null) ...<Widget>[
          const SizedBox(height: Gap.xxs),
          Text(note!, style: Type.body(shade.dim)),
        ],
      ],
    );
  }
}

/// A solid pane with a hairline around it.
class Pane extends StatelessWidget {
  const Pane({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Gap.l),
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Shade shade = Shade.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? shade.surface,
        borderRadius: BorderRadius.circular(Round.card),
        border: Border.all(color: shade.line),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

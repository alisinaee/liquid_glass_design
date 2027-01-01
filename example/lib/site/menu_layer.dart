// The menu is drawn by the rows behind. This only lays invisible links, which
// the keyboard and screen readers reach, on top of its titles.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'content.dart';
import 'look.dart';
import 'site_controller.dart';

typedef MenuTitle = ({
  int index,
  String label,
  Offset center,
  Size size,
  double angle,
});

class MenuLayer extends StatefulWidget {
  const MenuLayer({
    super.key,
    required this.controller,
    required this.content,
    required this.titles,
    required this.onPoint,
    this.laneAt,
  });

  /// The section whose lane is under a point of the screen. A finger may slide
  /// over the lanes, and the one it leaves from opens.
  final int? Function(Offset)? laneAt;

  final SiteController controller;
  final SiteContent content;

  /// Where the titles are drawn now; [MenuTitle.index] counts the sections.
  final List<MenuTitle> Function() titles;
  final void Function(int?) onPoint;

  @override
  State<MenuLayer> createState() => _MenuLayerState();
}

class _MenuLayerState extends State<MenuLayer> {
  final _nodes = List.generate(
    SiteScene.sections.length,
    (_) => FocusNode(debugLabel: 'menu'),
  );
  List<MenuTitle> _titles = const [];
  bool _waiting = false;

  /// When a finger last opened a lane: the tap of the same touch says nothing.
  bool _slid = false;

  void _point(PointerEvent e) {
    if (e.kind == PointerDeviceKind.mouse) return;
    _slid = false;
    widget.onPoint(widget.laneAt?.call(e.position));
  }

  void _lift(PointerUpEvent e) {
    if (e.kind == PointerDeviceKind.mouse) return;
    final lane = widget.laneAt?.call(e.position);
    widget.onPoint(null);
    if (lane == null) return;
    _slid = true;
    widget.controller.open(SiteScene.sections[lane]);
  }

  void _close() {
    if (!_slid) widget.controller.closeMenu();
  }

  @override
  void dispose() {
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  /// Follows the rows, frame by frame, as long as something draws them.
  void _follow() {
    if (_waiting) return;
    _waiting = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _waiting = false;
      if (!mounted || widget.controller.scene != SiteScene.menu) return;
      final next = widget.titles();
      // By value: as text all positions are the same in a release build.
      if (!listEquals(next, _titles)) {
        setState(() => _titles = next);
      } else {
        _follow();
      }
    });
  }

  KeyEventResult _key(int i, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    final step =
        k == LogicalKeyboardKey.arrowDown || k == LogicalKeyboardKey.arrowRight
        ? 1
        : k == LogicalKeyboardKey.arrowUp || k == LogicalKeyboardKey.arrowLeft
        ? -1
        : 0;
    if (step == 0) return KeyEventResult.ignored;
    _nodes[(i + step) % _nodes.length].requestFocus();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) {
      if (widget.controller.scene != SiteScene.menu) {
        _titles = const [];
        return const SizedBox.shrink();
      }
      _follow();
      return Semantics(
        container: true,
        label: 'Sections',
        explicitChildNodes: true,
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: _point,
          onPointerMove: _point,
          onPointerUp: _lift,
          onPointerCancel: (_) => widget.onPoint(null),
          child: Stack(
            children: [
              // Anywhere else closes the menu.
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTap: _close,
                ),
              ),
              for (final t in _titles) _link(t),
            ],
          ),
        ),
      );
    },
  );

  Widget _link(MenuTitle t) {
    final i = t.index.clamp(0, SiteScene.sections.length - 1);
    final scene = SiteScene.sections[i];
    void open() {
      if (_slid) return;
      widget.onPoint(null);
      widget.controller.open(scene);
    }

    // The link is the whole lane, not only its word, as far as the screen goes.
    final window = MediaQuery.sizeOf(context);
    final long = 3.0 * math.max(window.width, window.height);
    return Positioned(
      key: ValueKey(i),
      left: t.center.dx - long / 2,
      top: t.center.dy - t.size.height / 2,
      width: long,
      height: t.size.height,
      child: Transform.rotate(
        angle: t.angle,
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: (_, e) => _key(i, e),
          child: _MenuLink(
            node: _nodes[i],
            label: t.label,
            url: '/${scene.name}',
            onTap: open,
            onPoint: (on) => widget.onPoint(on ? i : null),
          ),
        ),
      ),
    );
  }
}

class _MenuLink extends StatefulWidget {
  const _MenuLink({
    required this.node,
    required this.label,
    required this.url,
    required this.onTap,
    required this.onPoint,
  });
  final FocusNode node;
  final String label, url;
  final VoidCallback onTap;
  final ValueChanged<bool> onPoint;

  @override
  State<_MenuLink> createState() => _MenuLinkState();
}

class _MenuLinkState extends State<_MenuLink> {
  bool _ring = false;

  @override
  Widget build(BuildContext context) => Semantics(
    link: true,
    linkUrl: Uri.parse(widget.url),
    label: widget.label,
    onTap: widget.onTap,
    child: FocusableActionDetector(
      focusNode: widget.node,
      mouseCursor: SystemMouseCursors.click,
      onShowFocusHighlight: (v) => setState(() => _ring = v),
      onShowHoverHighlight: widget.onPoint,
      onFocusChange: widget.onPoint,
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) => widget.onTap(),
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapDown: (_) => widget.onPoint(true),
        onTap: widget.onTap,
        // The ring stays 10 px inside the lane.
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: _ring ? Border.all(color: kInk, width: 4) : null,
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    ),
  );
}

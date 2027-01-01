// The list of a section, with one highlight that slides between its rows.
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'icons.dart';
import 'look.dart';
import 'section.dart';
import 'widgets.dart';

class RowData {
  const RowData({
    required this.key,
    required this.title,
    required this.sub,
    required this.picture,
    required this.url,
    this.meta,
  });

  final String key, title, sub, url;
  final Widget Function(double size) picture;

  /// Right side: [current] is the open row, drawn black on white.
  final Widget? Function(bool current)? meta;
}

class SiteList extends StatefulWidget {
  const SiteList(
    this.box, {
    super.key,
    required this.rows,
    required this.current,
    required this.onSelect,
    this.line,
  });
  final BoxCtx box;
  final List<RowData> rows;

  /// The open entry.
  final String current;
  final ValueChanged<String> onSelect;
  final Liner? line;

  @override
  State<SiteList> createState() => _SiteListState();
}

class _SiteListState extends State<SiteList>
    with SingleTickerProviderStateMixin {
  final _list = GlobalKey();
  final _rows = <String, GlobalKey>{};
  final _nodes = <String, FocusNode>{};
  late final _slide = AnimationController.unbounded(vsync: this);
  Rect? _thumb, _from;
  String? _shown;

  @override
  void dispose() {
    _slide.dispose();
    for (final n in _nodes.values) {
      n.dispose();
    }
    super.dispose();
  }

  void _measure() {
    if (!mounted) return;
    final list = _list.currentContext?.findRenderObject() as RenderBox?;
    final row =
        _rows[widget.current]?.currentContext?.findRenderObject() as RenderBox?;
    if (list == null || row == null || !row.hasSize) return;
    // Where it rests, without the way it is still coming.
    var at = Offset.zero;
    for (RenderObject o = row; o != list; o = o.parent!) {
      final data = o.parentData;
      if (data is BoxParentData) at += data.offset;
    }
    final next = at & row.size;
    if (next == _thumb && _shown == widget.current) return;
    final moved = _shown != null && _shown != widget.current;
    setState(() {
      _from = moved && _thumb != null
          ? Rect.lerp(_from ?? _thumb, _thumb, _slide.value)
          : null;
      _thumb = next;
      _shown = widget.current;
    });
    if (moved && !calmOf(context)) {
      // The plate swings into its place, as `--spring` does.
      _slide.value = 0;
      _slide.animateWith(
        SpringSimulation(
          SpringDescription.withDampingRatio(
            mass: 1,
            stiffness: 230,
            ratio: .52,
          ),
          0,
          1,
          0,
        ),
      );
      Scrollable.ensureVisible(
        _rows[widget.current]!.currentContext!,
        duration: const Duration(milliseconds: 300),
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
      Scrollable.ensureVisible(
        _rows[widget.current]!.currentContext!,
        duration: const Duration(milliseconds: 300),
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      );
    } else {
      _slide.value = 1;
    }
  }

  KeyEventResult _key(int i, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    final step = e.logicalKey == LogicalKeyboardKey.arrowDown
        ? 1
        : e.logicalKey == LogicalKeyboardKey.arrowUp
        ? -1
        : 0;
    if (step == 0) return KeyEventResult.ignored;
    final next = i + step;
    if (next >= 0 && next < widget.rows.length) {
      final key = widget.rows[next].key;
      _nodes[key]?.requestFocus();
      if (widget.box.look.wide) widget.onSelect(key);
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final box = widget.box;
    final look = box.look;
    final wide = look.wide;
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    final margin = box.pad - 12;
    return _Bleed(
      by: margin,
      child: Stack(
        key: _list,
        children: [
          if (wide && _thumb != null)
            AnimatedBuilder(
              animation: _slide,
              builder: (context, _) {
                final r = _from == null
                    ? _thumb!
                    : Rect.lerp(_from, _thumb, _slide.value)!;
                return Positioned.fromRect(
                  rect: r,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: kWhite,
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                  ),
                );
              },
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, r) in widget.rows.indexed)
                _wrap(
                  KeyedSubtree(
                    key: _rows.putIfAbsent(r.key, GlobalKey.new),
                    child: _row(context, i, r),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _wrap(Widget row) => widget.line?.call(row) ?? row;

  Widget _row(BuildContext context, int i, RowData r) {
    final box = widget.box;
    final look = box.look;
    final wide = look.wide;
    final on = wide && r.key == widget.current;
    final sub = box.u * .875 * look.n('noteSize', 100) / 100;
    final meta = box.width <= 330 ? null : r.meta?.call(on);
    return Tap(
      focusNode: _nodes.putIfAbsent(r.key, FocusNode.new),
      url: r.url,
      onTap: () => widget.onSelect(r.key),
      onKey: (e) => _key(i, e),
      selected: r.key == widget.current,
      radius: 22,
      ringOffset: -3,
      builder: (context, s) {
        final ink = on ? kBlack : kInk;
        final ink2 = on ? kBlack : kInk2;
        return Container(
          constraints: BoxConstraints(minHeight: box.u * (wide ? 3.625 : 4)),
          padding: wide
              ? EdgeInsets.fromLTRB(
                  box.u * .75,
                  box.u * .5,
                  box.u * 1.125,
                  box.u * .5,
                )
              : EdgeInsets.symmetric(
                  horizontal: box.u * .75,
                  vertical: box.u * .625,
                ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: !on && (s.hovered || s.pressed)
                  ? kLine
                  : const Color(0x00000000),
              width: 1.5,
              strokeAlign: BorderSide.strokeAlignInside,
            ),
          ),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: ink, shadows: on ? const [] : kHalo),
            child: Row(
              children: [
                r.picture(box.u * 2.5),
                SizedBox(width: box.u * .875),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Balanced(
                        child: Text(
                          whole(r.title),
                          style: look.body(
                            box.u,
                            weight: look.wBold,
                            height: 1.25,
                            spacing: -.01,
                            color: ink,
                          ),
                        ),
                      ),
                      if (r.sub.isNotEmpty)
                        Text(
                          r.sub,
                          style: look.body(sub, height: 1.35, color: ink2),
                        ),
                    ],
                  ),
                ),
                if (meta != null) ...[
                  SizedBox(width: box.u * .875),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: box.width * .34),
                    child: DefaultTextStyle.merge(
                      style: look.body(sub, height: 1.35, color: ink2),
                      child: meta,
                    ),
                  ),
                ],
                if (!wide) ...[
                  SizedBox(width: box.u * .875),
                  SiteIcon('next', size: box.u * 1.1, opacity: .5),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// `margin: 0 -24px`
class _Bleed extends SingleChildRenderObjectWidget {
  const _Bleed({required this.by, super.child});
  final double by;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBleed(by);

  @override
  void updateRenderObject(BuildContext context, _RenderBleed o) => o
    ..by = by
    ..markNeedsLayout();
}

class _RenderBleed extends RenderShiftedBox {
  _RenderBleed(this.by) : super(null);
  double by;

  @override
  void performLayout() {
    final width = constraints.maxWidth + by * 2;
    child!.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
    (child!.parentData! as BoxParentData).offset = Offset(-by, 0);
    size = constraints.constrain(
      Size(constraints.maxWidth, child!.size.height),
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    // The parts beyond its own width can be pressed too.
    if (position.dy < 0 || position.dy > size.height) return false;
    if (!hitTestChildren(result, position: position)) return false;
    result.add(BoxHitTestEntry(this, position));
    return true;
  }
}

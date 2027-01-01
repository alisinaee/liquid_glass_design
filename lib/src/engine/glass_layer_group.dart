import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'glass_light.dart';
import 'glass_render.dart';
import 'glass_renderer_tier.dart';

/// What the glass below a [GlassLayerGroup] has in common.
@immutable
class GlassLayerGroupData {
  /// Creates the data of a group.
  const GlassLayerGroupData({this.tierPolicy, this.light});

  /// How the glass of the group picks its renderer.
  final GlassTierPolicy? tierPolicy;

  /// The light that falls on all glass of the group.
  final GlassLight? light;

  @override
  bool operator ==(Object other) =>
      other is GlassLayerGroupData && other.tierPolicy == tierPolicy && other.light == light;

  @override
  int get hashCode => Object.hash(tierPolicy, light);
}

class _GroupScope extends InheritedWidget {
  const _GroupScope({required this.data, required this.group, required super.child});

  final GlassLayerGroupData data;
  final GlassGroup group;

  @override
  bool updateShouldNotify(_GroupScope old) => old.data != data || old.group != group;
}

/// Holds pieces of glass that belong together, such as two panes and a dock.
///
/// They share one [light], and all their shadows are drawn before the first of them. So they
/// darken what lies behind the group and never a neighbour.
///
/// Their glass also shares copies of the screen, which is much faster than a copy for each
/// piece. Pieces that are painted one after the other without lying on each other share one,
/// taken when the first of them is drawn. A piece that lies on one of them starts the next copy,
/// so it still shows it. But something else that is painted between two pieces that share, such
/// as a card that only the later one floats over, is not in their copy. Turn [shareBackdrop] off
/// for such a group.
class GlassLayerGroup extends StatefulWidget {
  /// Creates a group of glass.
  const GlassLayerGroup({
    super.key,
    this.tierPolicy,
    this.light,
    this.shareBackdrop = true,
    required this.child,
  });

  /// Whether the glass of the group reads one shared copy of the screen behind it.
  final bool shareBackdrop;

  /// How the glass of the group picks its renderer.
  final GlassTierPolicy? tierPolicy;

  /// The light for the whole group. Without it every piece uses the angle of its own look.
  final GlassLight? light;

  /// The widgets with the glass.
  final Widget child;

  /// What the glass around [context] has in common, or `null` outside of a group.
  static GlassLayerGroupData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_GroupScope>()?.data;

  /// What the glass around [context] has in common.
  static GlassLayerGroupData of(BuildContext context) {
    final GlassLayerGroupData? data = maybeOf(context);
    assert(data != null, 'No GlassLayerGroup found in context.');
    return data!;
  }

  @override
  State<GlassLayerGroup> createState() => _GlassLayerGroupState();
}

/// The render side of the group around [context].
GlassGroup? glassGroupOf(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<_GroupScope>()?.group;

class _GlassLayerGroupState extends State<GlassLayerGroup> with SingleTickerProviderStateMixin {
  final GlassGroup _group = GlassGroup();
  late final Ticker _ticker;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _group.shareBackdrop = widget.shareBackdrop;
    _ticker = createTicker((Duration now) {
      widget.light?.step(((now - _last).inMicroseconds / 1e6).clamp(0.0, 0.05));
      _last = now;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _turn();
  }

  @override
  void didUpdateWidget(GlassLayerGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.shareBackdrop != widget.shareBackdrop) {
      _group
        ..shareBackdrop = widget.shareBackdrop
        ..repaint();
    }
    _turn();
  }

  // Light that goes round needs frames. They redraw the glass by themselves.
  void _turn() {
    final bool moves =
        (widget.light?.spin ?? 0) != 0 && !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    if (moves == _ticker.isActive) return;
    _last = Duration.zero;
    moves ? _ticker.start() : _ticker.stop();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _GroupScope(
    data: GlassLayerGroupData(tierPolicy: widget.tierPolicy, light: widget.light),
    group: _group,
    child: _Group(_group, child: widget.child),
  );
}

class _Group extends SingleChildRenderObjectWidget {
  const _Group(this.group, {required super.child});

  final GlassGroup group;

  @override
  RenderGlassGroup createRenderObject(BuildContext context) => RenderGlassGroup(group);
}

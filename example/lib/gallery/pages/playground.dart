/// The playground: a studio for the glass. A large stage with the glass to take hold of, an
/// inspector with every value of it, and an address that holds what is shown.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../design/tokens.dart';
import '../shell/nav.dart';
import '../shell/shell_state.dart';
import '../studio/inspector.dart';
import '../studio/model.dart';
import '../studio/stage.dart';
import '../studio/state.dart';

class PlaygroundPage extends StatefulWidget {
  const PlaygroundPage(this.uri, {super.key});

  /// `/playground` with what is to be shown.
  final Uri uri;

  @override
  State<PlaygroundPage> createState() => _PlaygroundPageState();
}

class _PlaygroundPageState extends State<PlaygroundPage>
    with TickerProviderStateMixin {
  late final StudioModel _model = StudioModel(
    StudioState.fromQuery(widget.uri.queryParameters),
    vsync: this,
  );
  final ValueNotifier<StudioTab> _tab = ValueNotifier<StudioTab>(
    StudioTab.looks,
  );
  final ValueNotifier<EdgeInsets> _insets = ValueNotifier<EdgeInsets>(
    EdgeInsets.zero,
  );
  final FocusNode _focus = FocusNode(debugLabel: 'studio');

  // The height of the sheet of a phone.
  late final AnimationController _sheet = AnimationController.unbounded(
    vsync: this,
  );
  List<double> _detents = const <double>[284, 380, 460];
  int _detent = 0;

  Timer? _writing;
  String? _written;

  @override
  void initState() {
    super.initState();
    _model.addListener(_writeLater);
  }

  @override
  void didUpdateWidget(PlaygroundPage old) {
    super.didUpdateWidget(old);
    final String now = widget.uri.toString();
    if (widget.uri != old.uri && now != _written) {
      _model.open(StudioState.fromQuery(widget.uri.queryParameters));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _model.calm = Motion.calm(context);
    if (ModalRoute.isCurrentOf(context) ?? true) {
      final ShellState? shell = ShellScope.maybeOf(context);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          shell?.page.value = const PageInfo(
            title: 'Playground',
            controller: null,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _writing?.cancel();
    _model
      ..removeListener(_writeLater)
      ..dispose();
    _tab.dispose();
    _insets.dispose();
    _focus.dispose();
    _sheet.dispose();
    super.dispose();
  }

  String _address() {
    final String address = _model.state.address;
    if (Theme.of(context).brightness == Brightness.dark) return address;
    return '$address${address.contains('?') ? '&' : '?'}theme=light';
  }

  // Not in every frame of a drag: once it rests.
  void _writeLater() {
    _writing?.cancel();
    _writing = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      final SiteRouting routing = SiteNav.of(context);
      if (routing.location.path != '/playground') return;
      final String address = _address();
      if (Uri.parse(address) == routing.location) return;
      _written = address;
      routing.replace(context, address);
    });
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final HardwareKeyboard keys = HardwareKeyboard.instance;
    final LogicalKeyboardKey key = event.logicalKey;
    if (keys.isMetaPressed || keys.isControlPressed) {
      if (key == LogicalKeyboardKey.keyZ) {
        keys.isShiftPressed ? _model.redo() : _model.undo();
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.keyY) {
        _model.redo();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    // With nothing else chosen, the arrows move the chosen glass.
    if (!node.hasPrimaryFocus) return KeyEventResult.ignored;
    final double step = keys.isShiftPressed ? 40 : 8;
    final Offset? by = <LogicalKeyboardKey, Offset>{
      LogicalKeyboardKey.arrowLeft: Offset(-step, 0),
      LogicalKeyboardKey.arrowRight: Offset(step, 0),
      LogicalKeyboardKey.arrowUp: Offset(0, -step),
      LogicalKeyboardKey.arrowDown: Offset(0, step),
    }[key];
    if (by == null) return KeyEventResult.ignored;
    final Piece p = _model.piece;
    _model.setPiece(p.copyWith(x: p.x + by.dx, y: p.y + by.dy));
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final Shade shade = Shade.of(context);
    return Title(
      title: 'Playground · Liquid Glass Design',
      color: shade.accent,
      child: Focus(
        focusNode: _focus,
        autofocus: true,
        onKeyEvent: _key,
        child: Material(
          type: MaterialType.transparency,
          child: Listener(
            // A finger that lets go ends a step of the history.
            onPointerUp: (_) => Timer.run(() {
              if (mounted) _model.commit();
            }),
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints room) {
                final Size size = room.biggest;
                final bool side =
                    size.width >= 860 ||
                    (size.width > size.height && size.width >= 640);
                return side ? _beside(context, size) : _stacked(context, size);
              },
            ),
          ),
        ),
      ),
    );
  }

  // The solid ground of the inspector: the kit's glass as a plain surface.
  Widget _solid(BuildContext context, Widget child) {
    final Shade shade = Shade.of(context);
    final AppleThemeData theme = AppleTheme.of(context);
    return AppleTheme(
      data: theme.copyWith(
        colors: theme.colors.copyWith(elevatedBackground: shade.surface),
      ),
      child: DefaultTextStyle.merge(
        style: type(13, color: shade.ink),
        child: child,
      ),
    );
  }

  static const GlassTierPolicy _opaque = GlassTierPolicy(
    forcedTier: GlassRendererTier.accessible,
  );

  Widget _stage(BuildContext context, {double? toolbarTop}) => Semantics(
    container: true,
    label: 'Stage',
    explicitChildNodes: true,
    child: RepaintBoundary(
      child: StudioStage(
        model: _model,
        handles: _tab,
        insets: _insets,
        toolbarTop: toolbarTop,
      ),
    ),
  );

  Widget _beside(BuildContext context, Size size) {
    final Screen screen = Screen.of(context);
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final double top = screen.wide ? Gap.xs : safe.top + 68;
    final double bottom = screen.wide ? Gap.xs : safe.bottom + 88;
    final double inspector = (size.width * 0.32).clamp(300.0, 400.0);
    _insets.value = const EdgeInsets.fromLTRB(16, 16, 16, 108);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              screen.wide ? 0 : Gap.xs,
              top,
              Gap.xs,
              bottom,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Round.stage),
              child: _stage(context),
            ),
          ),
        ),
        SizedBox(
          width: inspector,
          child: Padding(
            // Under the buttons at the top right.
            padding: EdgeInsets.fromLTRB(
              0,
              screen.wide ? safe.top + 68 : top,
              Gap.xs,
              bottom,
            ),
            child: _solid(
              context,
              GlassSidebar(
                width: inspector,
                padding: const EdgeInsets.all(Gap.s),
                borderRadius: Round.stage,
                tierPolicy: _opaque,
                child: Inspector(
                  model: _model,
                  tab: _tab,
                  address: _address,
                  phone: false,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _settle(int detent, [double velocity = 0]) {
    _detent = detent.clamp(0, _detents.length - 1);
    final double to = _detents[_detent];
    if (Motion.calm(context)) {
      _sheet.value = to;
    } else {
      _sheet.animateWith(
        Motion.standard.run(_sheet.value, to, velocity: velocity),
      );
    }
  }

  void _dragEnd(DragEndDetails d) {
    final double v = -(d.primaryVelocity ?? 0);
    final double at = _sheet.value + v * 0.15;
    int nearest = 0;
    for (int i = 1; i < _detents.length; i++) {
      if ((at - _detents[i]).abs() < (at - _detents[nearest]).abs()) {
        nearest = i;
      }
    }
    _settle(nearest, v);
  }

  Widget _draggable(Widget child) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    excludeFromSemantics: true,
    onVerticalDragUpdate: (DragUpdateDetails d) {
      _sheet
        ..stop()
        ..value = (_sheet.value - d.delta.dy).clamp(
          _detents.first,
          _detents.last,
        );
    },
    onVerticalDragEnd: _dragEnd,
    child: child,
  );

  Widget _stacked(BuildContext context, Size size) {
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final double toolbarTop = safe.top + 64;
    // The toolbar has two rows.
    final double under = toolbarTop + 92;
    final double bottom = safe.bottom + 84;
    // Room for the tabs, a strip of looks and the actions; less on a short screen.
    final double peek = math.max(168, math.min(284, size.height * 0.36));
    final double large = math.max(
      peek,
      math.min(size.height * 0.64, size.height - bottom - under - 60),
    );
    final double mid = (peek + large) / 2;
    final List<double> detents = <double>[peek, mid, large];
    if (_sheet.value == 0 || detents.toString() != _detents.toString()) {
      _detents = detents;
      _sheet.value = detents[_detent];
    }
    void place() => _insets.value = EdgeInsets.fromLTRB(
      12,
      under + 8,
      12,
      bottom + _sheet.value + 8,
    );
    place();
    return AnimatedBuilder(
      animation: _sheet,
      child: _stage(context, toolbarTop: toolbarTop),
      builder: (BuildContext context, Widget? stage) {
        place();
        return Stack(
          children: <Widget>[
            Positioned.fill(child: stage!),
            Positioned(
              left: Gap.xs,
              right: Gap.xs,
              bottom: bottom,
              height: _sheet.value.clamp(peek, large + 24),
              child: _solid(context, _phoneSheet(context)),
            ),
          ],
        );
      },
    );
  }

  Widget? _held;

  Widget _phoneSheet(BuildContext context) {
    // The same widget while the sheet is dragged, so that nothing in it is built again.
    final Widget content = _held ??= Inspector(
      model: _model,
      tab: _tab,
      address: _address,
      phone: true,
      dragHandle: _draggable,
    );
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        GlassSheet(tierPolicy: _opaque, child: content),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 36,
          child: Semantics(
            slider: true,
            label: 'Height of the inspector',
            value: const <String>['Small', 'Half', 'Large'][_detent],
            increasedValue: 'Taller',
            decreasedValue: 'Shorter',
            onIncrease: () => _settle(_detent + 1),
            onDecrease: () => _settle(_detent - 1),
            child: Focus(
              onKeyEvent: (_, KeyEvent e) {
                if (e is KeyUpEvent) return KeyEventResult.ignored;
                if (e.logicalKey == LogicalKeyboardKey.arrowUp) {
                  _settle(_detent + 1);
                } else if (e.logicalKey == LogicalKeyboardKey.arrowDown) {
                  _settle(_detent - 1);
                } else {
                  return KeyEventResult.ignored;
                }
                return KeyEventResult.handled;
              },
              child: _draggable(
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTap: () => _settle((_detent + 1) % 3),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The state of the studio as it is changed: by hand, by a look that it glides to, and back
/// and forth through its history.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../design/tokens.dart';
import 'state.dart';

class StudioModel extends ChangeNotifier {
  StudioModel(StudioState state, {required TickerProvider vsync})
    : _state = state,
      _kept = state {
    _glide = AnimationController.unbounded(vsync: vsync)..addListener(_step);
  }

  /// A change is one step of the history once it has rested this long.
  static const Duration rest = Duration(milliseconds: 400);
  static const int _most = 100;

  StudioState _state;
  StudioState get state => _state;

  /// The state that the history holds now.
  StudioState _kept;
  final List<StudioState> _past = <StudioState>[];
  final List<StudioState> _future = <StudioState>[];
  Timer? _timer;
  late final AnimationController _glide;
  StudioState? _from;
  StudioState? _to;
  int _selected = 0;

  /// With animations turned off nothing glides.
  bool calm = false;

  bool get canUndo => _past.isNotEmpty || (_to == null && _state != _kept);
  bool get canRedo => _future.isNotEmpty;

  /// The glass that the keys move and the size controls change.
  int get selected => _selected.clamp(0, _state.pieces.length - 1);

  set selected(int i) {
    if (i == _selected) return;
    _selected = i;
    notifyListeners();
  }

  Piece get piece => _state.pieces[selected];

  /// Takes over what the hand does, at once.
  void change(StudioState next) {
    _halt();
    if (next == _state) return;
    _state = next;
    _timer?.cancel();
    _timer = Timer(rest, commit);
    notifyListeners();
  }

  void setPiece(Piece p) => change(_state.withPiece(selected, p));

  /// Makes what is shown one step of the history.
  void commit() {
    _timer?.cancel();
    if (_to != null || _state == _kept) return;
    _push(_kept);
    _kept = _state;
    notifyListeners();
  }

  void _push(StudioState s) {
    _past.add(s);
    if (_past.length > _most) _past.removeAt(0);
    _future.clear();
  }

  /// One step of the history to a look that it glides to.
  void go(StudioState to) {
    commit();
    if (to == _kept && _to == null) return;
    _push(_kept);
    _kept = to;
    _move(to);
  }

  void apply(Preset p) => go(_state.withPreset(p));

  void reset() => go(StudioState.initial());

  void undo() {
    commit();
    if (_past.isEmpty) return;
    _future.add(_kept);
    _kept = _past.removeLast();
    _move(_kept);
  }

  void redo() {
    commit();
    if (_future.isEmpty) return;
    _past.add(_kept);
    _kept = _future.removeLast();
    _move(_kept);
  }

  /// Shows [to] at once, as a new start: an address that was opened.
  void open(StudioState to) {
    _halt();
    if (to == _state) return;
    commit();
    _push(_kept);
    _state = _kept = to;
    notifyListeners();
  }

  void _move(StudioState to) {
    _from = _state;
    _to = to;
    if (calm) {
      _halt(finish: true);
      return;
    }
    _glide
      ..stop()
      ..value = 0;
    _glide
        .animateWith(Motion.hero.run(0, 1))
        .whenComplete(() => _halt(finish: true));
    notifyListeners();
  }

  void _halt({bool finish = false}) {
    final StudioState? to = _to;
    if (to == null) return;
    _from = _to = null;
    _glide.stop();
    if (finish) {
      _state = to;
      notifyListeners();
    }
  }

  void _step() {
    final StudioState? from = _from;
    final StudioState? to = _to;
    if (from == null || to == null) return;
    _state = between(from, to, _glide.value);
    notifyListeners();
  }

  /// The way from [a] to [b]: numbers and colours slide, the rest is that of [b].
  static StudioState between(StudioState a, StudioState b, double t) {
    GlassOpticalSpec spec = GlassOpticalSpec.lerp(a.spec, b.spec, t);
    // The short way round for the light.
    final double turn =
        (b.spec.lightAngleDegrees - a.spec.lightAngleDegrees + 540) % 360 - 180;
    spec = spec.copyWith(
      lightAngleDegrees: (a.spec.lightAngleDegrees + turn * t) % 360,
    );
    Color colour(int c, int other) =>
        c != 0 ? Color(c) : Color(other).withValues(alpha: 0);
    return b.copyWith(
      spec: spec,
      radius: a.radius + (b.radius - a.radius) * t,
      tint: a.tint == 0 && b.tint == 0
          ? 0
          : Color.lerp(
              colour(a.tint, b.tint),
              colour(b.tint, a.tint),
              t.clamp(0, 1),
            )!.toARGB32(),
      spacing: a.spacing + (b.spacing - a.spacing) * t,
      pieces: <Piece>[
        for (int i = 0; i < b.pieces.length; i++)
          i < a.pieces.length
              ? Piece.lerp(a.pieces[i], b.pieces[i], t)
              : b.pieces[i],
      ],
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _glide.dispose();
    super.dispose();
  }
}

/// Builds again only when what [select] takes from [model] changes.
class Select<T> extends StatefulWidget {
  const Select({
    super.key,
    required this.model,
    required this.select,
    required this.builder,
  });

  final Listenable model;
  final T Function() select;
  final Widget Function(BuildContext context, T value) builder;

  @override
  State<Select<T>> createState() => _SelectState<T>();
}

class _SelectState<T> extends State<Select<T>> {
  late T _value = widget.select();

  @override
  void initState() {
    super.initState();
    widget.model.addListener(_look);
  }

  void _look() {
    final T next = widget.select();
    if (next != _value) setState(() => _value = next);
  }

  @override
  void didUpdateWidget(Select<T> old) {
    super.didUpdateWidget(old);
    if (old.model != widget.model) {
      old.model.removeListener(_look);
      widget.model.addListener(_look);
    }
    _value = widget.select();
  }

  @override
  void dispose() {
    widget.model.removeListener(_look);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _value);
}

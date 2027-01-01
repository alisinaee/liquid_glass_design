/// A grid of abstract pictures: the toolbar adapts to what scrolls under it, a picture
/// grows out of its tile, is swiped and pulled down again, and the toolbar flows apart
/// for a selection.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/services.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../design/tokens.dart' hide Type;
import 'pictures.dart';
import 'shared.dart';

const double _seam = 2;

class PhotosApp extends StatefulWidget {
  const PhotosApp({super.key});

  @override
  State<PhotosApp> createState() => _PhotosAppState();
}

class _PhotosAppState extends State<PhotosApp> with TickerProviderStateMixin {
  final ScrollController _scroll = ScrollController();
  // From the tile (0) to the whole screen (1).
  late final AnimationController _open = AnimationController.unbounded(
    vsync: this,
  );
  // Which picture the viewer is at, in pages.
  late final AnimationController _page = AnimationController.unbounded(
    vsync: this,
  );
  // How far the toolbar is out of the way while the grid scrolls down.
  late final AnimationController _away = AnimationController.unbounded(
    vsync: this,
  );
  // How light the pictures under the toolbar are.
  final ValueNotifier<bool> _lightUnder = ValueNotifier<bool>(false);
  final FocusNode _node = FocusNode(debugLabel: 'photos');

  final List<int> _all = List<int>.generate(pictureCount, (int i) => i);
  final Set<int> _favourites = <int>{3, 11, 20};
  final Set<int> _removed = <int>{};
  final Set<int> _chosen = <int>{};
  bool _onlyFavourites = false;
  bool _selecting = false;
  bool _viewing = false;
  int _columns = 3;
  Offset _pull = Offset.zero;
  bool _hidden = false;
  Size _size = const Size(390, 844);
  EdgeInsets _pad = EdgeInsets.zero;

  List<int> get _shown => <int>[
    for (final int i in _all)
      if (!_removed.contains(i) &&
          (!_onlyFavourites || _favourites.contains(i)))
        i,
  ];

  double get _cell => (_size.width - (_columns - 1) * _seam) / _columns;
  double get _top => _pad.top + 68;
  int get _index =>
      _page.value.round().clamp(0, math.max(0, _shown.length - 1));

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_look);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _look();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _open.dispose();
    _page.dispose();
    _away.dispose();
    _lightUnder.dispose();
    _node.dispose();
    super.dispose();
  }

  // What lies under the toolbar now.
  void _look() {
    if (!_scroll.hasClients) return;
    final List<int> shown = _shown;
    final double y = _scroll.offset + _size.height - _pad.bottom - 44 - _top;
    final int row = (y / (_cell + _seam)).floor();
    double sum = 0;
    int n = 0;
    for (int x = 0; x < _columns; x++) {
      final int at = row * _columns + x;
      if (at >= 0 && at < shown.length) {
        sum += pictureLight(shown[at]);
        n++;
      }
    }
    if (n > 0) _lightUnder.value = sum / n > 0.45;
  }

  void _hide(bool hidden) {
    if (hidden == _hidden) return;
    _hidden = hidden;
    _away.springTo(context, hidden ? 1 : 0);
  }

  bool _scrolled(ScrollNotification n) {
    if (n is UserScrollNotification) {
      if (n.direction == ScrollDirection.reverse && !_selecting) {
        _hide(true);
      } else if (n.direction == ScrollDirection.forward) {
        _hide(false);
      }
    }
    if (n is ScrollEndNotification) _hide(false);
    return false;
  }

  Rect _tileRect(int position) {
    final double cell = _cell;
    return Rect.fromLTWH(
      (position % _columns) * (cell + _seam),
      _top +
          (position ~/ _columns) * (cell + _seam) -
          (_scroll.hasClients ? _scroll.offset : 0),
      cell,
      cell,
    );
  }

  // The picture on the whole screen: square, in the middle.
  Rect get _stageRect {
    final double side = math.min(_size.width, _size.height - 160);
    return Rect.fromCenter(
      center: _size.center(Offset.zero),
      width: side,
      height: side,
    );
  }

  void _view(int position) {
    _page.value = position.toDouble();
    setState(() {
      _viewing = true;
      _pull = Offset.zero;
    });
    _node.requestFocus();
    _open.springTo(context, 1, spring: Motion.hero);
  }

  void _close() {
    if (!_viewing) return;
    // The tile it goes back to is on the screen.
    if (_scroll.hasClients) {
      final Rect tile = _tileRect(_index);
      final double low = _size.height - _pad.bottom - 88;
      if (tile.top < _top || tile.bottom > low) {
        _scroll.jumpTo(
          (_scroll.offset +
                  (tile.top < _top ? tile.top - _top : tile.bottom - low))
              .clamp(0, _scroll.position.maxScrollExtent),
        );
      }
    }
    setState(() => _viewing = false);
    _node.requestFocus();
    _open.springTo(context, 0);
  }

  void _turn(int by, {double velocity = 0}) {
    final int to = (_page.value.round() + by).clamp(0, _shown.length - 1);
    _page.springTo(context, to.toDouble(), velocity: velocity);
  }

  // Across turns the pages, down pulls the picture. Two recognizers, not one: a page
  // that scrolls around the app would take a downward drag from a pan.
  void _swipe(DragUpdateDetails d) {
    _page.stop();
    final double end = _shown.length - 1.0;
    final bool past =
        (_page.value <= 0 && d.delta.dx > 0) ||
        (_page.value >= end && d.delta.dx < 0);
    _page.value -= d.delta.dx / _size.width * (past ? 0.3 : 1);
  }

  void _swiped(DragEndDetails d) {
    final double v = d.primaryVelocity ?? 0;
    // A flick goes one further than where the finger left it.
    final double to = v.abs() < 300
        ? _page.value.roundToDouble()
        : (v < 0 ? _page.value.ceilToDouble() : _page.value.floorToDouble());
    _page.springTo(
      context,
      to.clamp(0, _shown.length - 1).toDouble(),
      velocity: -v / _size.width,
    );
  }

  void _pulled(DragEndDetails d) {
    if (_pull.dy > 110 || (d.primaryVelocity ?? 0) > 700) {
      _close();
    } else {
      setState(() => _pull = Offset.zero);
    }
  }

  void _select(bool on) {
    _hide(false);
    setState(() {
      _selecting = on;
      _chosen.clear();
    });
    _node.requestFocus();
  }

  void _choose(int picture) => setState(() {
    if (!_chosen.remove(picture)) _chosen.add(picture);
  });

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      if (_viewing) {
        _close();
      } else if (_selecting) {
        _select(false);
      } else {
        return KeyEventResult.ignored;
      }
      return KeyEventResult.handled;
    }
    if (_viewing && key == LogicalKeyboardKey.arrowRight) {
      _turn(1);
    } else if (_viewing && key == LogicalKeyboardKey.arrowLeft) {
      _turn(-1);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    return AppSurface(
      brightness: brightness,
      child: Focus(
        focusNode: _node,
        onKeyEvent: _key,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints room) {
            _size = room.biggest;
            _pad = MediaQuery.paddingOf(context);
            final List<int> shown = _shown;
            return GlassScene(
              background: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  ColoredBox(
                    color: brightness == Brightness.dark
                        ? const Color(0xFF0B0B0E)
                        : const Color(0xFFF5F5F7),
                  ),
                  ListenableBuilder(
                    listenable: _open,
                    builder: (BuildContext context, Widget? child) =>
                        ExcludeFocus(
                          excluding: _viewing,
                          child: ExcludeSemantics(
                            excluding: _viewing,
                            child: child,
                          ),
                        ),
                    child: _grid(shown),
                  ),
                  ListenableBuilder(
                    listenable: Listenable.merge(<Listenable>[_open, _page]),
                    builder: (BuildContext context, _) => _viewer(shown),
                  ),
                ],
              ),
              child: Stack(
                children: <Widget>[
                  Positioned(
                    left: 12,
                    top: _pad.top + 8,
                    right: 12,
                    child: _header(shown),
                  ),
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: math.max(_pad.bottom, 12),
                    height: 56,
                    child: _viewing ? _viewerBar(shown) : _toolbar(),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _grid(List<int> shown) => NotificationListener<ScrollNotification>(
    onNotification: _scrolled,
    child: GridView.builder(
      controller: _scroll,
      padding: EdgeInsets.only(top: _top, bottom: _pad.bottom + 88),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _columns,
        mainAxisSpacing: _seam,
        crossAxisSpacing: _seam,
      ),
      itemCount: shown.length,
      itemBuilder: (BuildContext context, int position) {
        final int picture = shown[position];
        return _Tile(
          key: ValueKey<int>(picture),
          picture: picture,
          favourite: _favourites.contains(picture),
          chosen: _selecting ? _chosen.contains(picture) : null,
          onPressed: () => _selecting ? _choose(picture) : _view(position),
        );
      },
    ),
  );

  // The picture that grew out of its tile, over a ground that darkens.
  Widget _viewer(List<int> shown) {
    final double t = _open.value;
    if (t <= 0.001 && !_viewing) return const SizedBox();
    final double at = _page.value;
    final int current = _index;
    final Rect stage = _stageRect;
    final double pulled = (_pull.dy.abs() / _size.height).clamp(0.0, 0.5);
    final Rect held = Rect.fromCenter(
      center: stage.center + _pull,
      width: stage.width * (1 - pulled),
      height: stage.height * (1 - pulled),
    );
    final Rect rect = Rect.lerp(_tileRect(current), held, t)!;
    final bool settled = t > 0.995 && _pull == Offset.zero;
    Widget picture(int position, Rect r) => Positioned.fromRect(
      key: ValueKey<int>(shown[position]),
      rect: r,
      child: Semantics(
        image: true,
        label: pictureName(shown[position]),
        child: CustomPaint(painter: PicturePainter(shown[position])),
      ),
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragUpdate: _swipe,
      onHorizontalDragEnd: _swiped,
      onVerticalDragUpdate: (DragUpdateDetails d) =>
          setState(() => _pull += d.delta),
      onVerticalDragEnd: _pulled,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: ColoredBox(
              color: Color.fromRGBO(
                6,
                6,
                8,
                (t * (1 - pulled * 2)).clamp(0.0, 1.0),
              ),
            ),
          ),
          if (settled)
            for (
              int i = math.max(0, at.floor());
              i <= math.min(shown.length - 1, at.ceil());
              i++
            )
              picture(i, stage.shift(Offset((i - at) * (_size.width + 16), 0)))
          else if (shown.isNotEmpty)
            picture(current, rect),
        ],
      ),
    );
  }

  Widget _header(List<int> shown) {
    final bool back = AppHost.backOf(context) != null;
    return ListenableBuilder(
      listenable: _page,
      builder: (BuildContext context, _) {
        final String title = _viewing && shown.isNotEmpty
            ? pictureName(shown[_index])
            : _selecting
            ? '${_chosen.length} selected'
            : _onlyFavourites
            ? 'Favourites'
            : 'Photos';
        return Row(
          children: <Widget>[
            if (back) ...<Widget>[const BackGlass(), const SizedBox(width: 8)],
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: GlassSurface(
                  borderRadius: Round.pill,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type(17, weight: 700),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GlassButton(
              onPressed: _viewing ? _close : () => _select(!_selecting),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              borderRadius: Round.pill,
              child: Text(
                _viewing
                    ? 'Done'
                    : _selecting
                    ? 'Cancel'
                    : 'Select',
              ),
            ),
          ],
        );
      },
    );
  }

  // One pane while browsing; for a selection it flows apart into three drops.
  Widget _toolbar() => ListenableBuilder(
    listenable: Listenable.merge(<Listenable>[_away, _lightUnder]),
    builder: (BuildContext context, _) {
      final double away = _away.value.clamp(0.0, 1.0);
      final bool light = _lightUnder.value;
      final Color ink = light
          ? const Color(0xFF101014)
          : const Color(0xFFF5F5F7);
      final GlassOpticalSpec spec = AppleTheme.of(
        context,
      ).glass.copyWith(tint: light ? 0.62 : -0.52);
      Widget drop(Object id, List<Widget> children) => GlassSurface(
        glassId: id,
        borderRadius: Round.pill,
        presence: 1 - away,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Opacity(
          opacity: 1 - away,
          child: IconTheme.merge(
            data: IconThemeData(color: ink),
            child: Row(mainAxisSize: MainAxisSize.min, children: children),
          ),
        ),
      );
      final bool any = _chosen.isNotEmpty;
      return Transform.translate(
        offset: Offset(0, away * 72),
        child: IgnorePointer(
          ignoring: away > 0.5,
          child: GlassMerge(
            spacing: 18,
            spec: spec,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _selecting
                  ? <Widget>[
                      drop('a', <Widget>[
                        RoundButton(
                          icon: Icons.favorite_border_rounded,
                          label: 'Favourite the selected',
                          onPressed: any
                              ? () => setState(() {
                                  _favourites.addAll(_chosen);
                                  _chosen.clear();
                                  _selecting = false;
                                })
                              : null,
                        ),
                      ]),
                      const SizedBox(width: 24),
                      drop('b', <Widget>[
                        RoundButton(
                          icon: Icons.delete_outline_rounded,
                          label: 'Remove the selected',
                          onPressed: any
                              ? () => setState(() {
                                  _removed.addAll(_chosen);
                                  _chosen.clear();
                                  _selecting = false;
                                })
                              : null,
                        ),
                      ]),
                      const SizedBox(width: 24),
                      drop('c', <Widget>[
                        RoundButton(
                          icon: Icons.select_all_rounded,
                          label: 'Select all',
                          onPressed: () =>
                              setState(() => _chosen.addAll(_shown)),
                        ),
                      ]),
                    ]
                  : <Widget>[
                      drop('b', <Widget>[
                        RoundButton(
                          icon: Icons.photo_library_outlined,
                          label: 'All pictures',
                          selected: !_onlyFavourites,
                          fill: _onlyFavourites
                              ? null
                              : ink.withValues(alpha: 0.16),
                          onPressed: () => _filter(false),
                        ),
                        const SizedBox(width: 4),
                        RoundButton(
                          icon: Icons.favorite_rounded,
                          label: 'Favourites',
                          selected: _onlyFavourites,
                          fill: _onlyFavourites
                              ? ink.withValues(alpha: 0.16)
                              : null,
                          onPressed: () => _filter(true),
                        ),
                        const SizedBox(width: 4),
                        RoundButton(
                          icon: _columns == 3
                              ? Icons.grid_view_rounded
                              : Icons.crop_square_rounded,
                          label: _columns == 3
                              ? 'Smaller tiles'
                              : 'Larger tiles',
                          onPressed: () {
                            setState(() => _columns = _columns == 3 ? 5 : 3);
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (mounted) _look();
                            });
                          },
                        ),
                        if (_removed.isNotEmpty) ...<Widget>[
                          const SizedBox(width: 4),
                          RoundButton(
                            icon: Icons.restore_rounded,
                            label: 'Bring the removed back',
                            onPressed: () => setState(_removed.clear),
                          ),
                        ],
                      ]),
                    ],
            ),
          ),
        ),
      );
    },
  );

  void _filter(bool favourites) {
    setState(() => _onlyFavourites = favourites);
    if (_scroll.hasClients) _scroll.jumpTo(0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _look();
    });
  }

  Widget _viewerBar(List<int> shown) => Center(
    child: GlassSurface(
      borderRadius: Round.pill,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: ListenableBuilder(
        listenable: _page,
        builder: (BuildContext context, _) {
          final int picture = shown[_index];
          final bool on = _favourites.contains(picture);
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              RoundButton(
                icon: Icons.chevron_left_rounded,
                label: 'Previous picture',
                onPressed: _index > 0 ? () => _turn(-1) : null,
              ),
              RoundButton(
                icon: on
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                label: on ? 'Remove from favourites' : 'Add to favourites',
                selected: on,
                color: on ? const Color(0xFFFF5D8F) : null,
                onPressed: () => setState(() {
                  if (!_favourites.remove(picture)) _favourites.add(picture);
                }),
              ),
              RoundButton(
                icon: Icons.chevron_right_rounded,
                label: 'Next picture',
                onPressed: _index < shown.length - 1 ? () => _turn(1) : null,
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _Tile extends StatefulWidget {
  const _Tile({
    super.key,
    required this.picture,
    required this.favourite,
    required this.chosen,
    required this.onPressed,
  });

  final int picture;
  final bool favourite;

  /// Whether it is selected; `null` outside a selection.
  final bool? chosen;
  final VoidCallback onPressed;

  @override
  State<_Tile> createState() => _TileState();
}

class _TileState extends State<_Tile> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final bool? chosen = widget.chosen;
    return Semantics(
      button: true,
      selected: chosen,
      label:
          '${chosen == null ? 'Open' : 'Select'} '
          '${pictureName(widget.picture)}',
      onTap: widget.onPressed,
      excludeSemantics: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (bool on) => setState(() => _focused = on),
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTap: widget.onPressed,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              RawImage(
                image: thumbnail(widget.picture),
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
              ),
              if (widget.favourite && chosen == null)
                const Positioned(
                  left: 6,
                  bottom: 6,
                  child: Icon(
                    Icons.favorite_rounded,
                    size: 16,
                    color: Color(0xFFFFFFFF),
                    shadows: <Shadow>[Shadow(blurRadius: 4)],
                  ),
                ),
              if (chosen == true) const ColoredBox(color: Color(0x55FFFFFF)),
              if (chosen != null)
                Positioned(
                  right: 6,
                  bottom: 6,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: chosen
                          ? const Color(0xFF0066D6)
                          : const Color(0x66000000),
                      border: Border.all(
                        color: const Color(0xFFFFFFFF),
                        width: 2,
                      ),
                    ),
                    child: chosen
                        ? const Icon(
                            Icons.check_rounded,
                            size: 14,
                            color: Color(0xFFFFFFFF),
                          )
                        : null,
                  ),
                ),
              if (_focused)
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFF3B82F6),
                      width: 4,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

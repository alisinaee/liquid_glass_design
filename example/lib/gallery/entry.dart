import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

/// A part of the gallery's start page.
enum Category {
  material('Material'),
  bars('Bars'),
  controls('Buttons and controls'),
  overlays('Menus and overlays'),
  input('Input and content');

  const Category(this.title);

  final String title;
}

/// One component of the gallery.
class Entry {
  const Entry({
    required this.slug,
    required this.name,
    required this.category,
    required this.summary,
    required this.demo,
    required this.code,
    this.states = const <(String, WidgetBuilder)>[],
    this.width = 300,
    this.open,
    this.shot,
    double? shotWidth,
  }) : shotWidth = shotWidth ?? width;

  /// Its part of the address.
  final String slug;

  /// The name of the class or function.
  final String name;
  final Category category;
  final String summary;

  /// The real component, as it is shown on its tile and large on its page.
  final WidgetBuilder demo;

  /// A short example to copy.
  final String code;

  /// Further states with a caption each.
  final List<(String, WidgetBuilder)> states;

  /// The width the [demo] is laid out in; it is scaled down where there is less room.
  final double width;

  /// The width of what the [demo] draws, so that a picture can fill its frame with it.
  final double shotWidth;

  /// What a picture shows instead of the [demo].
  final WidgetBuilder? shot;

  /// For what comes up over the screen: brings it up.
  final void Function(BuildContext context)? open;
}

/// A solid pane under text that lies on the background, so that it stays readable.
class Plate extends StatelessWidget {
  const Plate({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    this.radius = 14,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppleTheme.of(
        context,
      ).colors.systemBackground.withValues(alpha: 0.84),
      borderRadius: BorderRadius.circular(radius),
    ),
    child: Padding(padding: padding, child: child),
  );
}

/// Keeps a value for a demo, so that controls really work.
class Keep<T> extends StatefulWidget {
  const Keep(this.initial, this.builder, {super.key});

  final T initial;
  final Widget Function(BuildContext context, T value, ValueChanged<T> change)
  builder;

  @override
  State<Keep<T>> createState() => _KeepState<T>();
}

class _KeepState<T> extends State<Keep<T>> {
  late T _value = widget.initial;

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    _value,
    (T value) => setState(() => _value = value),
  );
}

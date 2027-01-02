import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../backgrounds/backgrounds.dart';
import '../catalog/look.dart';
import '../catalog/registry.dart';
import '../catalog/sections.dart';
import '../catalog/specimen.dart';
import '../controls/code_block.dart';
import '../controls/controls.dart';
import '../controls/panel.dart';
import '../controls/smooth.dart';
import '../design/later.dart';
import '../design/reveal.dart';
import '../design/tokens.dart';
import '../shell/nav.dart';
import '../stage/stage.dart';
import '../studio/state.dart';
import 'page.dart';

/// The views of the page of a component.
enum ComponentView {
  examples('Examples'),
  playground('Playground'),
  code('Code'),
  guidelines('Guidelines');

  const ComponentView(this.label);

  final String label;
}

/// One component, in four views: finished examples to look at, a playground to change it,
/// its code, and when to use it. The view is in the address, as `?view=playground`.
class ComponentPage extends StatefulWidget {
  const ComponentPage(this.component, {super.key});

  final Component component;

  @override
  State<ComponentPage> createState() => _ComponentPageState();
}

class _ComponentPageState extends State<ComponentPage> {
  late final PlaygroundController? _controller = widget.component.spec == null
      ? null
      : PlaygroundController(widget.component.spec!);

  final ValueNotifier<bool> _stageInView = ValueNotifier<bool>(true);
  final GlobalKey _stage = GlobalKey();

  ComponentView _view = ComponentView.examples;

  // The look that is tried on the playground, by its id; empty for the stage's own.
  final ValueNotifier<String> _tried = ValueNotifier<String>('');

  @override
  void initState() {
    super.initState();
    _tried.addListener(_writeLook);
  }

  void _writeLook() {
    final SiteRouting routing = SiteNav.of(context);
    final Map<String, String> query = <String, String>{
      ...routing.location.queryParameters,
      'look': _tried.value,
    };
    if (_tried.value.isEmpty) query.remove('look');
    routing.replace(
      context,
      Uri(
        path: '/${widget.component.slug}',
        queryParameters: query.isEmpty ? null : query,
      ).toString(),
    );
  }

  Preset? get _preset => _tried.value.isEmpty ? null : presetOf(_tried.value);

  // What the address says, while it is the address of this page.
  void _read() {
    final Uri at = SiteNav.of(context).location;
    if (at.path != '/${widget.component.slug}') return;
    _view =
        ComponentView.values.asNameMap()[at.queryParameters['view']] ??
        ComponentView.examples;
    final String look = at.queryParameters['look'] ?? '';
    final bool known = presets.any((Preset p) => p.id == look);
    // Read, not chosen: the address already says it.
    _tried
      ..removeListener(_writeLook)
      ..value = known ? look : ''
      ..addListener(_writeLook);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _read();
  }

  @override
  void didUpdateWidget(ComponentPage old) {
    super.didUpdateWidget(old);
    _read();
  }

  void _show(ComponentView view) {
    setState(() => _view = view);
    final SiteRouting routing = SiteNav.of(context);
    final Map<String, String> query = <String, String>{
      ...routing.location.queryParameters,
      'view': view.name,
    };
    if (view == ComponentView.examples) query.remove('view');
    routing.replace(
      context,
      Uri(
        path: '/${widget.component.slug}',
        queryParameters: query.isEmpty ? null : query,
      ).toString(),
    );
  }

  String _code(BuildContext context, ComponentSpec spec, Values values) {
    final String code = spec.code(values);
    final Preset? look = _preset;
    if (look == null) return code;
    final AppleThemeData stage = stageTheme(
      wallpaperOf(lookOf(widget.component).$1),
      Theme.of(context).brightness,
    );
    return lookCode(look, stage, code);
  }

  // Whether enough of the stage shows above the bars to change something on it.
  void _look(ScrollController _) {
    final RenderObject? box = _stage.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) {
      _stageInView.value = false;
      return;
    }
    _stageInView.value = box.localToGlobal(Offset(0, box.size.height)).dy > 200;
  }

  @override
  void dispose() {
    _stageInView.dispose();
    _tried.dispose();
    _controller?.dispose();
    super.dispose();
  }

  // The controls in a sheet of glass over the lower half, with the stage above it.
  void _inspect() {
    final double most = MediaQuery.sizeOf(context).height * 0.55;
    showGlassSheet<void>(
      context: context,
      barrierColor: const Color(0x1A000000),
      builder: (BuildContext sheet) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: most - 60),
        child: SingleChildScrollView(
          child: ControlsPanel(_controller!, look: _tried),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Screen screen = Screen.of(context);
    final Shade shade = Shade.of(context);
    final Component component = widget.component;
    final ComponentInfo info = component.info;
    final ComponentSpec? spec = component.spec;
    final int at = components.indexOf(component);
    final bool playing = _view == ComponentView.playground;
    final bool beside = playing && _controller != null && screen.side;
    final String page = info.slug;

    Widget box(Widget child, {double top = 0, int order = 0}) => pageBox(
      context,
      Reveal(page: page, order: order, child: child),
      maxWidth: Measure.column,
      top: top,
    );

    final double height = screen.phone ? Measure.phoneStage : Measure.stage;

    return SitePage(
      title: info.name,
      deep: true,
      action: playing && _controller != null && screen.phone
          ? ValueListenableBuilder<bool>(
              valueListenable: _stageInView,
              builder: (BuildContext context, bool shows, Widget? button) =>
                  AnimatedSwitcher(
                    duration: Motion.of(context, Motion.base),
                    switchInCurve: Motion.ease,
                    transitionBuilder: (Widget child, Animation<double> a) =>
                        ScaleTransition(scale: a, child: child),
                    child: shows ? button : const SizedBox(height: 44),
                  ),
              child: GlassButton(
                onPressed: _inspect,
                semanticsLabel: 'Inspect the properties',
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(Icons.tune_rounded),
                    SizedBox(width: Gap.xs),
                    Text('Inspect'),
                  ],
                ),
              ),
            )
          : null,
      onScroll: _look,
      side: beside
          ? SizedBox(
              width: Measure.inspector + screen.edge,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  0,
                  pageTop(context),
                  screen.edge,
                  Gap.l,
                ),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Pane(
                    padding: EdgeInsets.zero,
                    // A frame after the stage.
                    child: Later(
                      placeholder: const SizedBox(
                        width: double.infinity,
                        height: 360,
                      ),
                      builder: (BuildContext context) => SingleChildScrollView(
                        primary: false,
                        padding: const EdgeInsets.all(Gap.m),
                        child: ControlsPanel(_controller, look: _tried),
                      ),
                    ),
                  ),
                ),
              ),
            )
          : null,
      slivers: <Widget>[
        box(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                sectionOf(component).title.toUpperCase(),
                style: Type.over(shade.accent),
              ),
              const SizedBox(height: Gap.xs),
              Semantics(
                header: true,
                // A long name becomes smaller instead of breaking inside.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(info.name, style: Type.h1(screen, shade.ink)),
                ),
              ),
              const SizedBox(height: Gap.s),
              Text(info.summary, style: Type.body(shade.dim)),
              const SizedBox(height: Gap.l),
              GlassSegmentedControl<ComponentView>(
                children: <ComponentView, Widget>{
                  for (final ComponentView v in ComponentView.values)
                    v: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(v.label, maxLines: 1),
                    ),
                },
                groupValue: _view,
                onValueChanged: _show,
              ),
            ],
          ),
        ),
        ...switch (_view) {
          ComponentView.examples => <Widget>[
            box(
              Stage(
                key: _stage,
                natural: true,
                heroTag: 'stage-${info.slug}',
                wallpaper: lookOf(component).$1,
                phase: lookOf(component).$2,
                height: height,
                size: Size(component.demo.width, component.demo.height),
                child: Center(child: Builder(builder: component.demo.demo)),
              ),
              top: Gap.l,
              order: 1,
            ),
            if (component.demo.open != null)
              box(
                Center(
                  child: GlassButton(
                    variant: GlassButtonVariant.prominent,
                    onPressed: () => component.demo.open!(context),
                    child: const Text('Open it'),
                  ),
                ),
                top: Gap.m,
              ),
            if (component.demo.states.isNotEmpty) ...<Widget>[
              box(const SectionHeading('States'), top: Gap.xxl),
              for (final (String name, WidgetBuilder builder)
                  in component.demo.states)
                box(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(name, style: Type.ui(shade.dim)),
                      const SizedBox(height: Gap.xs),
                      Stage(
                        wallpaper: lookOf(component).$1,
                        phase: lookOf(component).$2,
                        height: 240,
                        toolbar: false,
                        playOnHover: true,
                        natural: true,
                        size: Size(
                          component.demo.width,
                          component.demo.stateHeight ?? component.demo.height,
                        ),
                        child: Center(child: Builder(builder: builder)),
                      ),
                    ],
                  ),
                  top: Gap.m,
                ),
            ],
            if (spec != null && spec.variants.isNotEmpty) ...<Widget>[
              box(const SectionHeading('Variations'), top: Gap.xxl),
              box(
                Specimens(spec: spec, variants: spec.variants, most: 2),
                top: Gap.m,
              ),
            ],
          ],
          ComponentView.playground => <Widget>[
            box(
              ValueListenableBuilder<String>(
                valueListenable: _tried,
                builder: (BuildContext context, _, _) => Stage(
                  key: _stage,
                  natural: spec == null,
                  look: _preset,
                  wallpaper: lookOf(component).$1,
                  phase: lookOf(component).$2,
                  height: height,
                  size:
                      spec?.size ??
                      Size(component.demo.width, component.demo.height),
                  child: spec == null
                      ? Center(child: Builder(builder: component.demo.demo))
                      : ValueListenableBuilder<Values>(
                          valueListenable: _controller!,
                          builder: (BuildContext context, Values values, _) =>
                              SmoothValues(
                                values: values,
                                builder: (BuildContext context, Values shown) =>
                                    spec.build(context, shown, _controller.set),
                              ),
                        ),
                ),
              ),
              top: Gap.l,
            ),
            if (_controller != null && !screen.side && !screen.phone)
              box(
                Pane(child: ControlsPanel(_controller, look: _tried)),
                top: Gap.l,
              ),
          ],
          ComponentView.code => <Widget>[
            if (spec != null) ...<Widget>[
              box(
                ValueListenableBuilder<Values>(
                  valueListenable: _controller!,
                  builder: (BuildContext context, Values values, _) =>
                      CodeBlock(
                        _code(context, spec, values),
                        title: 'As set in the playground',
                      ),
                ),
                top: Gap.l,
              ),
            ],
            box(CodeBlock(info.code, title: 'Example'), top: Gap.l),
          ],
          ComponentView.guidelines => <Widget>[
            box(
              Pane(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Apple counterpart', style: Type.over(shade.dim)),
                    const SizedBox(height: Gap.xxs),
                    Text(info.apple, style: Type.h3(shade.ink)),
                  ],
                ),
              ),
              top: Gap.l,
            ),
            if (info.dos.isNotEmpty) ...<Widget>[
              box(const SectionHeading('Do and don’t'), top: Gap.xxl),
              box(_DoDont(info), top: Gap.m),
            ],
            if (info.properties.isNotEmpty) ...<Widget>[
              box(const SectionHeading('Properties'), top: Gap.xxl),
              box(_Table(info.properties), top: Gap.m),
            ],
          ],
        },
        box(
          Row(
            children: <Widget>[
              if (at > 0)
                Expanded(child: _Step(components[at - 1], back: true))
              else
                const Spacer(),
              const SizedBox(width: Gap.m),
              if (at < components.length - 1)
                Expanded(child: _Step(components[at + 1], back: false))
              else
                const Spacer(),
            ],
          ),
          top: Gap.xxl,
        ),
      ],
    );
  }
}

class _DoDont extends StatelessWidget {
  const _DoDont(this.info);

  final ComponentInfo info;

  @override
  Widget build(BuildContext context) {
    final Shade shade = Shade.of(context);
    final Color good = shade.dark
        ? const Color(0xFF34D399)
        : const Color(0xFF12703A);
    final Color bad = shade.dark
        ? const Color(0xFFF87171)
        : const Color(0xFFB82920);
    Widget side(String title, IconData icon, Color ink, List<String> lines) =>
        Pane(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: Type.h3(ink)),
              for (final String line in lines)
                Padding(
                  padding: const EdgeInsets.only(top: Gap.s),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(icon, size: 18, color: ink),
                      ),
                      const SizedBox(width: Gap.xs),
                      Expanded(child: Text(line, style: Type.body(shade.ink))),
                    ],
                  ),
                ),
            ],
          ),
        );
    final Widget yes = side('Do', Icons.check_rounded, good, info.dos);
    final Widget no = side('Don’t', Icons.close_rounded, bad, info.donts);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints room) =>
          room.maxWidth < 600
          ? Column(
              children: <Widget>[
                yes,
                const SizedBox(height: Gap.m),
                no,
              ],
            )
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(child: yes),
                  const SizedBox(width: Gap.m),
                  Expanded(child: no),
                ],
              ),
            ),
    );
  }
}

class _Table extends StatelessWidget {
  const _Table(this.properties);

  final List<ComponentProperty> properties;

  @override
  Widget build(BuildContext context) {
    final Shade shade = Shade.of(context);
    return Pane(
      padding: const EdgeInsets.symmetric(horizontal: Gap.m, vertical: Gap.xxs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final (int i, ComponentProperty p) in properties.indexed)
            Container(
              padding: const EdgeInsets.symmetric(vertical: Gap.s),
              decoration: BoxDecoration(
                border: i == 0
                    ? null
                    : Border(top: BorderSide(color: shade.line)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Wrap(
                    spacing: Gap.s,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        p.name,
                        style: Type.code(
                          shade.ink,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(p.type, style: Type.code(shade.accent)),
                      Text(
                        p.value == 'required' ? 'required' : '= ${p.value}',
                        style: Type.code(shade.faint),
                      ),
                    ],
                  ),
                  const SizedBox(height: Gap.xxs),
                  Text(p.text, style: Type.body(shade.dim)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step(this.to, {required this.back});

  final Component to;
  final bool back;

  @override
  Widget build(BuildContext context) {
    final Shade shade = Shade.of(context);
    return Pane(
      padding: EdgeInsets.zero,
      child: GlassPressable(
        onPressed: () => SiteNav.of(context).go('/${to.slug}'),
        semanticsLabel: '${back ? 'Previous' : 'Next'}: ${to.info.name}',
        radius: Round.card,
        padding: const EdgeInsets.all(Gap.m),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: back
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.end,
            children: <Widget>[
              Text(back ? 'Previous' : 'Next', style: Type.ui(shade.dim)),
              Text(
                to.info.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Type.ui(shade.ink, weight: 600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

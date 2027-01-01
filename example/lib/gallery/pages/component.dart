import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../catalog.dart';
import '../entry.dart';
import 'common.dart';

/// One component, large, with its states and an example to copy.
class ComponentPage extends StatelessWidget {
  const ComponentPage(this.entry, {super.key});

  final Entry entry;

  void _back(BuildContext context) {
    final NavigatorState navigator = Navigator.of(context);
    navigator.canPop() ? navigator.pop() : navigator.pushReplacementNamed('/');
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final int at = catalog.indexOf(entry);
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 32, bottom: 12),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.typography.title3.copyWith(
            color: theme.colors.label,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
    Widget step(int to, IconData icon) => GlassButton(
      onPressed: () =>
          Navigator.of(context).pushReplacementNamed('/${catalog[to].slug}'),
      semanticsLabel: '${to < at ? 'Previous' : 'Next'}: ${catalog[to].name}',
      variant: GlassButtonVariant.icon,
      padding: const EdgeInsets.all(13),
      child: Icon(icon),
    );
    return Title(
      title: '${entry.name} · Liquid Glass Design',
      color: theme.colors.sky.plate,
      child: CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              _back(context),
        },
        child: Focus(
          autofocus: true,
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: Semantics(
                  sortKey: const OrdinalSortKey(1),
                  child: edgeFade(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        safe.top + topBarHeight + 8,
                        16,
                        safe.bottom + 40,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 760),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Text(
                                entry.summary,
                                style: theme.typography.body.copyWith(
                                  color: theme.colors.label,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                constraints: const BoxConstraints(
                                  minHeight: 340,
                                ),
                                decoration: frame(context),
                                padding: const EdgeInsets.all(20),
                                alignment: Alignment.center,
                                child: Stage.of(entry),
                              ),
                              if (entry.open != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 16),
                                  child: Center(
                                    child: GlassButton(
                                      variant: GlassButtonVariant.prominent,
                                      onPressed: () => entry.open!(context),
                                      child: const Text('Try it'),
                                    ),
                                  ),
                                ),
                              if (entry.states.isNotEmpty) heading('States'),
                              for (final (String name, WidgetBuilder builder)
                                  in entry.states)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: Container(
                                    decoration: frame(context),
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      children: <Widget>[
                                        Align(
                                          alignment:
                                              AlignmentDirectional.centerStart,
                                          child: Text(
                                            name,
                                            style: theme.typography.footnote
                                                .copyWith(
                                                  color: theme.colors.label,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        Stage(
                                          width: entry.width,
                                          builder: builder,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              _Code(entry.code, heading: heading('Code')),
                              const SizedBox(height: 32),
                              Row(
                                children: <Widget>[
                                  if (at > 0)
                                    step(at - 1, Icons.chevron_left_rounded),
                                  const Spacer(),
                                  if (at < catalog.length - 1)
                                    step(at + 1, Icons.chevron_right_rounded),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Semantics(
                  sortKey: const OrdinalSortKey(0),
                  child: TopBar(
                    title: entry.name,
                    onBack: () => _back(context),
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

// The code font is loaded when the first example is shown, not at the start.
Future<void>? _font;

/// The font of the code examples, loaded once, when the first one is shown.
Future<void> loadCodeFont() => _font ??= (FontLoader(
  'RobotoMono',
)..addFont(rootBundle.load('assets/gallery/RobotoMono-Regular.ttf'))).load();

class _Code extends StatefulWidget {
  const _Code(this.code, {required this.heading});

  final String code;
  final Widget heading;

  @override
  State<_Code> createState() => _CodeState();
}

class _CodeState extends State<_Code> {
  final ScrollController _across = ScrollController();

  @override
  void initState() {
    super.initState();
    loadCodeFont().ignore();
  }

  @override
  void dispose() {
    _across.dispose();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    if (mounted) showGlassToast(context: context, message: 'Copied');
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Expanded(child: widget.heading),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassButton(
                onPressed: _copy,
                semanticsLabel: 'Copy the code',
                child: const Text('Copy'),
              ),
            ),
          ],
        ),
        // Code is content, not a control: a solid pane, not glass.
        DecoratedBox(
          decoration: ShapeDecoration(
            color: theme.colors.systemBackground.withValues(alpha: 0.88),
            shape: SuperellipseBorder(
              radius: 20,
              side: BorderSide(
                color: theme.colors.label.withValues(alpha: 0.14),
              ),
            ),
          ),
          child: Scrollbar(
            controller: _across,
            child: SingleChildScrollView(
              controller: _across,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(20),
              child: SelectableText(
                widget.code,
                style: TextStyle(
                  fontFamily: 'RobotoMono',
                  fontSize: 13,
                  height: 1.55,
                  color: theme.colors.label,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

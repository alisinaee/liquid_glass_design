import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../design/tokens.dart';

// The code font is loaded when the first example is shown, not at the start.
Future<void>? _font;

/// The font of the code examples, loaded once.
Future<void> loadCodeFont() => _font ??= (FontLoader(
  codeFamily,
)..addFont(rootBundle.load('assets/gallery/RobotoMono-Regular.ttf'))).load();

/// Puts [text] on the clipboard and says so.
Future<void> copyText(BuildContext context, String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (context.mounted) showGlassToast(context: context, message: 'Copied');
}

final RegExp _token = RegExp(
  r"(//[^\n]*)|('(?:[^'\\\n]|\\.)*')|\b([A-Z]\w*)\b|\b(0x[0-9A-F]+|\d+(?:\.\d+)?)\b|\b(const|final|return|await|true|false|null|if|for|in)\b",
);

/// One line of Dart with its words in colour.
TextSpan _coloured(String line, Shade shade) {
  final bool dark = shade.dark;
  final List<Color> inks = <Color>[
    shade.faint,
    dark ? const Color(0xFF8BE0A8) : const Color(0xFF17703A),
    dark ? const Color(0xFF8CC8FF) : const Color(0xFF0B5CAD),
    dark ? const Color(0xFFFFC27A) : const Color(0xFF8F4A00),
    dark ? const Color(0xFFCBA6FF) : const Color(0xFF6B30B0),
  ];
  final List<TextSpan> spans = <TextSpan>[];
  int at = 0;
  for (final RegExpMatch m in _token.allMatches(line)) {
    if (m.start > at) spans.add(TextSpan(text: line.substring(at, m.start)));
    int group = 1;
    while (m[group] == null) {
      group++;
    }
    spans.add(
      TextSpan(
        text: m[0],
        style: TextStyle(color: inks[group - 1]),
      ),
    );
    at = m.end;
  }
  spans.add(TextSpan(text: line.substring(at)));
  return TextSpan(children: spans);
}

/// A solid pane of code with a button that copies it. Lines that changed flash once.
class CodeBlock extends StatefulWidget {
  const CodeBlock(this.code, {super.key, this.title = 'Dart'});

  final String code;
  final String title;

  @override
  State<CodeBlock> createState() => _CodeBlockState();
}

class _CodeBlockState extends State<CodeBlock>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flash;
  final ScrollController _across = ScrollController();
  Set<String> _changed = const <String>{};

  @override
  void initState() {
    super.initState();
    _flash = AnimationController(vsync: this, duration: Motion.flash, value: 1);
    loadCodeFont().ignore();
  }

  @override
  void didUpdateWidget(CodeBlock old) {
    super.didUpdateWidget(old);
    if (old.code == widget.code) return;
    final Set<String> before = old.code.split('\n').toSet();
    _changed = widget.code
        .split('\n')
        .where((String l) => !before.contains(l))
        .toSet();
    if (!Motion.calm(context)) _flash.forward(from: 0);
  }

  @override
  void dispose() {
    _flash.dispose();
    _across.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Shade shade = Shade.of(context);
    final List<String> lines = widget.code.split('\n');
    return DecoratedBox(
      decoration: BoxDecoration(
        color: shade.surface,
        borderRadius: BorderRadius.circular(Round.card),
        border: Border.all(color: shade.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.fromLTRB(Gap.m, Gap.xxs, Gap.xxs, 0),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(widget.title, style: Type.over(shade.dim)),
                ),
                GlassPressable(
                  onPressed: () => copyText(context, widget.code),
                  semanticsLabel: 'Copy the code',
                  padding: const EdgeInsets.symmetric(horizontal: Gap.s),
                  child: Text('Copy', style: Type.ui(shade.ink)),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            controller: _across,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(Gap.xs, 0, Gap.xs, Gap.m),
            child: AnimatedBuilder(
              animation: _flash,
              builder: (BuildContext context, _) => SelectionArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    for (final String line in lines)
                      ColoredBox(
                        color: shade.accent.withValues(
                          alpha: _changed.contains(line)
                              ? 0.14 *
                                    (1 - Curves.easeIn.transform(_flash.value))
                              : 0,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Gap.xs,
                          ),
                          child: Text.rich(
                            _coloured(line, shade),
                            style: Type.code(shade.ink),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

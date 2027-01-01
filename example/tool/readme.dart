// Writes the component parts of the package's README.md from the catalog's data.
// Run from the folder of the example: dart run tool/readme.dart
// test/readme_test.dart fails when the two differ.
import 'dart:io';

// A script beside lib/: the catalog's data has no imports of its own.
// ignore: avoid_relative_lib_imports
import '../lib/gallery/catalog/info.dart';

const String begin =
    '<!-- catalog: begin (written by example/tool/readme.dart) -->';
const String end = '<!-- catalog: end -->';
const String site = 'https://alisinaee.github.io/liquid_glass_design/';
const String pictures =
    'https://raw.githubusercontent.com/alisinaee/liquid_glass_design/main/screenshots/kit/';

/// The part of the README between [begin] and [end].
String catalogMarkdown() {
  final StringBuffer out = StringBuffer();
  out.writeln('## Catalog\n');
  out.writeln('Every picture opens the live page of the component.\n');
  for (final ComponentCategory category in ComponentCategory.values) {
    final List<ComponentInfo> all = _of(category);
    out.writeln('**${category.title}**\n');
    out.writeln('| | | | |');
    out.writeln('| --- | --- | --- | --- |');
    for (int i = 0; i < all.length; i += 4) {
      final List<String> cells = <String>[
        for (int k = i; k < i + 4; k++)
          k < all.length
              ? '[![${all[k].name}]($pictures${all[k].slug}.webp)]'
                    '($site#/${all[k].slug})<br>${all[k].name}'
              : '',
      ];
      out.writeln('| ${cells.join(' | ')} |');
    }
    out.writeln();
  }
  out.writeln('## Components\n');
  out.writeln(
    'The snippets use your own values and callbacks, such as `index` or `save`. '
    'All properties and live controls are on the page of each component.',
  );
  for (final ComponentCategory category in ComponentCategory.values) {
    out.writeln('\n### ${category.title}\n');
    out.writeln('| Component | What it is | Main properties | Apple | |');
    out.writeln('| --- | --- | --- | --- | --- |');
    for (final ComponentInfo c in _of(category)) {
      final String properties = c.properties
          .take(4)
          .map((ComponentProperty p) => '`${p.name}`')
          .join(', ');
      out.writeln(
        '| **${c.name}** | ${_cell(c.summary)} | $properties | ${_cell(c.apple)} '
        '| [Try it live]($site#/${c.slug}) |',
      );
    }
    out.writeln('\n<details>\n<summary>Code: ${category.title}</summary>\n');
    out.writeln('```dart');
    for (final ComponentInfo c in _of(category)) {
      final String code = compact(c.code);
      // A name line only where the code does not begin with the name.
      if (!code.startsWith(c.name) && !code.startsWith('const ${c.name}')) {
        out.writeln('// ${c.name}');
      }
      out.writeln(code);
    }
    out.writeln('```\n\n</details>');
  }
  return out.toString();
}

List<ComponentInfo> _of(ComponentCategory category) => <ComponentInfo>[
  for (final ComponentInfo c in componentInfos)
    if (c.category == category) c,
];

String _cell(String text) => text.replaceAll('|', r'\|');

/// [code] made short: brackets that fit are closed on one line, and arguments share lines.
/// Only white space and trailing commas change.
String compact(String code, {int width = 100}) {
  final List<String> lines = code.trimRight().split('\n');
  int indent(String s) => s.length - s.trimLeft().length;
  // From the last opening line to the first, so that inner parts are joined first.
  for (int i = lines.length - 1; i >= 0; i--) {
    if (!RegExp(r'[(\[{]$').hasMatch(lines[i])) continue;
    int j = i + 1;
    while (j < lines.length && indent(lines[j]) > indent(lines[i])) {
      j++;
    }
    if (j >= lines.length || !RegExp(r'^\s*[)\]}]').hasMatch(lines[j])) {
      continue;
    }
    // Arguments that are complete on their line share a line.
    for (int k = i + 1; k < j - 1;) {
      final String a = lines[k], b = lines[k + 1];
      if (_whole(a) &&
          _whole(b) &&
          indent(a) == indent(b) &&
          a.length + b.trimLeft().length < width) {
        lines[k] = '$a ${b.trimLeft()}';
        lines.removeAt(k + 1);
        j--;
      } else {
        k++;
      }
    }
    final List<String> inner = lines.sublist(i + 1, j);
    // Blocks of statements and comments stay as they are.
    if (inner.any(
      (String s) => s.contains('//') || s.trimRight().endsWith(';'),
    )) {
      continue;
    }
    final String body = inner
        .map((String s) => s.trim())
        .join(' ')
        .replaceFirst(RegExp(r',$'), '');
    final String joined = '${lines[i]}$body${lines[j].trimLeft()}';
    if (joined.length <= width) {
      lines.replaceRange(i, j + 1, <String>[joined]);
    }
  }
  lines.removeWhere((String s) => s.trim().isEmpty);
  // Lines that only close brackets share a line with the one before that does too.
  final RegExp closing = RegExp(r'^\s*[)\]},;]+$');
  for (int i = lines.length - 1; i > 0; i--) {
    if (closing.hasMatch(lines[i]) && closing.hasMatch(lines[i - 1])) {
      lines[i - 1] =
          '${lines[i - 1].replaceFirst(RegExp(r',$'), '')}${lines[i].trimLeft()}';
      lines.removeAt(i);
    }
  }
  return lines.join('\n');
}

// A line that is one or more whole arguments.
bool _whole(String line) =>
    line.endsWith(',') &&
    !line.contains('//') &&
    RegExp(r'[(\[{]').allMatches(line).length ==
        RegExp(r'[)\]}]').allMatches(line).length;

/// [readme] with its catalog part written again.
String withCatalog(String readme) {
  final int from = readme.indexOf(begin);
  final int to = readme.indexOf(end);
  if (from < 0 || to < from) {
    throw const FormatException('README.md has no catalog markers.');
  }
  return '${readme.substring(0, from + begin.length)}\n\n${catalogMarkdown()}\n${readme.substring(to)}';
}

void main() {
  final File readme = File('../README.md');
  readme.writeAsStringSync(withCatalog(readme.readAsStringSync()));
  stdout.writeln('README.md: ${readme.readAsLinesSync().length} lines');
}

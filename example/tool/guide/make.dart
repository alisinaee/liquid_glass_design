// Makes the pictures and loops of doc/design-guide.md and doc/comparison.md.
// Run from the folder of the example:
//
//   dart tool/guide/make.dart                 every picture
//   dart tool/guide/make.dart 01-anatomy      one of them (a part of the name is enough)
//   dart tool/guide/make.dart --frames=DIR …  also keeps the drawn PNG frames in DIR
//
// It draws them with `flutter test --enable-impeller` (render_test.dart), without network, and
// encodes them with cwebp and img2webp, which have to be installed.
import 'dart:io';

const int stillMost = 180 * 1024;
const int loopMost = 700 * 1024;

/// Milliseconds of one frame of a loop, as drawn by the fixed clock.
const int frameMs = 40;

Future<void> main(List<String> args) async {
  final List<String> only = <String>[
    for (final String a in args)
      if (!a.startsWith('--')) a,
  ];
  String? keep;
  for (final String a in args) {
    if (a.startsWith('--frames=')) keep = a.substring('--frames='.length);
  }
  final Directory out = Directory('../screenshots/kit/guide')
    ..createSync(recursive: true);
  final Directory frames = keep == null
      ? Directory.systemTemp.createTempSync('glass_guide')
      : (Directory(keep)..createSync(recursive: true));
  final Process test = await Process.start('flutter', <String>[
    'test',
    '--no-pub',
    '--enable-impeller',
    'tool/guide/render_test.dart',
    '--dart-define=GUIDE_ONLY=${only.join(',')}',
    '--dart-define=GUIDE_OUT=${frames.absolute.path}',
  ], mode: ProcessStartMode.inheritStdio);
  if (await test.exitCode != 0) exit(1);

  int total = 0;
  final List<Directory> drawn =
      frames.listSync().whereType<Directory>().toList()
        ..sort((Directory a, Directory b) => a.path.compareTo(b.path));
  for (final Directory d in drawn) {
    final String name = d.uri.pathSegments.lastWhere((String s) => s != '');
    if (only.isNotEmpty && !only.any(name.contains)) continue;
    final List<String> pngs = <String>[
      for (final FileSystemEntity f in d.listSync())
        if (f.path.endsWith('.png')) f.path,
    ]..sort();
    if (pngs.isEmpty) continue;
    final File to = File('${out.path}/$name.webp');
    await _encode(pngs, to);
    total += to.lengthSync();
    stdout.writeln(
      '${to.path}  ${(to.lengthSync() / 1024).round()} KB'
      '${pngs.length > 1 ? '  ${pngs.length} frames' : ''}',
    );
  }
  stdout.writeln('Together ${(total / 1024).round()} KB');
  if (keep == null) frames.deleteSync(recursive: true);
}

// The best quality that stays within the size.
Future<void> _encode(List<String> pngs, File to) async {
  final bool loop = pngs.length > 1;
  for (final int q in <int>[90, 84, 78, 72, 66, 58, 50, 40]) {
    final ProcessResult r = loop
        ? await Process.run('img2webp', <String>[
            '-loop', '0', '-min_size', //
            for (final String p in pngs) ...<String>[
              '-lossy', '-q', '$q', '-m', '4', '-d', '$frameMs', p, //
            ],
            '-o', to.path,
          ])
        : await Process.run('cwebp', <String>[
            '-quiet', '-q', '$q', '-m', '6', '-sharp_yuv', //
            pngs.single, '-o', to.path,
          ]);
    if (r.exitCode != 0) {
      stderr.writeln(r.stderr);
      exit(1);
    }
    if (to.lengthSync() <= (loop ? loopMost : stillMost)) return;
  }
  stderr.writeln('${to.path} is still too large.');
  exit(1);
}

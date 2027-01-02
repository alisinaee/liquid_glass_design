// Written by catalog_test.dart from the catalog; `flutter analyze` compiles it.
// Do not edit. To write it again: UPDATE_SNIPPETS=1 flutter test test/catalog_test.dart
// ignore_for_file: type=lint, unused_local_variable, unused_element, dead_code
// dart format off
import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

class PlaylistPicker extends StatelessWidget {
  const PlaylistPicker({super.key});
  @override
  Widget build(BuildContext context) => const SizedBox();
}

class NoteView extends StatelessWidget {
  const NoteView({super.key, required this.note});
  final Object note;
  @override
  Widget build(BuildContext context) => const SizedBox();
}

abstract class Snippets extends State<StatefulWidget> {
  late AnimationController controller;
  late List<Widget> rows;
  late List<IconData> icons;
  late Widget child;
  late Set<String> chosen;
  late bool open, wifi, music, scrollingDown, hidden, valid;
  late double volume, guests;
  late DateTime due;
  late Color colour;
  late int view, page, index;
  late String query;
  late Object current;
  void toggle([String? name]) {}
  void remove(String name) {}
  void save() {}
  void back() {}
  void more() {}
  void done() {}
  void share() {}
  void favourite() {}
  void delete() {}
  void duplicate() {}
  void copy() {}
  void rename() {}
  void undo() {}
  void openSearch() {}
  void openMail() {}
  void openAlbum() {}
  void openBluetooth() {}
  void bold() {}
  void italic() {}

  Object? s0() => GlassSurface(
  borderRadius: 40,
  padding: const EdgeInsets.all(24),
  child: const Text('Glass'),
)
  ;

  Object? s1() => GlassSurface(
  borderRadius: 36,
  padding: const EdgeInsets.all(20),
  draggable: true,
  child: const Text('21° in Lisbon'),
)
  ;

  Object? s2() => GlassSurface(
  borderRadius: 72,
  padding: const EdgeInsets.all(20),
  draggable: true,
  child: const Text('21° in Lisbon'),
)
  ;

  Object? s3() => GlassSurface(
  borderRadius: 12,
  padding: const EdgeInsets.all(16),
  draggable: true,
  child: const Text('21° in Lisbon'),
)
  ;

  Object? s4() => GlassSurface(
  borderRadius: 36,
  padding: const EdgeInsets.all(20),
  tint: const Color(0x99007AFF),
  draggable: true,
  child: const Text('21° in Lisbon'),
)
  ;

  Object? s5() => GlassSurface(
  borderRadius: 8,
  padding: const EdgeInsets.all(20),
  draggable: true,
  child: const Text('21° in Lisbon'),
)
  ;

  Object? s6() => GlassSurface(
  borderRadius: 40,
  padding: const EdgeInsets.all(20),
  draggable: true,
  child: const Text('21° in Lisbon'),
)
  ;

  Object? s7() => GlassSurface(
  borderRadius: 36,
  padding: const EdgeInsets.all(8),
  draggable: true,
  child: const Text('21° in Lisbon'),
)
  ;

  Object? s8() => GlassSurface(
  borderRadius: 36,
  padding: const EdgeInsets.all(32),
  draggable: true,
  child: const Text('21° in Lisbon'),
)
  ;

  Object? s9() => GlassSurface(
  borderRadius: 36,
  padding: const EdgeInsets.all(20),
  tint: const Color(0x991E9E48),
  draggable: true,
  child: const Text('21° in Lisbon'),
)
  ;

  Object? s10() => GlassSurface(
  borderRadius: 36,
  padding: const EdgeInsets.all(20),
  tint: const Color(0x99E0245E),
  draggable: true,
  child: const Text('21° in Lisbon'),
)
  ;

  Object? s11() => GlassSurface(
  borderRadius: 36,
  padding: const EdgeInsets.all(20),
  child: const Text('21° in Lisbon'),
)
  ;

  Object? s12() => GlassSurface(
  borderRadius: 36,
  padding: const EdgeInsets.all(20),
  draggable: true,
  interactive: true,
  child: const Text('21° in Lisbon'),
)
  ;

  Object? s13() => GlassSurface(
  borderRadius: 8,
  padding: const EdgeInsets.all(8),
  draggable: true,
  interactive: true,
  child: const Text('21° in Lisbon'),
)
  ;

  Object? s14() => GlassSurface(
  borderRadius: 72,
  padding: const EdgeInsets.all(32),
  tint: const Color(0x99E0245E),
  child: const Text('21° in Lisbon'),
)
  ;

  Object? s15() => const Text('Liquid Glass').glassEffect(
  glass: Glass.regular.tint(const Color(0x660A84FF)).interactive(),
  shape: const GlassShape.roundedRectangle(20),
  padding: const EdgeInsets.all(16),
)
  ;

  Object? s16() => const Text('Liquid Glass').glassEffect(
  glass: Glass.regular.interactive(),
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s17() => const Text('Liquid Glass').glassEffect(
  glass: Glass.regular.tint(const Color(0x8C0A84FF)).interactive(),
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s18() => const Icon(Icons.play_arrow).glassEffect(
  glass: Glass.regular.tint(const Color(0x8CBF5AF2)).interactive(),
  shape: const GlassShape.circle(),
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s19() => const Text('Liquid Glass').glassEffect(
  glass: Glass.clear.interactive(),
  shape: const GlassShape.roundedRectangle(22),
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s20() => const Text('Liquid Glass').glassEffect(
  glass: Glass.clear.interactive(),
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s21() => const Text('Liquid Glass').glassEffect(
  glass: Glass.identity.interactive(),
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s22() => const Icon(Icons.play_arrow).glassEffect(
  glass: Glass.regular.interactive(),
  shape: const GlassShape.circle(),
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s23() => const Text('Liquid Glass').glassEffect(
  glass: Glass.regular.interactive(),
  shape: const GlassShape.roundedRectangle(22),
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s24() => const Text('Liquid Glass').glassEffect(
  glass: Glass.regular.tint(const Color(0x8CBF5AF2)).interactive(),
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s25() => const Text('Liquid Glass').glassEffect(
  glass: Glass.regular.tint(const Color(0x8C30D158)).interactive(),
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s26() => const Text('Liquid Glass').glassEffect(
  glass: Glass.regular.tint(const Color(0x8CFF9F0A)).interactive(),
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s27() => const Text('Liquid Glass').glassEffect(
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s28() => const Text('Liquid Glass').glassEffect(
  glass: Glass.identity.tint(const Color(0x8CFF9F0A)),
  shape: const GlassShape.roundedRectangle(40),
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s29() => GlassSurface(
  spec: GlassOpticalSpec.iosClear, // or iosRegular, frosted, droplet
  child: const SizedBox(width: 132, height: 72),
)
  ;

  Object? s30() => GlassSurface(
  spec: GlassOpticalSpec.iosRegular,
  borderRadius: 44,
  draggable: true,
  child: const Text('Regular'),
)
  ;

  Object? s31() => GlassSurface(
  spec: GlassOpticalSpec.iosClear,
  borderRadius: 44,
  draggable: true,
  child: const Text('Clear'),
)
  ;

  Object? s32() => GlassSurface(
  spec: GlassOpticalSpec.frosted,
  borderRadius: 44,
  draggable: true,
  child: const Text('Frosted'),
)
  ;

  Object? s33() => GlassSurface(
  spec: GlassOpticalSpec.droplet,
  borderRadius: 72,
  draggable: true,
  child: const Text('Droplet'),
)
  ;

  Object? s34() => GlassSurface(
  spec: GlassOpticalSpec.droplet,
  borderRadius: 44,
  draggable: true,
  child: const Text('Droplet'),
)
  ;

  Object? s35() => GlassSurface(
  spec: GlassOpticalSpec.iosRegular.copyWith(tint: -0.80),
  borderRadius: 44,
  draggable: true,
  child: const Text('Regular'),
)
  ;

  Object? s36() => GlassSurface(
  spec: GlassOpticalSpec.iosRegular.copyWith(tint: 0.80),
  borderRadius: 44,
  draggable: true,
  child: const Text('Regular'),
)
  ;

  Object? s37() => GlassSurface(
  spec: GlassOpticalSpec.iosRegular,
  borderRadius: 8,
  draggable: true,
  child: const Text('Regular'),
)
  ;

  Object? s38() => GlassSurface(
  spec: GlassOpticalSpec.iosRegular,
  borderRadius: 40,
  draggable: true,
  child: const Text('Regular'),
)
  ;

  Object? s39() => GlassSurface(
  spec: GlassOpticalSpec.iosRegular,
  borderRadius: 72,
  draggable: true,
  child: const Text('Regular'),
)
  ;

  Object? s40() => GlassSurface(
  spec: GlassOpticalSpec.iosRegular,
  borderRadius: 44,
  child: const Text('Regular'),
)
  ;

  Object? s41() => GlassSurface(
  spec: GlassOpticalSpec.iosRegular.copyWith(tint: -0.80),
  borderRadius: 8,
  draggable: true,
  child: const Text('Regular'),
)
  ;

  Object? s42() => GlassSurface(
  spec: GlassOpticalSpec.droplet.copyWith(tint: 0.80),
  borderRadius: 72,
  child: const Text('Droplet'),
)
  ;

  Object? s43() => GlassSurface(
  tint: const Color(0xFF007AFF).withValues(alpha: 0.75),
  child: const Text('Blue'),
)
  ;

  Object? s44() => GlassSurface(
  tint: const Color(0xFF0066D6).withValues(alpha: 0.75),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s45() => GlassSurface(
  tint: const Color(0xFFB51E50).withValues(alpha: 0.55),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s46() => GlassSurface(
  tint: const Color(0xFF17803D).withValues(alpha: 1.00),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s47() => GlassSurface(
  tint: const Color(0xFF6B30B0).withValues(alpha: 0.75),
  borderRadius: 60,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s48() => GlassSurface(
  tint: const Color(0xFF17803D).withValues(alpha: 0.75),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s49() => GlassSurface(
  tint: const Color(0xFFB94311).withValues(alpha: 0.75),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s50() => GlassSurface(
  tint: const Color(0xFFB51E50).withValues(alpha: 0.75),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s51() => GlassSurface(
  tint: const Color(0xFF6B30B0).withValues(alpha: 0.75),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s52() => GlassSurface(
  tint: const Color(0xFF0066D6).withValues(alpha: 0.50),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s53() => GlassSurface(
  tint: const Color(0xFF0066D6).withValues(alpha: 1.00),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s54() => GlassSurface(
  tint: const Color(0xFF0066D6).withValues(alpha: 0.75),
  borderRadius: 12,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s55() => GlassSurface(
  tint: const Color(0xFF0066D6).withValues(alpha: 0.75),
  borderRadius: 36,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s56() => GlassSurface(
  tint: const Color(0xFF0066D6).withValues(alpha: 0.75),
  borderRadius: 60,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s57() => GlassSurface(
  tint: const Color(0xFF0066D6).withValues(alpha: 0.75),
  borderRadius: 40,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s58() => GlassSurface(
  tint: const Color(0xFF0066D6).withValues(alpha: 0.50),
  borderRadius: 12,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s59() => GlassSurface(
  tint: const Color(0xFF6B30B0).withValues(alpha: 1.00),
  borderRadius: 60,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s60() => Container(
  decoration: const ShapeDecoration(
    color: Color(0x14FFFFFF),
    shape: SuperellipseBorder(radius: 36),
  ),
)
  ;

  Object? s61() => Container(
  width: 240,
  height: 160,
  decoration: const ShapeDecoration(
    color: Color(0xE60066D6),
    shape: SuperellipseBorder(
      radius: 56,
      cornerExponent: 5.0,
      side: BorderSide(color: Color(0xFFFFFFFF), width: 2.0),
    ),
  ),
)
  ;

  Object? s62() => Container(
  width: 240,
  height: 160,
  decoration: const ShapeDecoration(
    color: Color(0xE60066D6),
    shape: SuperellipseBorder(
      radius: 56,
      cornerExponent: 2.0,
      side: BorderSide(color: Color(0xFFFFFFFF), width: 2.0),
    ),
  ),
)
  ;

  Object? s63() => Container(
  width: 240,
  height: 160,
  decoration: const ShapeDecoration(
    color: Color(0xE60066D6),
    shape: SuperellipseBorder(
      radius: 80,
      cornerExponent: 8.0,
      side: BorderSide(color: Color(0xFFFFFFFF), width: 2.0),
    ),
  ),
)
  ;

  Object? s64() => Container(
  width: 240,
  height: 160,
  decoration: const ShapeDecoration(
    color: Color(0xE60066D6),
    shape: SuperellipseBorder(
      radius: 20,
      cornerExponent: 5.0,
    ),
  ),
)
  ;

  Object? s65() => Container(
  width: 240,
  height: 160,
  decoration: const ShapeDecoration(
    color: Color(0xE60066D6),
    shape: SuperellipseBorder(
      radius: 0,
      cornerExponent: 5.0,
      side: BorderSide(color: Color(0xFFFFFFFF), width: 2.0),
    ),
  ),
)
  ;

  Object? s66() => Container(
  width: 240,
  height: 160,
  decoration: const ShapeDecoration(
    color: Color(0xE60066D6),
    shape: SuperellipseBorder(
      radius: 40,
      cornerExponent: 5.0,
      side: BorderSide(color: Color(0xFFFFFFFF), width: 2.0),
    ),
  ),
)
  ;

  Object? s67() => Container(
  width: 240,
  height: 160,
  decoration: const ShapeDecoration(
    color: Color(0xE60066D6),
    shape: SuperellipseBorder(
      radius: 80,
      cornerExponent: 5.0,
      side: BorderSide(color: Color(0xFFFFFFFF), width: 2.0),
    ),
  ),
)
  ;

  Object? s68() => Container(
  width: 240,
  height: 160,
  decoration: const ShapeDecoration(
    color: Color(0xE60066D6),
    shape: SuperellipseBorder(
      radius: 56,
      cornerExponent: 8.0,
      side: BorderSide(color: Color(0xFFFFFFFF), width: 2.0),
    ),
  ),
)
  ;

  Object? s69() => Container(
  width: 240,
  height: 160,
  decoration: const ShapeDecoration(
    color: Color(0xE60066D6),
    shape: SuperellipseBorder(
      radius: 56,
      cornerExponent: 5.0,
    ),
  ),
)
  ;

  Object? s70() => Container(
  width: 240,
  height: 160,
  decoration: const ShapeDecoration(
    color: Color(0xE60066D6),
    shape: SuperellipseBorder(
      radius: 56,
      cornerExponent: 5.0,
      side: BorderSide(color: Color(0xFFFFFFFF), width: 3.0),
    ),
  ),
)
  ;

  Object? s71() => Container(
  width: 240,
  height: 160,
  decoration: const ShapeDecoration(
    color: Color(0xE60066D6),
    shape: SuperellipseBorder(
      radius: 56,
      cornerExponent: 5.0,
      side: BorderSide(color: Color(0xFFFFFFFF), width: 6.0),
    ),
  ),
)
  ;

  Object? s72() => Container(
  width: 240,
  height: 160,
  decoration: const ShapeDecoration(
    color: Color(0xE617803D),
    shape: SuperellipseBorder(
      radius: 56,
      cornerExponent: 5.0,
      side: BorderSide(color: Color(0xFFFFFFFF), width: 2.0),
    ),
  ),
)
  ;

  Object? s73() => Container(
  width: 240,
  height: 160,
  decoration: const ShapeDecoration(
    color: Color(0xE6B51E50),
    shape: SuperellipseBorder(
      radius: 56,
      cornerExponent: 5.0,
      side: BorderSide(color: Color(0xFFFFFFFF), width: 2.0),
    ),
  ),
)
  ;

  Object? s74() => Container(
  width: 240,
  height: 160,
  decoration: const ShapeDecoration(
    color: Color(0xE62A2A33),
    shape: SuperellipseBorder(
      radius: 56,
      cornerExponent: 5.0,
      side: BorderSide(color: Color(0xFFFFFFFF), width: 2.0),
    ),
  ),
)
  ;

  Object? s75() => Container(
  width: 240,
  height: 160,
  decoration: const ShapeDecoration(
    color: Color(0xE60066D6),
    shape: SuperellipseBorder(
      radius: 0,
      cornerExponent: 2.0,
    ),
  ),
)
  ;

  Object? s76() => Container(
  width: 240,
  height: 160,
  decoration: const ShapeDecoration(
    color: Color(0xE62A2A33),
    shape: SuperellipseBorder(
      radius: 80,
      cornerExponent: 8.0,
      side: BorderSide(color: Color(0xFFFFFFFF), width: 6.0),
    ),
  ),
)
  ;

  Object? s77() => const GlassSurface(
  borderRadius: 44,
  child: SizedBox(
    width: 240,
    height: 160,
    child: GlassConcentricRectangle(inset: 10, color: Color(0x330A84FF)),
  ),
)
  ;

  Object? s78() => const GlassSurface(
  borderRadius: 44,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 12,
      minimum: 6,
      color: Color(0x2EFFFFFF),
      child: GlassConcentricRectangle(
        inset: 12,
        minimum: 6,
        color: Color(0x2EFFFFFF),
      ),
    ),
  ),
)
  ;

  Object? s79() => const GlassSurface(
  borderRadius: 64,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 12,
      minimum: 6,
      color: Color(0x2EFFFFFF),
      child: GlassConcentricRectangle(
        inset: 12,
        minimum: 6,
        color: Color(0x2EFFFFFF),
        child: GlassConcentricRectangle(
          inset: 12,
          minimum: 6,
          color: Color(0x2EFFFFFF),
        ),
      ),
    ),
  ),
)
  ;

  Object? s80() => const GlassSurface(
  borderRadius: 28,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 5,
      minimum: 6,
      color: Color(0x2EFFFFFF),
      child: GlassConcentricRectangle(
        inset: 5,
        minimum: 6,
        color: Color(0x2EFFFFFF),
      ),
    ),
  ),
)
  ;

  Object? s81() => const GlassSurface(
  borderRadius: 44,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 16,
      minimum: 6,
      color: Color(0x2EFFFFFF),
    ),
  ),
)
  ;

  Object? s82() => const GlassSurface(
  borderRadius: 16,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 12,
      minimum: 6,
      color: Color(0x2EFFFFFF),
      child: GlassConcentricRectangle(
        inset: 12,
        minimum: 6,
        color: Color(0x2EFFFFFF),
      ),
    ),
  ),
)
  ;

  Object? s83() => const GlassSurface(
  borderRadius: 40,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 12,
      minimum: 6,
      color: Color(0x2EFFFFFF),
      child: GlassConcentricRectangle(
        inset: 12,
        minimum: 6,
        color: Color(0x2EFFFFFF),
      ),
    ),
  ),
)
  ;

  Object? s84() => const GlassSurface(
  borderRadius: 64,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 12,
      minimum: 6,
      color: Color(0x2EFFFFFF),
      child: GlassConcentricRectangle(
        inset: 12,
        minimum: 6,
        color: Color(0x2EFFFFFF),
      ),
    ),
  ),
)
  ;

  Object? s85() => const GlassSurface(
  borderRadius: 44,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 4,
      minimum: 6,
      color: Color(0x2EFFFFFF),
      child: GlassConcentricRectangle(
        inset: 4,
        minimum: 6,
        color: Color(0x2EFFFFFF),
      ),
    ),
  ),
)
  ;

  Object? s86() => const GlassSurface(
  borderRadius: 44,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 14,
      minimum: 6,
      color: Color(0x2EFFFFFF),
      child: GlassConcentricRectangle(
        inset: 14,
        minimum: 6,
        color: Color(0x2EFFFFFF),
      ),
    ),
  ),
)
  ;

  Object? s87() => const GlassSurface(
  borderRadius: 44,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 24,
      minimum: 6,
      color: Color(0x2EFFFFFF),
      child: GlassConcentricRectangle(
        inset: 24,
        minimum: 6,
        color: Color(0x2EFFFFFF),
      ),
    ),
  ),
)
  ;

  Object? s88() => const GlassSurface(
  borderRadius: 44,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 12,
      color: Color(0x2EFFFFFF),
      child: GlassConcentricRectangle(
        inset: 12,
        color: Color(0x2EFFFFFF),
      ),
    ),
  ),
)
  ;

  Object? s89() => const GlassSurface(
  borderRadius: 44,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 12,
      minimum: 10,
      color: Color(0x2EFFFFFF),
      child: GlassConcentricRectangle(
        inset: 12,
        minimum: 10,
        color: Color(0x2EFFFFFF),
      ),
    ),
  ),
)
  ;

  Object? s90() => const GlassSurface(
  borderRadius: 44,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 12,
      minimum: 20,
      color: Color(0x2EFFFFFF),
      child: GlassConcentricRectangle(
        inset: 12,
        minimum: 20,
        color: Color(0x2EFFFFFF),
      ),
    ),
  ),
)
  ;

  Object? s91() => const GlassSurface(
  borderRadius: 44,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 12,
      minimum: 6,
      color: Color(0x2EFFFFFF),
    ),
  ),
)
  ;

  Object? s92() => const GlassSurface(
  borderRadius: 44,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 12,
      minimum: 6,
      color: Color(0x2EFFFFFF),
      child: GlassConcentricRectangle(
        inset: 12,
        minimum: 6,
        color: Color(0x2EFFFFFF),
        child: GlassConcentricRectangle(
          inset: 12,
          minimum: 6,
          color: Color(0x2EFFFFFF),
        ),
      ),
    ),
  ),
)
  ;

  Object? s93() => const GlassSurface(
  borderRadius: 16,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 4,
      color: Color(0x2EFFFFFF),
    ),
  ),
)
  ;

  Object? s94() => const GlassSurface(
  borderRadius: 64,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 24,
      minimum: 20,
      color: Color(0x2EFFFFFF),
      child: GlassConcentricRectangle(
        inset: 24,
        minimum: 20,
        color: Color(0x2EFFFFFF),
        child: GlassConcentricRectangle(
          inset: 24,
          minimum: 20,
          color: Color(0x2EFFFFFF),
        ),
      ),
    ),
  ),
)
  ;

  Future<void> s95() async {
// Glass that can be pulled:
GlassSurface(draggable: true, stretch: 1.6, child: const Text('Pull me'));

// A spring for your own motion:
controller.animateWith(
  GlassSpring(start: controller.value, end: 1, dampingRatio: 0.8),
);
  }

  Future<void> s96() async {
controller.animateWith(
  GlassSpring(
    start: controller.value,
    end: 1,
    velocity: 2.0,
    dampingRatio: 0.55,
    frequency: 1.8,
  ),
);
  }

  Future<void> s97() async {
controller.animateWith(
  GlassSpring(
    start: controller.value,
    end: 1,
    velocity: 2.0,
    dampingRatio: 0.25,
    frequency: 1.8,
  ),
);
  }

  Future<void> s98() async {
controller.animateWith(
  GlassSpring(
    start: controller.value,
    end: 1,
    velocity: 2.0,
    dampingRatio: 1.00,
    frequency: 1.8,
  ),
);
  }

  Future<void> s99() async {
controller.animateWith(
  GlassSpring(
    start: controller.value,
    end: 1,
    velocity: 2.0,
    dampingRatio: 0.80,
    frequency: 0.8,
  ),
);
  }

  Future<void> s100() async {
controller.animateWith(
  GlassSpring(
    start: controller.value,
    end: 1,
    velocity: 2.0,
    dampingRatio: 0.15,
    frequency: 1.8,
  ),
);
  }

  Future<void> s101() async {
controller.animateWith(
  GlassSpring(
    start: controller.value,
    end: 1,
    velocity: 2.0,
    dampingRatio: 0.82,
    frequency: 1.8,
  ),
);
  }

  Future<void> s102() async {
controller.animateWith(
  GlassSpring(
    start: controller.value,
    end: 1,
    velocity: 2.0,
    dampingRatio: 1.50,
    frequency: 1.8,
  ),
);
  }

  Future<void> s103() async {
controller.animateWith(
  GlassSpring(
    start: controller.value,
    end: 1,
    velocity: 2.0,
    dampingRatio: 0.55,
    frequency: 0.6,
  ),
);
  }

  Future<void> s104() async {
controller.animateWith(
  GlassSpring(
    start: controller.value,
    end: 1,
    velocity: 2.0,
    dampingRatio: 0.55,
    frequency: 2.3,
  ),
);
  }

  Future<void> s105() async {
controller.animateWith(
  GlassSpring(
    start: controller.value,
    end: 1,
    velocity: 2.0,
    dampingRatio: 0.55,
    frequency: 4.0,
  ),
);
  }

  Future<void> s106() async {
controller.animateWith(
  GlassSpring(
    start: controller.value,
    end: 1,
    velocity: 0.0,
    dampingRatio: 0.55,
    frequency: 1.8,
  ),
);
  }

  Future<void> s107() async {
controller.animateWith(
  GlassSpring(
    start: controller.value,
    end: 1,
    velocity: 3.0,
    dampingRatio: 0.55,
    frequency: 1.8,
  ),
);
  }

  Future<void> s108() async {
controller.animateWith(
  GlassSpring(
    start: controller.value,
    end: 1,
    velocity: 6.0,
    dampingRatio: 0.55,
    frequency: 1.8,
  ),
);
  }

  Future<void> s109() async {
controller.animateWith(
  GlassSpring(
    start: controller.value,
    end: 1,
    velocity: 0.0,
    dampingRatio: 0.15,
    frequency: 0.6,
  ),
);
  }

  Future<void> s110() async {
controller.animateWith(
  GlassSpring(
    start: controller.value,
    end: 1,
    velocity: 6.0,
    dampingRatio: 1.50,
    frequency: 4.0,
  ),
);
  }

  Object? s111() => GlassLayerGroup(
  child: Row(
    children: const [
      GlassSurface(child: Text('One')),
      SizedBox(width: 10),
      GlassSurface(child: Text('Two')),
    ],
  ),
)
  ;

  Future<Object?> s112() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 325);

return GlassLayerGroup(
  light: light,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 10,
    children: const [
      GlassSurface(child: Text('Back')),
      GlassSurface(draggable: true, child: Text('Play')),
      GlassSurface(child: Text('Next')),
    ],
  ),
);
  }

  Object? s113() => Row(
  mainAxisSize: MainAxisSize.min,
  spacing: 10,
  children: const [
    GlassSurface(child: Text('Back')),
    GlassSurface(draggable: true, child: Text('Play')),
    GlassSurface(child: Text('Next')),
  ],
)
  ;

  Future<Object?> s114() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 325, spin: 45);

return GlassLayerGroup(
  light: light,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 10,
    children: const [
      GlassSurface(child: Text('Back')),
      GlassSurface(draggable: true, child: Text('Play')),
      GlassSurface(child: Text('Next')),
    ],
  ),
);
  }

  Future<Object?> s115() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 325);

return GlassLayerGroup(
  light: light,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: const [
      GlassSurface(child: Text('Back')),
      GlassSurface(draggable: true, child: Text('Play')),
      GlassSurface(child: Text('Next')),
    ],
  ),
);
  }

  Future<Object?> s116() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 0);

return GlassLayerGroup(
  light: light,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 10,
    children: const [
      GlassSurface(child: Text('Back')),
      GlassSurface(draggable: true, child: Text('Play')),
      GlassSurface(child: Text('Next')),
    ],
  ),
);
  }

  Future<Object?> s117() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 180);

return GlassLayerGroup(
  light: light,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 10,
    children: const [
      GlassSurface(child: Text('Back')),
      GlassSurface(draggable: true, child: Text('Play')),
      GlassSurface(child: Text('Next')),
    ],
  ),
);
  }

  Future<Object?> s118() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 360);

return GlassLayerGroup(
  light: light,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 10,
    children: const [
      GlassSurface(child: Text('Back')),
      GlassSurface(draggable: true, child: Text('Play')),
      GlassSurface(child: Text('Next')),
    ],
  ),
);
  }

  Future<Object?> s119() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 325, spin: 90);

return GlassLayerGroup(
  light: light,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 10,
    children: const [
      GlassSurface(child: Text('Back')),
      GlassSurface(draggable: true, child: Text('Play')),
      GlassSurface(child: Text('Next')),
    ],
  ),
);
  }

  Future<Object?> s120() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 325);

return GlassLayerGroup(
  light: light,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: const [
      GlassSurface(child: Text('Back')),
      GlassSurface(draggable: true, child: Text('Play')),
      GlassSurface(child: Text('Next')),
    ],
  ),
);
  }

  Future<Object?> s121() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 325);

return GlassLayerGroup(
  light: light,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 24,
    children: const [
      GlassSurface(child: Text('Back')),
      GlassSurface(draggable: true, child: Text('Play')),
      GlassSurface(child: Text('Next')),
    ],
  ),
);
  }

  Future<Object?> s122() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 325);

return GlassLayerGroup(
  light: light,
  shareBackdrop: false,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 10,
    children: const [
      GlassSurface(child: Text('Back')),
      GlassSurface(draggable: true, child: Text('Play')),
      GlassSurface(child: Text('Next')),
    ],
  ),
);
  }

  Future<Object?> s123() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 0);

return GlassLayerGroup(
  light: light,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: const [
      GlassSurface(child: Text('Back')),
      GlassSurface(draggable: true, child: Text('Play')),
      GlassSurface(child: Text('Next')),
    ],
  ),
);
  }

  Object? s124() => Row(
  mainAxisSize: MainAxisSize.min,
  spacing: 24,
  children: const [
    GlassSurface(child: Text('Back')),
    GlassSurface(draggable: true, child: Text('Play')),
    GlassSurface(child: Text('Next')),
  ],
)
  ;

  Object? s125() => GlassMerge(
  spacing: 28, // closer than this, glass flows together
  child: Row(
    children: const [
      GlassSurface(glassUnion: 'zoom', child: Text('One')),
      SizedBox(width: 10),
      GlassSurface(draggable: true, child: Text('Two')),
    ],
  ),
)
  ;

  Object? s126() => GlassMerge(
  spacing: 8,
  child: Row(
    spacing: 20,
    children: [
      for (var i = 0; i < 3; i++)
        GlassSurface(
          glassId: i,
          child: Icon(icons[i]),
        ),
    ],
  ),
)
  ;

  Object? s127() => GlassMerge(
  spacing: 40,
  child: Row(
    spacing: 12,
    children: [
      for (var i = 0; i < 3; i++)
        GlassSurface(
          glassId: i,
          child: Icon(icons[i]),
        ),
    ],
  ),
)
  ;

  Object? s128() => GlassMerge(
  spacing: 28,
  child: Row(
    spacing: 24,
    children: [
      for (var i = 0; i < 3; i++)
        GlassSurface(
          glassId: i,
          glassUnion: 'tools',
          child: Icon(icons[i]),
        ),
    ],
  ),
)
  ;

  Object? s129() => GlassMerge(
  spacing: 28,
  tint: const Color(0x99007AFF),
  child: Row(
    spacing: 20,
    children: [
      for (var i = 0; i < 3; i++)
        GlassSurface(
          glassId: i,
          child: Icon(icons[i]),
        ),
    ],
  ),
)
  ;

  Object? s130() => GlassMerge(
  spacing: 0,
  child: Row(
    spacing: 20,
    children: [
      for (var i = 0; i < 3; i++)
        GlassSurface(
          glassId: i,
          child: Icon(icons[i]),
        ),
    ],
  ),
)
  ;

  Object? s131() => GlassMerge(
  spacing: 30,
  child: Row(
    spacing: 20,
    children: [
      for (var i = 0; i < 3; i++)
        GlassSurface(
          glassId: i,
          child: Icon(icons[i]),
        ),
    ],
  ),
)
  ;

  Object? s132() => GlassMerge(
  spacing: 60,
  child: Row(
    spacing: 20,
    children: [
      for (var i = 0; i < 3; i++)
        GlassSurface(
          glassId: i,
          child: Icon(icons[i]),
        ),
    ],
  ),
)
  ;

  Object? s133() => GlassMerge(
  spacing: 28,
  child: Row(
    spacing: 0,
    children: [
      for (var i = 0; i < 3; i++)
        GlassSurface(
          glassId: i,
          child: Icon(icons[i]),
        ),
    ],
  ),
)
  ;

  Object? s134() => GlassMerge(
  spacing: 28,
  child: Row(
    spacing: 24,
    children: [
      for (var i = 0; i < 3; i++)
        GlassSurface(
          glassId: i,
          child: Icon(icons[i]),
        ),
    ],
  ),
)
  ;

  Object? s135() => GlassMerge(
  spacing: 28,
  child: Row(
    spacing: 48,
    children: [
      for (var i = 0; i < 3; i++)
        GlassSurface(
          glassId: i,
          child: Icon(icons[i]),
        ),
    ],
  ),
)
  ;

  Object? s136() => GlassMerge(
  spacing: 28,
  child: Row(
    spacing: 20,
    children: [
      for (var i = 0; i < 2; i++)
        GlassSurface(
          glassId: i,
          child: Icon(icons[i]),
        ),
    ],
  ),
)
  ;

  Object? s137() => GlassMerge(
  spacing: 28,
  child: Row(
    spacing: 20,
    children: [
      for (var i = 0; i < 5; i++)
        GlassSurface(
          glassId: i,
          child: Icon(icons[i]),
        ),
    ],
  ),
)
  ;

  Object? s138() => GlassMerge(
  spacing: 28,
  child: Row(
    spacing: 20,
    children: [
      for (var i = 0; i < 3; i++)
        GlassSurface(
          glassId: i,
          glassUnion: 'tools',
          child: Icon(icons[i]),
        ),
    ],
  ),
)
  ;

  Object? s139() => GlassMerge(
  spacing: 28,
  child: Row(
    spacing: 20,
    children: [
      for (var i = 0; i < 3; i++)
        GlassSurface(
          glassId: i,
          child: Icon(icons[i]),
        ),
    ],
  ),
)
  ;

  Object? s140() => GlassMerge(
  spacing: 28,
  tint: const Color(0x991E9E48),
  child: Row(
    spacing: 20,
    children: [
      for (var i = 0; i < 3; i++)
        GlassSurface(
          glassId: i,
          child: Icon(icons[i]),
        ),
    ],
  ),
)
  ;

  Object? s141() => GlassMerge(
  spacing: 28,
  tint: const Color(0x99E0245E),
  child: Row(
    spacing: 20,
    children: [
      for (var i = 0; i < 3; i++)
        GlassSurface(
          glassId: i,
          child: Icon(icons[i]),
        ),
    ],
  ),
)
  ;

  Object? s142() => GlassMerge(
  spacing: 0,
  child: Row(
    spacing: 0,
    children: [
      for (var i = 0; i < 2; i++)
        GlassSurface(
          glassId: i,
          glassUnion: 'tools',
          child: Icon(icons[i]),
        ),
    ],
  ),
)
  ;

  Object? s143() => GlassMerge(
  spacing: 60,
  tint: const Color(0x99E0245E),
  child: Row(
    spacing: 48,
    children: [
      for (var i = 0; i < 5; i++)
        GlassSurface(
          glassId: i,
          child: Icon(icons[i]),
        ),
    ],
  ),
)
  ;

  Object? s144() => GlassMerge(
  spacing: 24,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (open)
        const GlassSurface(glassId: 'photo', child: Icon(Icons.photo)),
      GlassSurface(
        glassId: 'toggle',
        onPressed: () => setState(() => open = !open),
        child: const Icon(Icons.add),
      ),
    ],
  ),
)
  ;

  Object? s145() => GlassMerge(
  spacing: 28,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      if (open) ...[
          const GlassSurface(
            glassId: 'photo',
            child: Icon(Icons.photo),
          ),
          const GlassSurface(
            glassId: 'mic',
            child: Icon(Icons.mic),
          ),
          const GlassSurface(
            glassId: 'videocam',
            child: Icon(Icons.videocam),
          ),
      ],
      GlassSurface(
        glassId: 'toggle',
        onPressed: () => setState(() => open = !open),
        child: const Icon(Icons.add),
      ),
    ],
  ),
)
  ;

  Object? s146() => GlassMerge(
  spacing: 48,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      if (open) ...[
          const GlassSurface(
            glassId: 'photo',
            child: Icon(Icons.photo),
          ),
          const GlassSurface(
            glassId: 'mic',
            child: Icon(Icons.mic),
          ),
          const GlassSurface(
            glassId: 'videocam',
            child: Icon(Icons.videocam),
          ),
          const GlassSurface(
            glassId: 'place',
            child: Icon(Icons.place),
          ),
      ],
      GlassSurface(
        glassId: 'toggle',
        onPressed: () => setState(() => open = !open),
        child: const Icon(Icons.add),
      ),
    ],
  ),
)
  ;

  Object? s147() => GlassMerge(
  spacing: 28,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      if (open) ...[
          const GlassSurface(
            glassId: 'photo',
            glassTransition: GlassTransition.materialize,
            child: Icon(Icons.photo),
          ),
          const GlassSurface(
            glassId: 'mic',
            glassTransition: GlassTransition.materialize,
            child: Icon(Icons.mic),
          ),
          const GlassSurface(
            glassId: 'videocam',
            glassTransition: GlassTransition.materialize,
            child: Icon(Icons.videocam),
          ),
      ],
      GlassSurface(
        glassId: 'toggle',
        onPressed: () => setState(() => open = !open),
        child: const Icon(Icons.add),
      ),
    ],
  ),
)
  ;

  Object? s148() => GlassMerge(
  spacing: 28,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      if (open) ...[
          const GlassSurface(
            glassId: 'photo',
            child: Icon(Icons.photo),
          ),
      ],
      GlassSurface(
        glassId: 'toggle',
        onPressed: () => setState(() => open = !open),
        child: const Icon(Icons.add),
      ),
    ],
  ),
)
  ;

  Object? s149() => GlassMerge(
  spacing: 28,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      if (open) ...[
          const GlassSurface(
            glassId: 'photo',
            child: Icon(Icons.photo),
          ),
          const GlassSurface(
            glassId: 'mic',
            child: Icon(Icons.mic),
          ),
          const GlassSurface(
            glassId: 'videocam',
            child: Icon(Icons.videocam),
          ),
          const GlassSurface(
            glassId: 'place',
            child: Icon(Icons.place),
          ),
      ],
      GlassSurface(
        glassId: 'toggle',
        onPressed: () => setState(() => open = !open),
        child: const Icon(Icons.add),
      ),
    ],
  ),
)
  ;

  Object? s150() => GlassMerge(
  spacing: 0,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      if (open) ...[
          const GlassSurface(
            glassId: 'photo',
            child: Icon(Icons.photo),
          ),
          const GlassSurface(
            glassId: 'mic',
            child: Icon(Icons.mic),
          ),
          const GlassSurface(
            glassId: 'videocam',
            child: Icon(Icons.videocam),
          ),
      ],
      GlassSurface(
        glassId: 'toggle',
        onPressed: () => setState(() => open = !open),
        child: const Icon(Icons.add),
      ),
    ],
  ),
)
  ;

  Object? s151() => GlassMerge(
  spacing: 30,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      if (open) ...[
          const GlassSurface(
            glassId: 'photo',
            child: Icon(Icons.photo),
          ),
          const GlassSurface(
            glassId: 'mic',
            child: Icon(Icons.mic),
          ),
          const GlassSurface(
            glassId: 'videocam',
            child: Icon(Icons.videocam),
          ),
      ],
      GlassSurface(
        glassId: 'toggle',
        onPressed: () => setState(() => open = !open),
        child: const Icon(Icons.add),
      ),
    ],
  ),
)
  ;

  Object? s152() => GlassMerge(
  spacing: 60,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      if (open) ...[
          const GlassSurface(
            glassId: 'photo',
            child: Icon(Icons.photo),
          ),
          const GlassSurface(
            glassId: 'mic',
            child: Icon(Icons.mic),
          ),
          const GlassSurface(
            glassId: 'videocam',
            child: Icon(Icons.videocam),
          ),
      ],
      GlassSurface(
        glassId: 'toggle',
        onPressed: () => setState(() => open = !open),
        child: const Icon(Icons.add),
      ),
    ],
  ),
)
  ;

  Object? s153() => GlassMerge(
  spacing: 28,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      if (open) ...[
          const GlassSurface(
            glassId: 'photo',
            glassTransition: GlassTransition.identity,
            child: Icon(Icons.photo),
          ),
          const GlassSurface(
            glassId: 'mic',
            glassTransition: GlassTransition.identity,
            child: Icon(Icons.mic),
          ),
          const GlassSurface(
            glassId: 'videocam',
            glassTransition: GlassTransition.identity,
            child: Icon(Icons.videocam),
          ),
      ],
      GlassSurface(
        glassId: 'toggle',
        onPressed: () => setState(() => open = !open),
        child: const Icon(Icons.add),
      ),
    ],
  ),
)
  ;

  Object? s154() => GlassMerge(
  spacing: 28,
  tint: const Color(0x99007AFF),
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      if (open) ...[
          const GlassSurface(
            glassId: 'photo',
            child: Icon(Icons.photo),
          ),
          const GlassSurface(
            glassId: 'mic',
            child: Icon(Icons.mic),
          ),
          const GlassSurface(
            glassId: 'videocam',
            child: Icon(Icons.videocam),
          ),
      ],
      GlassSurface(
        glassId: 'toggle',
        onPressed: () => setState(() => open = !open),
        child: const Icon(Icons.add),
      ),
    ],
  ),
)
  ;

  Object? s155() => GlassMerge(
  spacing: 28,
  tint: const Color(0x991E9E48),
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      if (open) ...[
          const GlassSurface(
            glassId: 'photo',
            child: Icon(Icons.photo),
          ),
          const GlassSurface(
            glassId: 'mic',
            child: Icon(Icons.mic),
          ),
          const GlassSurface(
            glassId: 'videocam',
            child: Icon(Icons.videocam),
          ),
      ],
      GlassSurface(
        glassId: 'toggle',
        onPressed: () => setState(() => open = !open),
        child: const Icon(Icons.add),
      ),
    ],
  ),
)
  ;

  Object? s156() => GlassMerge(
  spacing: 28,
  tint: const Color(0x99E0245E),
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      if (open) ...[
          const GlassSurface(
            glassId: 'photo',
            child: Icon(Icons.photo),
          ),
          const GlassSurface(
            glassId: 'mic',
            child: Icon(Icons.mic),
          ),
          const GlassSurface(
            glassId: 'videocam',
            child: Icon(Icons.videocam),
          ),
      ],
      GlassSurface(
        glassId: 'toggle',
        onPressed: () => setState(() => open = !open),
        child: const Icon(Icons.add),
      ),
    ],
  ),
)
  ;

  Object? s157() => GlassMerge(
  spacing: 0,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      if (open) ...[
          const GlassSurface(
            glassId: 'photo',
            child: Icon(Icons.photo),
          ),
      ],
      GlassSurface(
        glassId: 'toggle',
        onPressed: () => setState(() => open = !open),
        child: const Icon(Icons.add),
      ),
    ],
  ),
)
  ;

  Object? s158() => GlassMerge(
  spacing: 60,
  tint: const Color(0x99E0245E),
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      if (open) ...[
          const GlassSurface(
            glassId: 'photo',
            glassTransition: GlassTransition.identity,
            child: Icon(Icons.photo),
          ),
          const GlassSurface(
            glassId: 'mic',
            glassTransition: GlassTransition.identity,
            child: Icon(Icons.mic),
          ),
          const GlassSurface(
            glassId: 'videocam',
            glassTransition: GlassTransition.identity,
            child: Icon(Icons.videocam),
          ),
          const GlassSurface(
            glassId: 'place',
            glassTransition: GlassTransition.identity,
            child: Icon(Icons.place),
          ),
      ],
      GlassSurface(
        glassId: 'toggle',
        onPressed: () => setState(() => open = !open),
        child: const Icon(Icons.add),
      ),
    ],
  ),
)
  ;

  Future<Object?> s159() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 325, spin: 45);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Moving light')),
);
  }

  Future<Object?> s160() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 325);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Lit glass')),
);
  }

  Future<Object?> s161() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 90);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Lit glass')),
);
  }

  Future<Object?> s162() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 180);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Lit glass')),
);
  }

  Future<Object?> s163() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 325, spin: 45);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Lit glass')),
);
  }

  Future<Object?> s164() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 0);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Lit glass')),
);
  }

  Future<Object?> s165() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 360);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Lit glass')),
);
  }

  Future<Object?> s166() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 325, spin: 90);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Lit glass')),
);
  }

  Future<Object?> s167() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 360, spin: 90);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Lit glass')),
);
  }

  Object? s168() => GlassScene(
  background: Image.asset('assets/sea.webp', fit: BoxFit.cover),
  child: const Center(child: GlassSurface(child: Text('Hello'))),
)
  ;

  Object? s169() => GlassScene(
  background: Image.asset('assets/arcs.webp', fit: BoxFit.cover),
  child: Center(
    child: GlassSurface(
      spec: GlassOpticalSpec.iosClear,
      borderRadius: 40,
      draggable: true,
      child: const Text('Hello'),
    ),
  ),
)
  ;

  Object? s170() => GlassScene(
  background: Image.asset('assets/arcs.webp', fit: BoxFit.cover),
  child: Center(
    child: GlassSurface(
      spec: GlassOpticalSpec.droplet,
      borderRadius: 50,
      draggable: true,
      child: const Text('Hello'),
    ),
  ),
)
  ;

  Object? s171() => GlassScene(
  background: Image.asset('assets/orbits.webp', fit: BoxFit.cover),
  child: Center(
    child: GlassSurface(
      spec: GlassOpticalSpec.iosRegular,
      borderRadius: 40,
      draggable: true,
      child: const Text('Hello'),
    ),
  ),
)
  ;

  Object? s172() => GlassScene(
  background: Image.asset('assets/orbits.webp', fit: BoxFit.cover),
  child: Center(
    child: GlassSurface(
      spec: GlassOpticalSpec.iosClear,
      borderRadius: 40,
      draggable: true,
      child: const Text('Hello'),
    ),
  ),
)
  ;

  Object? s173() => GlassScene(
  background: Image.asset('assets/ribbon.webp', fit: BoxFit.cover),
  child: Center(
    child: GlassSurface(
      spec: GlassOpticalSpec.iosClear,
      borderRadius: 40,
      draggable: true,
      child: const Text('Hello'),
    ),
  ),
)
  ;

  Object? s174() => GlassScene(
  background: Image.asset('assets/arcs.webp', fit: BoxFit.cover),
  child: Center(
    child: GlassSurface(
      spec: GlassOpticalSpec.iosRegular,
      borderRadius: 40,
      draggable: true,
      child: const Text('Hello'),
    ),
  ),
)
  ;

  Object? s175() => GlassScene(
  background: Image.asset('assets/arcs.webp', fit: BoxFit.cover),
  child: Center(
    child: GlassSurface(
      spec: GlassOpticalSpec.droplet,
      borderRadius: 40,
      draggable: true,
      child: const Text('Hello'),
    ),
  ),
)
  ;

  Object? s176() => GlassScene(
  background: Image.asset('assets/arcs.webp', fit: BoxFit.cover),
  child: Center(
    child: GlassSurface(
      spec: GlassOpticalSpec.iosClear,
      borderRadius: 8,
      draggable: true,
      child: const Text('Hello'),
    ),
  ),
)
  ;

  Object? s177() => GlassScene(
  background: Image.asset('assets/arcs.webp', fit: BoxFit.cover),
  child: Center(
    child: GlassSurface(
      spec: GlassOpticalSpec.iosClear,
      borderRadius: 29,
      draggable: true,
      child: const Text('Hello'),
    ),
  ),
)
  ;

  Object? s178() => GlassScene(
  background: Image.asset('assets/arcs.webp', fit: BoxFit.cover),
  child: Center(
    child: GlassSurface(
      spec: GlassOpticalSpec.iosClear,
      borderRadius: 50,
      draggable: true,
      child: const Text('Hello'),
    ),
  ),
)
  ;

  Object? s179() => GlassScene(
  background: Image.asset('assets/ribbon.webp', fit: BoxFit.cover),
  child: Center(
    child: GlassSurface(
      spec: GlassOpticalSpec.droplet,
      borderRadius: 50,
      draggable: true,
      child: const Text('Hello'),
    ),
  ),
)
  ;

  Object? s180() => GlassBackgroundExtension(
  extent: const EdgeInsetsDirectional.only(start: 88),
  child: const ColoredBox(color: Color(0xFF2563EB)),
)
  ;

  Object? s181() => GlassBackgroundExtension(
  extent: const EdgeInsetsDirectional.only(start: 76),
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s182() => GlassBackgroundExtension(
  extent: const EdgeInsets.only(bottom: 60),
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s183() => GlassBackgroundExtension(
  extent: const EdgeInsets.all(56),
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s184() => GlassBackgroundExtension(
  extent: const EdgeInsetsDirectional.only(start: 96),
  blurSigma: 0,
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s185() => GlassBackgroundExtension(
  extent: const EdgeInsets.only(bottom: 76),
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s186() => GlassBackgroundExtension(
  extent: const EdgeInsets.all(76),
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s187() => GlassBackgroundExtension(
  extent: const EdgeInsetsDirectional.only(start: 56),
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s188() => GlassBackgroundExtension(
  extent: const EdgeInsetsDirectional.only(start: 78),
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s189() => GlassBackgroundExtension(
  extent: const EdgeInsetsDirectional.only(start: 100),
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s190() => GlassBackgroundExtension(
  extent: const EdgeInsetsDirectional.only(start: 76),
  blurSigma: 0,
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s191() => GlassBackgroundExtension(
  extent: const EdgeInsetsDirectional.only(start: 76),
  blurSigma: 15,
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s192() => GlassBackgroundExtension(
  extent: const EdgeInsetsDirectional.only(start: 76),
  blurSigma: 30,
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s193() => GlassBackgroundExtension(
  extent: const EdgeInsetsDirectional.only(start: 56),
  blurSigma: 0,
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s194() => GlassBackgroundExtension(
  extent: const EdgeInsets.all(100),
  blurSigma: 30,
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s195() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(
    onPressed: back,
    semanticsLabel: 'Back',
    child: const Icon(Icons.arrow_back),
  ),
  trailing: GlassPressable(
    onPressed: more,
    semanticsLabel: 'More',
    child: const Icon(Icons.more_horiz),
  ),
)
  ;

  Object? s196() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
)
  ;

  Object? s197() => GlassNavigationBar(
  title: const Text('Library'),
)
  ;

  Object? s198() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
  borderRadius: 36,
)
  ;

  Object? s199() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
  height: 44,
  borderRadius: 14,
)
  ;

  Object? s200() => GlassNavigationBar(
  title: const Text('Library'),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
)
  ;

  Object? s201() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
)
  ;

  Object? s202() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
  height: 44,
)
  ;

  Object? s203() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
  height: 58,
)
  ;

  Object? s204() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
  height: 72,
)
  ;

  Object? s205() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
  borderRadius: 8,
)
  ;

  Object? s206() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
  height: 44,
  borderRadius: 8,
)
  ;

  Object? s207() => GlassNavigationBar(
  title: const Text('Library'),
  height: 72,
  borderRadius: 36,
)
  ;

  Object? s208() => CustomScrollView(
  slivers: [
    const SliverGlassNavigationBar(title: Text('Inbox')),
    SliverList.builder(
      itemBuilder: (context, i) => Text('Message $i'),
    ),
  ],
)
  ;

  Object? s209() => CustomScrollView(
  slivers: [
    SliverGlassNavigationBar(
      title: const Text('Inbox'),
      trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
    ),
    SliverList.builder(
      itemBuilder: (context, i) => Text('Message $i'),
    ),
  ],
)
  ;

  Object? s210() => CustomScrollView(
  slivers: [
    SliverGlassNavigationBar(
      title: const Text('Inbox'),
      trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
      expandedHeight: 140,
    ),
    SliverList.builder(
      itemBuilder: (context, i) => Text('Message $i'),
    ),
  ],
)
  ;

  Object? s211() => CustomScrollView(
  slivers: [
    SliverGlassNavigationBar(
      title: const Text('Inbox'),
      trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
      expandedHeight: 72,
      collapsedHeight: 44,
    ),
    SliverList.builder(
      itemBuilder: (context, i) => Text('Message $i'),
    ),
  ],
)
  ;

  Object? s212() => CustomScrollView(
  slivers: [
    SliverGlassNavigationBar(
      title: const Text('Inbox'),
      trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
      expandedHeight: 72,
    ),
    SliverList.builder(
      itemBuilder: (context, i) => Text('Message $i'),
    ),
  ],
)
  ;

  Object? s213() => CustomScrollView(
  slivers: [
    SliverGlassNavigationBar(
      title: const Text('Inbox'),
      trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
      expandedHeight: 106,
    ),
    SliverList.builder(
      itemBuilder: (context, i) => Text('Message $i'),
    ),
  ],
)
  ;

  Object? s214() => CustomScrollView(
  slivers: [
    SliverGlassNavigationBar(
      title: const Text('Inbox'),
      trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
      collapsedHeight: 44,
    ),
    SliverList.builder(
      itemBuilder: (context, i) => Text('Message $i'),
    ),
  ],
)
  ;

  Object? s215() => CustomScrollView(
  slivers: [
    SliverGlassNavigationBar(
      title: const Text('Inbox'),
      trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
      collapsedHeight: 54,
    ),
    SliverList.builder(
      itemBuilder: (context, i) => Text('Message $i'),
    ),
  ],
)
  ;

  Object? s216() => CustomScrollView(
  slivers: [
    SliverGlassNavigationBar(
      title: const Text('Inbox'),
      trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
      collapsedHeight: 64,
    ),
    SliverList.builder(
      itemBuilder: (context, i) => Text('Message $i'),
    ),
  ],
)
  ;

  Object? s217() => CustomScrollView(
  slivers: [
    SliverGlassNavigationBar(
      title: const Text('Inbox'),
    ),
    SliverList.builder(
      itemBuilder: (context, i) => Text('Message $i'),
    ),
  ],
)
  ;

  Object? s218() => CustomScrollView(
  slivers: [
    SliverGlassNavigationBar(
      title: const Text('Inbox'),
      expandedHeight: 140,
      collapsedHeight: 64,
    ),
    SliverList.builder(
      itemBuilder: (context, i) => Text('Message $i'),
    ),
  ],
)
  ;

  Object? s219() => GlassTabBar(
  items: const [
    GlassTabItem(label: 'Home', icon: Icon(Icons.home)),
    GlassTabItem(label: 'Library', icon: Icon(Icons.library_music)),
  ],
  currentIndex: index,
  onTap: (i) => setState(() => index = i),
  minimized: scrollingDown,
  accessory: const Text('Morning light'),
  searchIcon: const Icon(Icons.search),
  onSearchTap: openSearch,
)
  ;

  Object? s220() => GlassTabBar(
  items: const [
      GlassTabItem(label: 'Listen', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Browse', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Radio', icon: Icon(Icons.circle)),
    ],
  currentIndex: index,
  onTap: (i) => setState(() => index = i),
  searchIcon: const Icon(Icons.search),
  onSearchTap: openSearch,
)
  ;

  Object? s221() => GlassTabBar(
  items: const [
      GlassTabItem(label: 'Listen', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Browse', icon: Icon(Icons.circle), badge: 3),
      GlassTabItem(label: 'Radio', icon: Icon(Icons.circle), badgeLabel: 'New'),
    ],
  currentIndex: index,
  onTap: (i) => setState(() => index = i),
  searchIcon: const Icon(Icons.search),
  onSearchTap: openSearch,
)
  ;

  Object? s222() => GlassTabBar(
  items: const [
      GlassTabItem(label: 'Listen', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Browse', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Radio', icon: Icon(Icons.circle)),
    ],
  currentIndex: index,
  onTap: (i) => setState(() => index = i),
  search: GlassTabSearch(active: open, onActiveChanged: (v) => setState(() => open = v)),
)
  ;

  Object? s223() => GlassTabBar(
  items: const [
      GlassTabItem(label: 'Listen', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Browse', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Radio', icon: Icon(Icons.circle)),
    ],
  currentIndex: index,
  onTap: (i) => setState(() => index = i),
  searchIcon: const Icon(Icons.search),
  onSearchTap: openSearch,
  accessory: const Text('Slow Tide, Mira Vale'),
)
  ;

  Object? s224() => GlassTabBar(
  items: const [
      GlassTabItem(label: 'Listen', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Browse', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Radio', icon: Icon(Icons.circle)),
    ],
  currentIndex: index,
  onTap: (i) => setState(() => index = i),
  minimized: true,
  searchIcon: const Icon(Icons.search),
  onSearchTap: openSearch,
  accessory: const Text('Slow Tide, Mira Vale'),
)
  ;

  Object? s225() => GlassTabBar(
  items: const [
      GlassTabItem(label: 'Listen', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Browse', icon: Icon(Icons.circle)),
    ],
  currentIndex: index,
  onTap: (i) => setState(() => index = i),
  searchIcon: const Icon(Icons.search),
  onSearchTap: openSearch,
)
  ;

  Object? s226() => GlassTabBar(
  items: const [
      GlassTabItem(label: 'Listen', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Browse', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Radio', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Library', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Profile', icon: Icon(Icons.circle)),
    ],
  currentIndex: index,
  onTap: (i) => setState(() => index = i),
  searchIcon: const Icon(Icons.search),
  onSearchTap: openSearch,
)
  ;

  Object? s227() => GlassTabBar(
  items: const [
      GlassTabItem(label: 'Listen', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Browse', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Radio', icon: Icon(Icons.circle)),
    ],
  currentIndex: index,
  onTap: (i) => setState(() => index = i),
)
  ;

  Object? s228() => GlassTabBar(
  items: const [
      GlassTabItem(label: 'Listen', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Browse', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Radio', icon: Icon(Icons.circle)),
    ],
  currentIndex: index,
  onTap: (i) => setState(() => index = i),
  minimized: true,
  searchIcon: const Icon(Icons.search),
  onSearchTap: openSearch,
)
  ;

  Object? s229() => GlassTabBar(
  items: const [
      GlassTabItem(label: 'Listen', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Browse', icon: Icon(Icons.circle), badge: 3),
    ],
  currentIndex: index,
  onTap: (i) => setState(() => index = i),
  minimized: true,
  accessory: const Text('Slow Tide, Mira Vale'),
)
  ;

  Object? s230() => GlassTabBar(
  items: const [
      GlassTabItem(label: 'Listen', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Browse', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Radio', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Library', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Profile', icon: Icon(Icons.circle)),
    ],
  currentIndex: index,
  onTap: (i) => setState(() => index = i),
  search: GlassTabSearch(active: open, onActiveChanged: (v) => setState(() => open = v)),
)
  ;

  Object? s231() => GlassToolbar(
  children: [
    GlassToolbarGroup([
      GlassToolbarItem(
        onPressed: back,
        icon: const Icon(Icons.arrow_back),
        semanticsLabel: 'Back',
      ),
    ]),
    const GlassToolbarSpacer.flexible(),
    GlassToolbarGroup([GlassToolbarItem(onPressed: done, label: 'Done')]),
  ],
)
  ;

  Object? s232() => GlassToolbar(
  children: [
  GlassToolbarGroup([
    GlassToolbarItem(
      onPressed: back,
      icon: const Icon(Icons.arrow_back),
      semanticsLabel: 'Back',
    ),
  ]),
  const GlassToolbarSpacer.flexible(),
  GlassToolbarGroup([
    GlassToolbarItem(
      onPressed: share,
      icon: const Icon(Icons.ios_share),
      semanticsLabel: 'Share',
    ),
    GlassToolbarItem(
      onPressed: favourite,
      icon: const Icon(Icons.favorite_border),
      semanticsLabel: 'Favourite',
    ),
  ]),
  const GlassToolbarSpacer.fixed(),
  GlassToolbarGroup([GlassToolbarItem(onPressed: done, label: 'Done')]),
  ],
)
  ;

  Object? s233() => GlassToolbar(
  children: [
  GlassToolbarGroup([
    GlassToolbarItem(
      onPressed: back,
      icon: const Icon(Icons.arrow_back),
      semanticsLabel: 'Back',
    ),
  ]),
  const GlassToolbarSpacer.flexible(),
  GlassToolbarGroup([
    GlassToolbarItem(
      onPressed: share,
      icon: const Icon(Icons.ios_share),
      semanticsLabel: 'Share',
      badge: 3,
    ),
    GlassToolbarItem(
      onPressed: favourite,
      icon: const Icon(Icons.favorite_border),
      semanticsLabel: 'Favourite',
    ),
  ]),
  const GlassToolbarSpacer.fixed(),
  GlassToolbarGroup([GlassToolbarItem(onPressed: done, label: 'Done', prominent: true)]),
  ],
)
  ;

  Object? s234() => GlassToolbar(
  children: [
  GlassToolbarGroup([
    GlassToolbarItem(
      onPressed: back,
      icon: const Icon(Icons.arrow_back),
      semanticsLabel: 'Back',
      sharedBackground: false,
    ),
  ]),
  const GlassToolbarSpacer.flexible(),
  GlassToolbarGroup([
    GlassToolbarItem(
      onPressed: share,
      icon: const Icon(Icons.ios_share),
      semanticsLabel: 'Share',
    ),
    GlassToolbarItem(
      onPressed: favourite,
      icon: const Icon(Icons.favorite_border),
      semanticsLabel: 'Favourite',
    ),
  ]),
  const GlassToolbarSpacer.fixed(),
  GlassToolbarGroup([GlassToolbarItem(onPressed: done, label: 'Done')]),
  ],
)
  ;

  Object? s235() => GlassToolbar(
  children: [
  const GlassToolbarSpacer.flexible(),
  GlassToolbarGroup([
    GlassToolbarItem(
      onPressed: share,
      icon: const Icon(Icons.ios_share),
      semanticsLabel: 'Share',
    ),
    GlassToolbarItem(
      onPressed: favourite,
      icon: const Icon(Icons.favorite_border),
      semanticsLabel: 'Favourite',
    ),
    GlassToolbarItem(
      onPressed: delete,
      icon: const Icon(Icons.delete_outline),
      semanticsLabel: 'Delete',
    ),
  ]),
  ],
)
  ;

  Object? s236() => GlassToolbar(
  children: [
  GlassToolbarGroup([
    GlassToolbarItem(
      onPressed: back,
      icon: const Icon(Icons.arrow_back),
      semanticsLabel: 'Back',
    ),
  ]),
  const GlassToolbarSpacer.fixed(),
  GlassToolbarGroup([
    GlassToolbarItem(
      onPressed: share,
      icon: const Icon(Icons.ios_share),
      semanticsLabel: 'Share',
    ),
    GlassToolbarItem(
      onPressed: favourite,
      icon: const Icon(Icons.favorite_border),
      semanticsLabel: 'Favourite',
    ),
  ]),
  const GlassToolbarSpacer.fixed(),
  GlassToolbarGroup([GlassToolbarItem(onPressed: done, label: 'Done')]),
  ],
)
  ;

  Object? s237() => GlassToolbar(
  children: [
  const GlassToolbarSpacer.flexible(),
  GlassToolbarGroup([
    GlassToolbarItem(
      onPressed: share,
      icon: const Icon(Icons.ios_share),
      semanticsLabel: 'Share',
    ),
    GlassToolbarItem(
      onPressed: favourite,
      icon: const Icon(Icons.favorite_border),
      semanticsLabel: 'Favourite',
    ),
  ]),
  const GlassToolbarSpacer.fixed(),
  GlassToolbarGroup([GlassToolbarItem(onPressed: done, label: 'Done')]),
  ],
)
  ;

  Object? s238() => GlassToolbar(
  children: [
  GlassToolbarGroup([
    GlassToolbarItem(
      onPressed: back,
      icon: const Icon(Icons.arrow_back),
      semanticsLabel: 'Back',
    ),
  ]),
  const GlassToolbarSpacer.flexible(),
  GlassToolbarGroup([
    GlassToolbarItem(
      onPressed: share,
      icon: const Icon(Icons.ios_share),
      semanticsLabel: 'Share',
    ),
  ]),
  const GlassToolbarSpacer.fixed(),
  GlassToolbarGroup([GlassToolbarItem(onPressed: done, label: 'Done')]),
  ],
)
  ;

  Object? s239() => GlassToolbar(
  children: [
  GlassToolbarGroup([
    GlassToolbarItem(
      onPressed: back,
      icon: const Icon(Icons.arrow_back),
      semanticsLabel: 'Back',
    ),
  ]),
  const GlassToolbarSpacer.flexible(),
  GlassToolbarGroup([
    GlassToolbarItem(
      onPressed: share,
      icon: const Icon(Icons.ios_share),
      semanticsLabel: 'Share',
    ),
    GlassToolbarItem(
      onPressed: favourite,
      icon: const Icon(Icons.favorite_border),
      semanticsLabel: 'Favourite',
    ),
    GlassToolbarItem(
      onPressed: delete,
      icon: const Icon(Icons.delete_outline),
      semanticsLabel: 'Delete',
    ),
  ]),
  const GlassToolbarSpacer.fixed(),
  GlassToolbarGroup([GlassToolbarItem(onPressed: done, label: 'Done')]),
  ],
)
  ;

  Object? s240() => GlassToolbar(
  children: [
  GlassToolbarGroup([
    GlassToolbarItem(
      onPressed: back,
      icon: const Icon(Icons.arrow_back),
      semanticsLabel: 'Back',
    ),
  ]),
  const GlassToolbarSpacer.flexible(),
  GlassToolbarGroup([
    GlassToolbarItem(
      onPressed: share,
      icon: const Icon(Icons.ios_share),
      semanticsLabel: 'Share',
    ),
    GlassToolbarItem(
      onPressed: favourite,
      icon: const Icon(Icons.favorite_border),
      semanticsLabel: 'Favourite',
    ),
  ]),
  ],
)
  ;

  Object? s241() => GlassToolbar(
  children: [
  GlassToolbarGroup([
    GlassToolbarItem(
      onPressed: back,
      icon: const Icon(Icons.arrow_back),
      semanticsLabel: 'Back',
    ),
  ]),
  const GlassToolbarSpacer.flexible(),
  GlassToolbarGroup([
    GlassToolbarItem(
      onPressed: share,
      icon: const Icon(Icons.ios_share),
      semanticsLabel: 'Share',
    ),
    GlassToolbarItem(
      onPressed: favourite,
      icon: const Icon(Icons.favorite_border),
      semanticsLabel: 'Favourite',
    ),
  ]),
  const GlassToolbarSpacer.fixed(),
  GlassToolbarGroup([GlassToolbarItem(onPressed: done, label: 'Done', prominent: true)]),
  ],
)
  ;

  Object? s242() => GlassToolbar(
  children: [
  GlassToolbarGroup([
    GlassToolbarItem(
      onPressed: back,
      icon: const Icon(Icons.arrow_back),
      semanticsLabel: 'Back',
    ),
  ]),
  const GlassToolbarSpacer.flexible(),
  GlassToolbarGroup([
    GlassToolbarItem(
      onPressed: share,
      icon: const Icon(Icons.ios_share),
      semanticsLabel: 'Share',
      badge: 3,
    ),
    GlassToolbarItem(
      onPressed: favourite,
      icon: const Icon(Icons.favorite_border),
      semanticsLabel: 'Favourite',
    ),
  ]),
  const GlassToolbarSpacer.fixed(),
  GlassToolbarGroup([GlassToolbarItem(onPressed: done, label: 'Done')]),
  ],
)
  ;

  Object? s243() => GlassToolbar(
  children: [
  GlassToolbarGroup([
    GlassToolbarItem(
      onPressed: back,
      icon: const Icon(Icons.arrow_back),
      semanticsLabel: 'Back',
      sharedBackground: false,
    ),
  ]),
  const GlassToolbarSpacer.flexible(),
  GlassToolbarGroup([
    GlassToolbarItem(
      onPressed: share,
      icon: const Icon(Icons.ios_share),
      semanticsLabel: 'Share',
      badge: 3,
    ),
  ]),
  const GlassToolbarSpacer.fixed(),
  GlassToolbarGroup([GlassToolbarItem(onPressed: done, label: 'Done', prominent: true)]),
  ],
)
  ;

  Object? s244() => GlassToolbar(
  children: [
  const GlassToolbarSpacer.fixed(),
  GlassToolbarGroup([
    GlassToolbarItem(
      onPressed: share,
      icon: const Icon(Icons.ios_share),
      semanticsLabel: 'Share',
    ),
    GlassToolbarItem(
      onPressed: favourite,
      icon: const Icon(Icons.favorite_border),
      semanticsLabel: 'Favourite',
    ),
    GlassToolbarItem(
      onPressed: delete,
      icon: const Icon(Icons.delete_outline),
      semanticsLabel: 'Delete',
    ),
  ]),
  ],
)
  ;

  Object? s245() => GlassButtonGroup(
  items: [
    GlassToolbarItem(
      onPressed: bold,
      icon: const Icon(Icons.format_bold),
      semanticsLabel: 'Bold',
    ),
    GlassToolbarItem(
      onPressed: italic,
      icon: const Icon(Icons.format_italic),
      semanticsLabel: 'Italic',
    ),
  ],
)
  ;

  Object? s246() => GlassButtonGroup(
  items: [
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.format_bold),
      semanticsLabel: 'Bold',
    ),
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.format_italic),
      semanticsLabel: 'Italic',
    ),
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.format_underlined),
      semanticsLabel: 'Underline',
    ),
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.strikethrough_s),
      semanticsLabel: 'Strike out',
    ),
  ],
)
  ;

  Object? s247() => GlassButtonGroup(
  axis: Axis.vertical,
  items: [
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.format_bold),
      semanticsLabel: 'Bold',
    ),
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.format_italic),
      semanticsLabel: 'Italic',
    ),
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.format_underlined),
      semanticsLabel: 'Underline',
    ),
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.strikethrough_s),
      semanticsLabel: 'Strike out',
    ),
  ],
)
  ;

  Object? s248() => GlassButtonGroup(
  items: [
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.format_bold),
      semanticsLabel: 'Bold',
    ),
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.format_italic),
      semanticsLabel: 'Italic',
    ),
  ],
)
  ;

  Object? s249() => GlassButtonGroup(
  items: [
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.format_bold),
      semanticsLabel: 'Bold',
    ),
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.format_italic),
      semanticsLabel: 'Italic',
    ),
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.format_underlined),
      semanticsLabel: 'Underline',
    ),
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.strikethrough_s),
      semanticsLabel: 'Strike out',
    ),
    GlassToolbarItem(
      onPressed: null,
      icon: const Icon(Icons.link),
      semanticsLabel: 'Link',
    ),
  ],
)
  ;

  Object? s250() => GlassButtonGroup(
  items: [
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.format_bold),
      semanticsLabel: 'Bold',
    ),
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.format_italic),
      semanticsLabel: 'Italic',
    ),
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.format_underlined),
      semanticsLabel: 'Underline',
    ),
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.strikethrough_s),
      semanticsLabel: 'Strike out',
    ),
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.link),
      semanticsLabel: 'Link',
    ),
  ],
)
  ;

  Object? s251() => GlassButtonGroup(
  items: [
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.format_bold),
      semanticsLabel: 'Bold',
    ),
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.format_italic),
      semanticsLabel: 'Italic',
    ),
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.format_underlined),
      semanticsLabel: 'Underline',
    ),
    GlassToolbarItem(
      onPressed: null,
      icon: const Icon(Icons.strikethrough_s),
      semanticsLabel: 'Strike out',
    ),
  ],
)
  ;

  Object? s252() => GlassButtonGroup(
  items: [
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.format_bold),
      semanticsLabel: 'Bold',
    ),
    GlassToolbarItem(
      onPressed: null,
      icon: const Icon(Icons.format_italic),
      semanticsLabel: 'Italic',
    ),
  ],
)
  ;

  Object? s253() => GlassButtonGroup(
  axis: Axis.vertical,
  items: [
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.format_bold),
      semanticsLabel: 'Bold',
    ),
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.format_italic),
      semanticsLabel: 'Italic',
    ),
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.format_underlined),
      semanticsLabel: 'Underline',
    ),
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.strikethrough_s),
      semanticsLabel: 'Strike out',
    ),
    GlassToolbarItem(
      onPressed: toggle,
      icon: const Icon(Icons.link),
      semanticsLabel: 'Link',
    ),
  ],
)
  ;

  Object? s254() => GlassSidebar(
  width: 220,
  collapsed: hidden,
  child: Column(children: rows),
)
  ;

  Object? s255() => GlassSidebar(
  width: 160,
  padding: const EdgeInsets.all(12),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s256() => GlassSidebar(
  width: 160,
  collapsed: true,
  padding: const EdgeInsets.all(12),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s257() => GlassSidebar(
  width: 130,
  padding: const EdgeInsets.all(6),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s258() => GlassSidebar(
  width: 130,
  padding: const EdgeInsets.all(12),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s259() => GlassSidebar(
  width: 165,
  padding: const EdgeInsets.all(12),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s260() => GlassSidebar(
  width: 200,
  padding: const EdgeInsets.all(12),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s261() => GlassSidebar(
  width: 160,
  padding: const EdgeInsets.all(6),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s262() => GlassSidebar(
  width: 160,
  padding: const EdgeInsets.all(13),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s263() => GlassSidebar(
  width: 160,
  padding: const EdgeInsets.all(20),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s264() => GlassSidebar(
  width: 160,
  padding: const EdgeInsets.all(12),
  borderRadius: 8,
  child: Column(children: rows),
)
  ;

  Object? s265() => GlassSidebar(
  width: 160,
  padding: const EdgeInsets.all(12),
  borderRadius: 36,
  child: Column(children: rows),
)
  ;

  Object? s266() => GlassSidebar(
  width: 130,
  collapsed: true,
  padding: const EdgeInsets.all(6),
  borderRadius: 8,
  child: Column(children: rows),
)
  ;

  Object? s267() => GlassSidebar(
  width: 200,
  padding: const EdgeInsets.all(20),
  borderRadius: 36,
  child: Column(children: rows),
)
  ;

  Object? s268() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarCollapsed: hidden,
)
  ;

  Object? s269() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 150,
  gap: 12,
  padding: const EdgeInsets.all(8),
)
  ;

  Object? s270() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 150,
  sidebarCollapsed: true,
  gap: 12,
  padding: const EdgeInsets.all(8),
)
  ;

  Object? s271() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 150,
  gap: 0,
  padding: const EdgeInsets.all(0),
)
  ;

  Object? s272() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 130,
  gap: 12,
  padding: const EdgeInsets.all(8),
)
  ;

  Object? s273() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 160,
  gap: 12,
  padding: const EdgeInsets.all(8),
)
  ;

  Object? s274() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 190,
  gap: 12,
  padding: const EdgeInsets.all(8),
)
  ;

  Object? s275() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 150,
  gap: 0,
  padding: const EdgeInsets.all(8),
)
  ;

  Object? s276() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 150,
  gap: 24,
  padding: const EdgeInsets.all(8),
)
  ;

  Object? s277() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 150,
  gap: 12,
  padding: const EdgeInsets.all(0),
)
  ;

  Object? s278() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 150,
  gap: 12,
  padding: const EdgeInsets.all(16),
)
  ;

  Object? s279() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 130,
  sidebarCollapsed: true,
  gap: 0,
  padding: const EdgeInsets.all(0),
)
  ;

  Object? s280() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 190,
  gap: 24,
  padding: const EdgeInsets.all(16),
)
  ;

  Object? s281() => GlassInspector(
  isPresented: open,
  onDismiss: () => setState(() => open = false),
  inspector: const Text('Details'),
  child: const Text('Document'),
)
  ;

  Object? s282() => GlassInspector(
  isPresented: open,
  onDismiss: () => setState(() => open = false),
  width: 190,
  inspector: const Text('Details'),
  child: const Text('Document'),
)
  ;

  Object? s283() => GlassInspector(
  isPresented: open,
  onDismiss: () => setState(() => open = false),
  width: 240,
  inspector: const Text('Details'),
  child: const Text('Document'),
)
  ;

  Object? s284() => GlassInspector(
  isPresented: open,
  onDismiss: () => setState(() => open = false),
  width: 190,
  breakpoint: 1000,
  inspector: const Text('Details'),
  child: const Text('Document'),
)
  ;

  Object? s285() => GlassInspector(
  isPresented: open,
  onDismiss: () => setState(() => open = false),
  width: 150,
  inspector: const Text('Details'),
  child: const Text('Document'),
)
  ;

  Object? s286() => GlassInspector(
  isPresented: open,
  onDismiss: () => setState(() => open = false),
  width: 195,
  inspector: const Text('Details'),
  child: const Text('Document'),
)
  ;

  Object? s287() => GlassInspector(
  isPresented: open,
  onDismiss: () => setState(() => open = false),
  width: 240,
  breakpoint: 1000,
  inspector: const Text('Details'),
  child: const Text('Document'),
)
  ;

  Object? s288() => GlassScrollEdge(
  top: 80,
  bottom: 96,
  child: ListView(children: rows),
)
  ;

  Object? s289() => GlassScrollEdge(
  top: 64,
  bottom: 64,
  child: ListView(children: rows),
)
  ;

  Object? s290() => GlassScrollEdge(
  top: 64,
  child: ListView(children: rows),
)
  ;

  Object? s291() => GlassScrollEdge(
  top: 64,
  bottom: 64,
  style: GlassScrollEdgeStyle.hard,
  child: ListView(children: rows),
)
  ;

  Object? s292() => GlassScrollEdge(
  top: 64,
  bottom: 64,
  color: const Color(0xFF16161C),
  child: ListView(children: rows),
)
  ;

  Object? s293() => GlassScrollEdge(
  bottom: 64,
  child: ListView(children: rows),
)
  ;

  Object? s294() => GlassScrollEdge(
  top: 50,
  bottom: 64,
  child: ListView(children: rows),
)
  ;

  Object? s295() => GlassScrollEdge(
  top: 100,
  bottom: 64,
  child: ListView(children: rows),
)
  ;

  Object? s296() => GlassScrollEdge(
  top: 64,
  bottom: 50,
  child: ListView(children: rows),
)
  ;

  Object? s297() => GlassScrollEdge(
  top: 64,
  bottom: 100,
  child: ListView(children: rows),
)
  ;

  Object? s298() => GlassScrollEdge(
  color: const Color(0xFF16161C),
  child: ListView(children: rows),
)
  ;

  Object? s299() => GlassScrollEdge(
  top: 100,
  bottom: 100,
  style: GlassScrollEdgeStyle.hard,
  child: ListView(children: rows),
)
  ;

  Object? s300() => GlassButton(
  onPressed: save,
  child: const Text('Save'),
)
  ;

  Object? s301() => GlassButton(
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s302() => GlassButton(
  variant: GlassButtonVariant.prominent,
  controlSize: GlassControlSize.extraLarge,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s303() => GlassButton(
  shape: GlassButtonShape.roundedRectangle,
  role: GlassActionRole.destructive,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.ios_share), SizedBox(width: 8), Text('Share')],
  ),
)
  ;

  Object? s304() => GlassButton(
  variant: GlassButtonVariant.icon,
  controlSize: GlassControlSize.small,
  shape: GlassButtonShape.circle,
  semanticsLabel: 'New note',
  onPressed: save,
  child: const Icon(Icons.add),
)
  ;

  Object? s305() => GlassButton(
  onPressed: null,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s306() => GlassButton(
  variant: GlassButtonVariant.prominent,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s307() => GlassButton(
  variant: GlassButtonVariant.tinted,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s308() => GlassButton(
  variant: GlassButtonVariant.icon,
  semanticsLabel: 'Play album',
  onPressed: save,
  child: const Icon(Icons.play_arrow),
)
  ;

  Object? s309() => GlassButton(
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.add), SizedBox(width: 8), Text('New note')],
  ),
)
  ;

  Object? s310() => GlassButton(
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.ios_share), SizedBox(width: 8), Text('Share')],
  ),
)
  ;

  Object? s311() => GlassButton(
  controlSize: GlassControlSize.mini,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s312() => GlassButton(
  controlSize: GlassControlSize.small,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s313() => GlassButton(
  controlSize: GlassControlSize.large,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s314() => GlassButton(
  controlSize: GlassControlSize.extraLarge,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s315() => GlassButton(
  shape: GlassButtonShape.capsule,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s316() => GlassButton(
  shape: GlassButtonShape.roundedRectangle,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s317() => GlassButton(
  shape: GlassButtonShape.circle,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s318() => GlassButton(
  role: GlassActionRole.destructive,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s319() => GlassButton(
  onPressed: save,
  child: const Text('Play album'),
)
  ;

  Object? s320() => GlassButton(
  borderRadius: 8,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s321() => GlassButton(
  borderRadius: 20,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s322() => GlassButton(
  controlSize: GlassControlSize.mini,
  role: GlassActionRole.destructive,
  borderRadius: 8,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s323() => GlassButton(
  variant: GlassButtonVariant.icon,
  controlSize: GlassControlSize.extraLarge,
  shape: GlassButtonShape.circle,
  semanticsLabel: 'Share',
  onPressed: null,
  child: const Icon(Icons.ios_share),
)
  ;

  Object? s324() => GlassChip(
  label: 'Music',
  selected: music,
  onPressed: () => setState(() => music = !music),
)
  ;

  Object? s325() => Wrap(
  spacing: 8,
  runSpacing: 8,
  children: [
      GlassChip(
        label: 'Music',
        icon: const Icon(Icons.music_note),
        selected: chosen.contains('Music'),
        onPressed: () => toggle('Music'),
      ),
      GlassChip(
        label: 'Podcasts',
        icon: const Icon(Icons.mic),
        selected: chosen.contains('Podcasts'),
        onPressed: () => toggle('Podcasts'),
      ),
      GlassChip(
        label: 'Books',
        icon: const Icon(Icons.menu_book),
        selected: chosen.contains('Books'),
        onPressed: () => toggle('Books'),
      ),
      GlassChip(
        label: 'Radio',
        icon: const Icon(Icons.radio),
        selected: chosen.contains('Radio'),
        onPressed: () => toggle('Radio'),
      ),
    ],
)
  ;

  Object? s326() => Wrap(
  spacing: 8,
  runSpacing: 8,
  children: [
      GlassChip(
        label: 'Music',
        selected: chosen.contains('Music'),
        onPressed: () => toggle('Music'),
      ),
      GlassChip(
        label: 'Podcasts',
        selected: chosen.contains('Podcasts'),
        onPressed: () => toggle('Podcasts'),
      ),
      GlassChip(
        label: 'Books',
        selected: chosen.contains('Books'),
        onPressed: () => toggle('Books'),
      ),
      GlassChip(
        label: 'Radio',
        selected: chosen.contains('Radio'),
        onPressed: () => toggle('Radio'),
      ),
    ],
)
  ;

  Object? s327() => Wrap(
  spacing: 8,
  runSpacing: 8,
  children: [
      GlassChip(
        label: 'Music',
        icon: const Icon(Icons.music_note),
        selected: chosen.contains('Music'),
        onPressed: () => toggle('Music'),
        onDeleted: () => remove('Music'),
      ),
      GlassChip(
        label: 'Podcasts',
        icon: const Icon(Icons.mic),
        selected: chosen.contains('Podcasts'),
        onPressed: () => toggle('Podcasts'),
        onDeleted: () => remove('Podcasts'),
      ),
      GlassChip(
        label: 'Books',
        icon: const Icon(Icons.menu_book),
        selected: chosen.contains('Books'),
        onPressed: () => toggle('Books'),
        onDeleted: () => remove('Books'),
      ),
    ],
)
  ;

  Object? s328() => Wrap(
  spacing: 8,
  runSpacing: 8,
  children: [
      GlassChip(
        label: 'Music',
        icon: const Icon(Icons.music_note),
        selected: chosen.contains('Music'),
      ),
      GlassChip(
        label: 'Podcasts',
        icon: const Icon(Icons.mic),
        selected: chosen.contains('Podcasts'),
      ),
      GlassChip(
        label: 'Books',
        icon: const Icon(Icons.menu_book),
        selected: chosen.contains('Books'),
      ),
      GlassChip(
        label: 'Radio',
        icon: const Icon(Icons.radio),
        selected: chosen.contains('Radio'),
      ),
    ],
)
  ;

  Object? s329() => Wrap(
  spacing: 8,
  runSpacing: 8,
  children: [
      GlassChip(
        label: 'Music',
        icon: const Icon(Icons.music_note),
        selected: chosen.contains('Music'),
        onPressed: () => toggle('Music'),
      ),
      GlassChip(
        label: 'Podcasts',
        icon: const Icon(Icons.mic),
        selected: chosen.contains('Podcasts'),
        onPressed: () => toggle('Podcasts'),
      ),
    ],
)
  ;

  Object? s330() => Wrap(
  spacing: 8,
  runSpacing: 8,
  children: [
      GlassChip(
        label: 'Music',
        icon: const Icon(Icons.music_note),
        selected: chosen.contains('Music'),
        onPressed: () => toggle('Music'),
      ),
      GlassChip(
        label: 'Podcasts',
        icon: const Icon(Icons.mic),
        selected: chosen.contains('Podcasts'),
        onPressed: () => toggle('Podcasts'),
      ),
      GlassChip(
        label: 'Books',
        icon: const Icon(Icons.menu_book),
        selected: chosen.contains('Books'),
        onPressed: () => toggle('Books'),
      ),
      GlassChip(
        label: 'Radio',
        icon: const Icon(Icons.radio),
        selected: chosen.contains('Radio'),
        onPressed: () => toggle('Radio'),
      ),
      GlassChip(
        label: 'Live',
        icon: const Icon(Icons.sensors),
        selected: chosen.contains('Live'),
        onPressed: () => toggle('Live'),
      ),
    ],
)
  ;

  Object? s331() => Wrap(
  spacing: 8,
  runSpacing: 8,
  children: [
      GlassChip(
        label: 'Music',
        icon: const Icon(Icons.music_note),
        selected: chosen.contains('Music'),
        onPressed: () => toggle('Music'),
        onDeleted: () => remove('Music'),
      ),
      GlassChip(
        label: 'Podcasts',
        icon: const Icon(Icons.mic),
        selected: chosen.contains('Podcasts'),
        onPressed: () => toggle('Podcasts'),
        onDeleted: () => remove('Podcasts'),
      ),
      GlassChip(
        label: 'Books',
        icon: const Icon(Icons.menu_book),
        selected: chosen.contains('Books'),
        onPressed: () => toggle('Books'),
        onDeleted: () => remove('Books'),
      ),
      GlassChip(
        label: 'Radio',
        icon: const Icon(Icons.radio),
        selected: chosen.contains('Radio'),
        onPressed: () => toggle('Radio'),
        onDeleted: () => remove('Radio'),
      ),
    ],
)
  ;

  Object? s332() => Wrap(
  spacing: 8,
  runSpacing: 8,
  children: [
      GlassChip(
        label: 'Music',
        icon: const Icon(Icons.music_note),
        selected: chosen.contains('Music'),
        onPressed: () => toggle('Music'),
        onDeleted: () => remove('Music'),
      ),
      GlassChip(
        label: 'Podcasts',
        icon: const Icon(Icons.mic),
        selected: chosen.contains('Podcasts'),
        onPressed: () => toggle('Podcasts'),
        onDeleted: () => remove('Podcasts'),
      ),
    ],
)
  ;

  Object? s333() => Wrap(
  spacing: 8,
  runSpacing: 8,
  children: [
      GlassChip(
        label: 'Music',
        selected: chosen.contains('Music'),
      ),
      GlassChip(
        label: 'Podcasts',
        selected: chosen.contains('Podcasts'),
      ),
      GlassChip(
        label: 'Books',
        selected: chosen.contains('Books'),
      ),
      GlassChip(
        label: 'Radio',
        selected: chosen.contains('Radio'),
      ),
      GlassChip(
        label: 'Live',
        selected: chosen.contains('Live'),
      ),
    ],
)
  ;

  Object? s334() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
)
  ;

  Object? s335() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(3),
  borderRadius: 22,
)
  ;

  Object? s336() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month'), 3: Text('Year')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(3),
  borderRadius: 22,
)
  ;

  Object? s337() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(3),
  borderRadius: 10,
)
  ;

  Object? s338() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: null,
  padding: const EdgeInsets.all(3),
  borderRadius: 22,
)
  ;

  Object? s339() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(3),
  borderRadius: 22,
)
  ;

  Object? s340() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(3),
  borderRadius: 6,
)
  ;

  Object? s341() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(3),
  borderRadius: 15,
)
  ;

  Object? s342() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(3),
  borderRadius: 24,
)
  ;

  Object? s343() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(2),
  borderRadius: 22,
)
  ;

  Object? s344() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(5),
  borderRadius: 22,
)
  ;

  Object? s345() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(8),
  borderRadius: 22,
)
  ;

  Object? s346() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(2),
  borderRadius: 6,
)
  ;

  Object? s347() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month'), 3: Text('Year')},
  groupValue: view,
  onValueChanged: null,
  padding: const EdgeInsets.all(8),
  borderRadius: 24,
)
  ;

  Object? s348() => GlassSlider(
  value: volume,
  onChanged: (v) => setState(() => volume = v),
  semanticsLabel: 'Volume',
)
  ;

  Object? s349() => GlassSlider(
  value: volume,
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s350() => GlassSlider(
  value: volume,
  divisions: 5,
  showTicks: true,
  minimumLabel: const Icon(Icons.volume_mute),
  maximumLabel: const Icon(Icons.volume_up),
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s351() => GlassSlider(
  value: volume,
  neutralValue: 0.5,
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s352() => GlassSlider(
  value: volume,
  showThumb: false,
  activeColor: const Color(0xFFFF9F0A),
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s353() => GlassSlider(
  value: volume,
  semanticsLabel: 'Volume',
  onChanged: null,
)
  ;

  Object? s354() => GlassSlider(
  value: volume,
  divisions: 10,
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s355() => GlassSlider(
  value: volume,
  showTicks: true,
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s356() => GlassSlider(
  value: volume,
  minimumLabel: const Icon(Icons.volume_mute),
  maximumLabel: const Icon(Icons.volume_up),
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s357() => GlassSlider(
  value: volume,
  showThumb: false,
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s358() => GlassSlider(
  value: volume,
  activeColor: const Color(0xFFA550F0),
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s359() => GlassSlider(
  value: volume,
  activeColor: const Color(0xFF2BB856),
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s360() => GlassSlider(
  value: volume,
  activeColor: const Color(0xFFFF9F0A),
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s361() => GlassSlider(
  value: volume,
  activeColor: const Color(0xFFF5386F),
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s362() => GlassSlider(
  value: volume,
  showTicks: true,
  neutralValue: 0.5,
  minimumLabel: const Icon(Icons.volume_mute),
  maximumLabel: const Icon(Icons.volume_up),
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s363() => GlassSlider(
  value: volume,
  divisions: 10,
  showThumb: false,
  activeColor: const Color(0xFFF5386F),
  semanticsLabel: 'Volume',
  onChanged: null,
)
  ;

  Object? s364() => GlassSwitch(
  value: wifi,
  onChanged: (v) => setState(() => wifi = v),
  semanticsLabel: 'Wi-Fi',
)
  ;

  Object? s365() => GlassSwitch(
  value: wifi,
  onChanged: (v) => setState(() => wifi = v),
  activeColor: const Color(0xFFFF9F0A),
  semanticsLabel: 'Wi-Fi',
)
  ;

  Object? s366() => GlassSwitch(
  value: wifi,
  onChanged: null,
  semanticsLabel: 'Wi-Fi',
)
  ;

  Object? s367() => GlassSwitch(
  value: wifi,
  onChanged: (v) => setState(() => wifi = v),
  activeColor: const Color(0xFF007AFF),
  semanticsLabel: 'Wi-Fi',
)
  ;

  Object? s368() => GlassSwitch(
  value: wifi,
  onChanged: (v) => setState(() => wifi = v),
  activeColor: const Color(0xFFA550F0),
  semanticsLabel: 'Wi-Fi',
)
  ;

  Object? s369() => GlassSwitch(
  value: wifi,
  onChanged: (v) => setState(() => wifi = v),
  activeColor: const Color(0xFFF5386F),
  semanticsLabel: 'Wi-Fi',
)
  ;

  Object? s370() => GlassSwitch(
  value: wifi,
  onChanged: null,
  activeColor: const Color(0xFFF5386F),
  semanticsLabel: 'Wi-Fi',
)
  ;

  Object? s371() => GlassStepper(
  value: guests,
  max: 8,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)
  ;

  Object? s372() => GlassStepper(
  value: guests,
  min: 1,
  max: 8,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)
  ;

  Object? s373() => GlassStepper(
  value: guests,
  min: 2,
  max: 8,
  step: 2,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)
  ;

  Object? s374() => GlassStepper(
  value: guests,
  min: 1,
  max: 8,
  onChanged: null,
  semanticsLabel: 'Guests',
)
  ;

  Object? s375() => GlassStepper(
  value: guests,
  min: 3,
  max: 8,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)
  ;

  Object? s376() => GlassStepper(
  value: guests,
  min: 1,
  max: 4,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)
  ;

  Object? s377() => GlassStepper(
  value: guests,
  min: 1,
  max: 12,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)
  ;

  Object? s378() => GlassStepper(
  value: guests,
  min: 1,
  max: 8,
  step: 2,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)
  ;

  Object? s379() => GlassStepper(
  value: guests,
  max: 4,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)
  ;

  Object? s380() => GlassStepper(
  value: guests,
  min: 3,
  max: 12,
  step: 2,
  onChanged: null,
  semanticsLabel: 'Guests',
)
  ;

  Object? s381() => GlassPageControl(
  count: 5,
  currentIndex: page,
  onChanged: (i) => setState(() => page = i),
)
  ;

  Object? s382() => GlassPageControl(
  count: 4,
  currentIndex: page,
  onChanged: (i) => setState(() => page = i),
  semanticsLabel: 'Place',
)
  ;

  Object? s383() => GlassPageControl(
  count: 8,
  currentIndex: page,
  onChanged: (i) => setState(() => page = i),
  semanticsLabel: 'Place',
)
  ;

  Object? s384() => GlassPageControl(
  count: 4,
  currentIndex: page,
  semanticsLabel: 'Place',
)
  ;

  Object? s385() => GlassPageControl(
  count: 2,
  currentIndex: page,
  onChanged: (i) => setState(() => page = i),
  semanticsLabel: 'Place',
)
  ;

  Object? s386() => GlassPageControl(
  count: 8,
  currentIndex: page,
  semanticsLabel: 'Place',
)
  ;

  Object? s387() => const Column(
  children: [
    GlassProgress.linear(value: 0.65),
    GlassProgress.circular(), // unknown wait
  ],
)
  ;

  Object? s388() => GlassProgress.linear(
  value: 0.65,
  thickness: 8,
  semanticsLabel: 'Download',
)
  ;

  Object? s389() => GlassProgress.circular(
  value: 0.65,
  thickness: 8,
  size: 64,
  semanticsLabel: 'Download',
)
  ;

  Object? s390() => GlassProgress.circular(
  thickness: 8,
  size: 64,
  semanticsLabel: 'Download',
)
  ;

  Object? s391() => GlassProgress.linear(
  value: 1.00,
  thickness: 8,
  color: const Color(0xFF2BB856),
  semanticsLabel: 'Download',
)
  ;

  Object? s392() => GlassProgress.linear(
  value: 0.00,
  thickness: 8,
  semanticsLabel: 'Download',
)
  ;

  Object? s393() => GlassProgress.linear(
  value: 0.50,
  thickness: 8,
  semanticsLabel: 'Download',
)
  ;

  Object? s394() => GlassProgress.linear(
  value: 1.00,
  thickness: 8,
  semanticsLabel: 'Download',
)
  ;

  Object? s395() => GlassProgress.linear(
  thickness: 8,
  semanticsLabel: 'Download',
)
  ;

  Object? s396() => GlassProgress.linear(
  value: 0.65,
  thickness: 3,
  semanticsLabel: 'Download',
)
  ;

  Object? s397() => GlassProgress.linear(
  value: 0.65,
  thickness: 12,
  semanticsLabel: 'Download',
)
  ;

  Object? s398() => GlassProgress.linear(
  value: 0.65,
  thickness: 8,
  color: const Color(0xFF2BB856),
  semanticsLabel: 'Download',
)
  ;

  Object? s399() => GlassProgress.linear(
  value: 0.65,
  thickness: 8,
  color: const Color(0xFFFF9F0A),
  semanticsLabel: 'Download',
)
  ;

  Object? s400() => GlassProgress.linear(
  value: 0.65,
  thickness: 8,
  color: const Color(0xFFF5386F),
  semanticsLabel: 'Download',
)
  ;

  Object? s401() => GlassProgress.linear(
  thickness: 3,
  semanticsLabel: 'Download',
)
  ;

  Object? s402() => GlassProgress.circular(
  value: 1.00,
  thickness: 12,
  size: 80,
  color: const Color(0xFFF5386F),
  semanticsLabel: 'Download',
)
  ;

  Object? s403() => const GlassGauge.circular(
  value: 0.72,
  label: 'Battery',
)
  ;

  Object? s404() => const GlassGauge.circular(
  value: 0.72,
  label: 'Battery',
  thickness: 10,
)
  ;

  Object? s405() => const GlassGauge.circular(
  value: 0.72,
  label: 'Battery',
  gradient: [Color(0xFF30D158), Color(0xFFFFD60A), Color(0xFFFF453A)],
  minLabel: '0',
  maxLabel: '100',
  thickness: 10,
)
  ;

  Object? s406() => const GlassGauge.linear(
  value: 0.72,
  label: 'Battery',
)
  ;

  Object? s407() => const GlassGauge.linear(
  value: 0.40,
  label: 'Battery',
  gradient: [Color(0xFF30D158), Color(0xFFFFD60A), Color(0xFFFF453A)],
  minLabel: '0',
  maxLabel: '100',
)
  ;

  Object? s408() => const GlassGauge.circular(
  value: 0.00,
  label: 'Battery',
  thickness: 10,
)
  ;

  Object? s409() => const GlassGauge.circular(
  value: 0.50,
  label: 'Battery',
  thickness: 10,
)
  ;

  Object? s410() => const GlassGauge.circular(
  value: 1.00,
  label: 'Battery',
  thickness: 10,
)
  ;

  Object? s411() => const GlassGauge.circular(
  value: 0.72,
  label: 'Battery',
  thickness: 4,
)
  ;

  Object? s412() => const GlassGauge.circular(
  value: 0.72,
  label: 'Battery',
  thickness: 16,
)
  ;

  Object? s413() => const GlassGauge.circular(
  value: 0.72,
  label: 'Battery',
  gradient: [Color(0xFF30D158), Color(0xFFFFD60A), Color(0xFFFF453A)],
  thickness: 10,
)
  ;

  Object? s414() => const GlassGauge.circular(
  value: 0.72,
  label: 'Battery',
  minLabel: '0',
  maxLabel: '100',
  thickness: 10,
)
  ;

  Object? s415() => const GlassGauge.circular(
  value: 0.00,
  label: 'Battery',
  gradient: [Color(0xFF30D158), Color(0xFFFFD60A), Color(0xFFFF453A)],
  minLabel: '0',
  maxLabel: '100',
  thickness: 4,
)
  ;

  Object? s416() => const GlassGauge.linear(
  value: 1.00,
  label: 'Battery',
  thickness: 16,
)
  ;

  Object? s417() => GlassBadge(
  count: 3,
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
  ;

  Object? s418() => GlassBadge(
  count: 128,
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
  ;

  Object? s419() => GlassBadge(
  label: 'NEW',
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
  ;

  Object? s420() => GlassBadge(
  semanticsLabel: 'New mail',
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
  ;

  Object? s421() => GlassBadge(
  count: 0,
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
  ;

  Object? s422() => GlassBadge(
  count: 70,
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
  ;

  Object? s423() => GlassBadge(
  count: 140,
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
  ;

  Object? s424() => GlassBadge(
  count: 3,
  color: const Color(0xFF0066D6),
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
  ;

  Object? s425() => GlassBadge(
  count: 3,
  color: const Color(0xFF17803D),
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
  ;

  Object? s426() => GlassBadge(
  count: 3,
  color: const Color(0xFF6B30B0),
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
  ;

  Object? s427() => GlassBadge(
  semanticsLabel: 'New mail',
  color: const Color(0xFF6B30B0),
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
  ;

  Object? s428() => GlassPicker<int>(
  options: const {0: 'Daily', 1: 'Weekly', 2: 'Monthly'},
  value: view,
  onChanged: (v) => setState(() => view = v),
  semanticsLabel: 'Repeat',
)
  ;

  Object? s429() => GlassPicker<int>(
  options: const {0: 'Never', 1: 'Daily', 2: 'Weekly', 3: 'Monthly', 4: 'Yearly'},
  value: view,
  onChanged: (v) => setState(() => view = v),
  semanticsLabel: 'Repeat',
  style: GlassPickerStyle.wheel,
)
  ;

  Object? s430() => GlassPicker<int>(
  options: const {0: 'Never', 1: 'Daily', 2: 'Weekly', 3: 'Monthly'},
  value: view,
  onChanged: (v) => setState(() => view = v),
  semanticsLabel: 'Repeat',
)
  ;

  Object? s431() => GlassPicker<int>(
  options: const {0: 'Never', 1: 'Daily', 2: 'Weekly', 3: 'Monthly'},
  value: view,
  onChanged: null,
  semanticsLabel: 'Repeat',
)
  ;

  Object? s432() => GlassPicker<int>(
  options: const {0: 'Never', 1: 'Daily', 2: 'Weekly', 3: 'Monthly', 4: 'Yearly', 5: 'Custom'},
  value: view,
  onChanged: (v) => setState(() => view = v),
  semanticsLabel: 'Repeat',
  style: GlassPickerStyle.wheel,
)
  ;

  Object? s433() => GlassPicker<int>(
  options: const {0: 'Never', 1: 'Daily', 2: 'Weekly', 3: 'Monthly'},
  value: view,
  onChanged: (v) => setState(() => view = v),
  semanticsLabel: 'Repeat',
  style: GlassPickerStyle.wheel,
)
  ;

  Object? s434() => GlassPicker<int>(
  options: const {0: 'Never', 1: 'Daily'},
  value: view,
  onChanged: (v) => setState(() => view = v),
  semanticsLabel: 'Repeat',
)
  ;

  Object? s435() => GlassPicker<int>(
  options: const {0: 'Never', 1: 'Daily', 2: 'Weekly', 3: 'Monthly', 4: 'Yearly', 5: 'Custom'},
  value: view,
  onChanged: (v) => setState(() => view = v),
  semanticsLabel: 'Repeat',
)
  ;

  Object? s436() => GlassPicker<int>(
  options: const {0: 'Never', 1: 'Daily', 2: 'Weekly', 3: 'Monthly', 4: 'Yearly', 5: 'Custom'},
  value: view,
  onChanged: null,
  semanticsLabel: 'Repeat',
  style: GlassPickerStyle.wheel,
)
  ;

  Object? s437() => GlassDatePicker(
  value: due,
  onChanged: (v) => setState(() => due = v),
  style: GlassDatePickerStyle.graphical,
)
  ;

  Object? s438() => GlassDatePicker(
  value: due,
  onChanged: (v) => setState(() => due = v),
)
  ;

  Object? s439() => GlassDatePicker(
  value: due,
  onChanged: (v) => setState(() => due = v),
  mode: GlassDatePickerMode.time,
  style: GlassDatePickerStyle.graphical,
)
  ;

  Object? s440() => GlassDatePicker(
  value: due,
  onChanged: (v) => setState(() => due = v),
  mode: GlassDatePickerMode.dateAndTime,
)
  ;

  Object? s441() => GlassDatePicker(
  value: due,
  onChanged: (v) => setState(() => due = v),
  mode: GlassDatePickerMode.dateAndTime,
  style: GlassDatePickerStyle.graphical,
)
  ;

  Object? s442() => GlassDatePicker(
  value: due,
  onChanged: (v) => setState(() => due = v),
  style: GlassDatePickerStyle.graphical,
  use24HourFormat: true,
)
  ;

  Object? s443() => GlassDatePicker(
  value: due,
  onChanged: (v) => setState(() => due = v),
  style: GlassDatePickerStyle.graphical,
  firstDayOfWeek: DateTime.sunday,
)
  ;

  Object? s444() => GlassDatePicker(
  value: due,
  onChanged: null,
  style: GlassDatePickerStyle.graphical,
)
  ;

  Object? s445() => GlassDatePicker(
  value: due,
  onChanged: (v) => setState(() => due = v),
  use24HourFormat: true,
  firstDayOfWeek: DateTime.sunday,
)
  ;

  Object? s446() => GlassDatePicker(
  value: due,
  onChanged: null,
  mode: GlassDatePickerMode.dateAndTime,
  style: GlassDatePickerStyle.graphical,
)
  ;

  Object? s447() => GlassColorPicker(
  color: colour,
  onChanged: (v) => setState(() => colour = v),
  semanticsLabel: 'Accent colour',
)
  ;

  Object? s448() => GlassColorPicker(
  color: colour,
  onChanged: (v) => setState(() => colour = v),
  semanticsLabel: 'Accent colour',
  style: GlassColorPickerStyle.inline,
)
  ;

  Object? s449() => GlassColorPicker(
  color: colour,
  onChanged: (v) => setState(() => colour = v),
  semanticsLabel: 'Accent colour',
  style: GlassColorPickerStyle.inline,
  supportsOpacity: false,
)
  ;

  Object? s450() => GlassColorPicker(
  color: colour,
  onChanged: null,
  semanticsLabel: 'Accent colour',
  style: GlassColorPickerStyle.inline,
)
  ;

  Object? s451() => GlassColorPicker(
  color: colour,
  onChanged: null,
  semanticsLabel: 'Accent colour',
  style: GlassColorPickerStyle.inline,
  supportsOpacity: false,
)
  ;

  Object? s452() => GlassMenuButton(
  semanticsLabel: 'More actions',
  items: [
    GlassMenuItem(label: 'Copy', onSelected: copy),
    GlassMenuItem(label: 'Delete', destructive: true, onSelected: delete),
  ],
  child: const Icon(Icons.more_horiz),
)
  ;

  Object? s453() => GlassMenuButton(
  semanticsLabel: 'File actions',
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      icon: const Icon(Icons.ios_share),
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      icon: const Icon(Icons.edit),
      onSelected: rename,
    ),
    GlassMenuItem(
      label: 'Delete',
      icon: const Icon(Icons.delete_outline),
      destructive: true,
      onSelected: delete,
    ),
  ],
  child: const Icon(Icons.more_horiz),
)
  ;

  Object? s454() => GlassMenuButton(
  semanticsLabel: 'File actions',
  items: [
    GlassMenuItem.section(
      title: 'Photo',
      items: [
        GlassMenuItem(
          label: 'Copy',
          icon: const Icon(Icons.copy),
          onSelected: copy,
        ),
        GlassMenuItem(
          label: 'Share',
          icon: const Icon(Icons.ios_share),
          onSelected: share,
        ),
        GlassMenuItem(
          label: 'Rename',
          icon: const Icon(Icons.edit),
          onSelected: rename,
        ),
      ],
    ),
    GlassMenuItem.section(
      items: [
        GlassMenuItem(
          label: 'As a grid',
          selected: true,
          onSelected: done,
        ),
        GlassMenuItem(
          label: 'Delete',
          icon: const Icon(Icons.delete_outline),
          destructive: true,
          onSelected: delete,
        ),
      ],
    ),
  ],
  child: const Icon(Icons.more_horiz),
)
  ;

  Object? s455() => GlassMenuButton(
  semanticsLabel: 'File actions',
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      icon: const Icon(Icons.ios_share),
      subtitle: 'A link anyone can open',
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      icon: const Icon(Icons.edit),
      onSelected: rename,
    ),
    GlassMenuItem.submenu(
      label: 'Move to',
      icon: const Icon(Icons.folder_outlined),
      items: [
        GlassMenuItem(
          label: 'Albums',
          onSelected: done,
        ),
      ],
    ),
    GlassMenuItem(
      label: 'Delete',
      icon: const Icon(Icons.delete_outline),
      destructive: true,
      onSelected: delete,
    ),
  ],
  child: const Icon(Icons.more_horiz),
)
  ;

  Object? s456() => GlassMenuButton(
  semanticsLabel: 'File actions',
  items: [
    GlassMenuItem(
      label: 'Copy',
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      onSelected: rename,
    ),
    GlassMenuItem(
      label: 'Delete',
      destructive: true,
      onSelected: delete,
    ),
  ],
  child: const Icon(Icons.more_horiz),
)
  ;

  Object? s457() => GlassMenuButton(
  semanticsLabel: 'File actions',
  enabled: false,
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      icon: const Icon(Icons.ios_share),
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      icon: const Icon(Icons.edit),
      onSelected: rename,
    ),
    GlassMenuItem(
      label: 'Delete',
      icon: const Icon(Icons.delete_outline),
      destructive: true,
      onSelected: delete,
    ),
  ],
  child: const Icon(Icons.more_horiz),
)
  ;

  Object? s458() => GlassMenuButton(
  semanticsLabel: 'File actions',
  menuWidth: 180,
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      icon: const Icon(Icons.ios_share),
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      icon: const Icon(Icons.edit),
      onSelected: rename,
    ),
    GlassMenuItem(
      label: 'Delete',
      icon: const Icon(Icons.delete_outline),
      destructive: true,
      onSelected: delete,
    ),
  ],
  child: const Icon(Icons.more_horiz),
)
  ;

  Object? s459() => GlassMenuButton(
  semanticsLabel: 'File actions',
  menuWidth: 235,
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      icon: const Icon(Icons.ios_share),
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      icon: const Icon(Icons.edit),
      onSelected: rename,
    ),
    GlassMenuItem(
      label: 'Delete',
      icon: const Icon(Icons.delete_outline),
      destructive: true,
      onSelected: delete,
    ),
  ],
  child: const Icon(Icons.more_horiz),
)
  ;

  Object? s460() => GlassMenuButton(
  semanticsLabel: 'File actions',
  menuWidth: 290,
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      icon: const Icon(Icons.ios_share),
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      icon: const Icon(Icons.edit),
      onSelected: rename,
    ),
    GlassMenuItem(
      label: 'Delete',
      icon: const Icon(Icons.delete_outline),
      destructive: true,
      onSelected: delete,
    ),
  ],
  child: const Icon(Icons.more_horiz),
)
  ;

  Object? s461() => GlassMenuButton(
  semanticsLabel: 'File actions',
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      icon: const Icon(Icons.ios_share),
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      icon: const Icon(Icons.edit),
      onSelected: rename,
    ),
  ],
  child: const Icon(Icons.more_horiz),
)
  ;

  Object? s462() => GlassMenuButton(
  semanticsLabel: 'File actions',
  items: [
    GlassMenuItem.section(
      title: 'Photo',
      items: [
        GlassMenuItem(
          label: 'Copy',
          icon: const Icon(Icons.copy),
          onSelected: copy,
        ),
        GlassMenuItem(
          label: 'Share',
          icon: const Icon(Icons.ios_share),
          onSelected: share,
        ),
        GlassMenuItem(
          label: 'Rename',
          icon: const Icon(Icons.edit),
          onSelected: rename,
        ),
      ],
    ),
    GlassMenuItem.section(
      items: [
        GlassMenuItem(
          label: 'Delete',
          icon: const Icon(Icons.delete_outline),
          destructive: true,
          onSelected: delete,
        ),
      ],
    ),
  ],
  child: const Icon(Icons.more_horiz),
)
  ;

  Object? s463() => GlassMenuButton(
  semanticsLabel: 'File actions',
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      icon: const Icon(Icons.ios_share),
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      icon: const Icon(Icons.edit),
      onSelected: rename,
    ),
    GlassMenuItem.submenu(
      label: 'Move to',
      icon: const Icon(Icons.folder_outlined),
      items: [
        GlassMenuItem(
          label: 'Albums',
          onSelected: done,
        ),
      ],
    ),
    GlassMenuItem(
      label: 'Delete',
      icon: const Icon(Icons.delete_outline),
      destructive: true,
      onSelected: delete,
    ),
  ],
  child: const Icon(Icons.more_horiz),
)
  ;

  Object? s464() => GlassMenuButton(
  semanticsLabel: 'File actions',
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      icon: const Icon(Icons.ios_share),
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      icon: const Icon(Icons.edit),
      onSelected: rename,
    ),
    GlassMenuItem(
      label: 'As a grid',
      selected: true,
      onSelected: done,
    ),
    GlassMenuItem(
      label: 'Delete',
      icon: const Icon(Icons.delete_outline),
      destructive: true,
      onSelected: delete,
    ),
  ],
  child: const Icon(Icons.more_horiz),
)
  ;

  Object? s465() => GlassMenuButton(
  semanticsLabel: 'File actions',
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      icon: const Icon(Icons.ios_share),
      subtitle: 'A link anyone can open',
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      icon: const Icon(Icons.edit),
      onSelected: rename,
    ),
    GlassMenuItem(
      label: 'Delete',
      icon: const Icon(Icons.delete_outline),
      destructive: true,
      onSelected: delete,
    ),
  ],
  child: const Icon(Icons.more_horiz),
)
  ;

  Object? s466() => GlassMenuButton(
  semanticsLabel: 'File actions',
  menuWidth: 180,
  items: [
    GlassMenuItem.section(
      title: 'Photo',
      items: [
        GlassMenuItem(
          label: 'Copy',
          icon: const Icon(Icons.copy),
          onSelected: copy,
        ),
        GlassMenuItem(
          label: 'Share',
          icon: const Icon(Icons.ios_share),
          subtitle: 'A link anyone can open',
          onSelected: share,
        ),
        GlassMenuItem(
          label: 'Rename',
          icon: const Icon(Icons.edit),
          onSelected: rename,
        ),
        GlassMenuItem.submenu(
          label: 'Move to',
          icon: const Icon(Icons.folder_outlined),
          items: [
            GlassMenuItem(
              label: 'Albums',
              onSelected: done,
            ),
          ],
        ),
      ],
    ),
    GlassMenuItem.section(
      items: [
        GlassMenuItem(
          label: 'As a grid',
          selected: true,
          onSelected: done,
        ),
        GlassMenuItem(
          label: 'Delete',
          icon: const Icon(Icons.delete_outline),
          destructive: true,
          onSelected: delete,
        ),
      ],
    ),
  ],
  child: const Icon(Icons.more_horiz),
)
  ;

  Object? s467() => GlassMenuButton(
  semanticsLabel: 'File actions',
  menuWidth: 290,
  enabled: false,
  items: [
    GlassMenuItem(
      label: 'Copy',
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      onSelected: rename,
    ),
  ],
  child: const Icon(Icons.more_horiz),
)
  ;

  Object? s468() => GlassContextMenu(
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
  ],
)
  ;

  Object? s469() => GlassContextMenu(
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      icon: const Icon(Icons.ios_share),
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      icon: const Icon(Icons.edit),
      onSelected: rename,
    ),
    GlassMenuItem(
      label: 'Delete',
      icon: const Icon(Icons.delete_outline),
      destructive: true,
      onSelected: delete,
    ),
  ],
)
  ;

  Object? s470() => GlassContextMenu(
  items: [
    GlassMenuItem.section(
      title: 'Photo',
      items: [
        GlassMenuItem(
          label: 'Copy',
          icon: const Icon(Icons.copy),
          onSelected: copy,
        ),
        GlassMenuItem(
          label: 'Share',
          icon: const Icon(Icons.ios_share),
          onSelected: share,
        ),
        GlassMenuItem(
          label: 'Rename',
          icon: const Icon(Icons.edit),
          onSelected: rename,
        ),
      ],
    ),
    GlassMenuItem.section(
      items: [
        GlassMenuItem(
          label: 'As a grid',
          selected: true,
          onSelected: done,
        ),
        GlassMenuItem(
          label: 'Delete',
          icon: const Icon(Icons.delete_outline),
          destructive: true,
          onSelected: delete,
        ),
      ],
    ),
  ],
)
  ;

  Object? s471() => GlassContextMenu(
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      icon: const Icon(Icons.ios_share),
      subtitle: 'A link anyone can open',
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      icon: const Icon(Icons.edit),
      onSelected: rename,
    ),
    GlassMenuItem.submenu(
      label: 'Move to',
      icon: const Icon(Icons.folder_outlined),
      items: [
        GlassMenuItem(
          label: 'Albums',
          onSelected: done,
        ),
      ],
    ),
    GlassMenuItem(
      label: 'Delete',
      icon: const Icon(Icons.delete_outline),
      destructive: true,
      onSelected: delete,
    ),
  ],
)
  ;

  Object? s472() => GlassContextMenu(
  width: 280,
  borderRadius: 32,
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      icon: const Icon(Icons.ios_share),
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      icon: const Icon(Icons.edit),
      onSelected: rename,
    ),
    GlassMenuItem(
      label: 'Delete',
      icon: const Icon(Icons.delete_outline),
      destructive: true,
      onSelected: delete,
    ),
  ],
)
  ;

  Object? s473() => GlassContextMenu(
  width: 180,
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      icon: const Icon(Icons.ios_share),
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      icon: const Icon(Icons.edit),
      onSelected: rename,
    ),
    GlassMenuItem(
      label: 'Delete',
      icon: const Icon(Icons.delete_outline),
      destructive: true,
      onSelected: delete,
    ),
  ],
)
  ;

  Object? s474() => GlassContextMenu(
  width: 235,
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      icon: const Icon(Icons.ios_share),
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      icon: const Icon(Icons.edit),
      onSelected: rename,
    ),
    GlassMenuItem(
      label: 'Delete',
      icon: const Icon(Icons.delete_outline),
      destructive: true,
      onSelected: delete,
    ),
  ],
)
  ;

  Object? s475() => GlassContextMenu(
  width: 290,
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      icon: const Icon(Icons.ios_share),
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      icon: const Icon(Icons.edit),
      onSelected: rename,
    ),
    GlassMenuItem(
      label: 'Delete',
      icon: const Icon(Icons.delete_outline),
      destructive: true,
      onSelected: delete,
    ),
  ],
)
  ;

  Object? s476() => GlassContextMenu(
  items: [
    GlassMenuItem(
      label: 'Copy',
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      onSelected: rename,
    ),
    GlassMenuItem(
      label: 'Delete',
      destructive: true,
      onSelected: delete,
    ),
  ],
)
  ;

  Object? s477() => GlassContextMenu(
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      icon: const Icon(Icons.ios_share),
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      icon: const Icon(Icons.edit),
      onSelected: rename,
    ),
  ],
)
  ;

  Object? s478() => GlassContextMenu(
  items: [
    GlassMenuItem.section(
      title: 'Photo',
      items: [
        GlassMenuItem(
          label: 'Copy',
          icon: const Icon(Icons.copy),
          onSelected: copy,
        ),
        GlassMenuItem(
          label: 'Share',
          icon: const Icon(Icons.ios_share),
          onSelected: share,
        ),
        GlassMenuItem(
          label: 'Rename',
          icon: const Icon(Icons.edit),
          onSelected: rename,
        ),
      ],
    ),
    GlassMenuItem.section(
      items: [
        GlassMenuItem(
          label: 'Delete',
          icon: const Icon(Icons.delete_outline),
          destructive: true,
          onSelected: delete,
        ),
      ],
    ),
  ],
)
  ;

  Object? s479() => GlassContextMenu(
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      icon: const Icon(Icons.ios_share),
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      icon: const Icon(Icons.edit),
      onSelected: rename,
    ),
    GlassMenuItem.submenu(
      label: 'Move to',
      icon: const Icon(Icons.folder_outlined),
      items: [
        GlassMenuItem(
          label: 'Albums',
          onSelected: done,
        ),
      ],
    ),
    GlassMenuItem(
      label: 'Delete',
      icon: const Icon(Icons.delete_outline),
      destructive: true,
      onSelected: delete,
    ),
  ],
)
  ;

  Object? s480() => GlassContextMenu(
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      icon: const Icon(Icons.ios_share),
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      icon: const Icon(Icons.edit),
      onSelected: rename,
    ),
    GlassMenuItem(
      label: 'As a grid',
      selected: true,
      onSelected: done,
    ),
    GlassMenuItem(
      label: 'Delete',
      icon: const Icon(Icons.delete_outline),
      destructive: true,
      onSelected: delete,
    ),
  ],
)
  ;

  Object? s481() => GlassContextMenu(
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      icon: const Icon(Icons.ios_share),
      subtitle: 'A link anyone can open',
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      icon: const Icon(Icons.edit),
      onSelected: rename,
    ),
    GlassMenuItem(
      label: 'Delete',
      icon: const Icon(Icons.delete_outline),
      destructive: true,
      onSelected: delete,
    ),
  ],
)
  ;

  Object? s482() => GlassContextMenu(
  borderRadius: 8,
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      icon: const Icon(Icons.ios_share),
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      icon: const Icon(Icons.edit),
      onSelected: rename,
    ),
    GlassMenuItem(
      label: 'Delete',
      icon: const Icon(Icons.delete_outline),
      destructive: true,
      onSelected: delete,
    ),
  ],
)
  ;

  Object? s483() => GlassContextMenu(
  borderRadius: 20,
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      icon: const Icon(Icons.ios_share),
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      icon: const Icon(Icons.edit),
      onSelected: rename,
    ),
    GlassMenuItem(
      label: 'Delete',
      icon: const Icon(Icons.delete_outline),
      destructive: true,
      onSelected: delete,
    ),
  ],
)
  ;

  Object? s484() => GlassContextMenu(
  borderRadius: 32,
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      icon: const Icon(Icons.ios_share),
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      icon: const Icon(Icons.edit),
      onSelected: rename,
    ),
    GlassMenuItem(
      label: 'Delete',
      icon: const Icon(Icons.delete_outline),
      destructive: true,
      onSelected: delete,
    ),
  ],
)
  ;

  Object? s485() => GlassContextMenu(
  width: 180,
  borderRadius: 8,
  items: [
    GlassMenuItem.section(
      title: 'Photo',
      items: [
        GlassMenuItem(
          label: 'Copy',
          icon: const Icon(Icons.copy),
          onSelected: copy,
        ),
        GlassMenuItem(
          label: 'Share',
          icon: const Icon(Icons.ios_share),
          subtitle: 'A link anyone can open',
          onSelected: share,
        ),
        GlassMenuItem(
          label: 'Rename',
          icon: const Icon(Icons.edit),
          onSelected: rename,
        ),
        GlassMenuItem.submenu(
          label: 'Move to',
          icon: const Icon(Icons.folder_outlined),
          items: [
            GlassMenuItem(
              label: 'Albums',
              onSelected: done,
            ),
          ],
        ),
      ],
    ),
    GlassMenuItem.section(
      items: [
        GlassMenuItem(
          label: 'As a grid',
          selected: true,
          onSelected: done,
        ),
        GlassMenuItem(
          label: 'Delete',
          icon: const Icon(Icons.delete_outline),
          destructive: true,
          onSelected: delete,
        ),
      ],
    ),
  ],
)
  ;

  Object? s486() => GlassContextMenu(
  width: 290,
  borderRadius: 32,
  items: [
    GlassMenuItem(
      label: 'Copy',
      onSelected: copy,
    ),
    GlassMenuItem(
      label: 'Share',
      onSelected: share,
    ),
    GlassMenuItem(
      label: 'Rename',
      onSelected: rename,
    ),
  ],
)
  ;

  Object? s487() => Builder(
  // The popover opens beside the widget of this context.
  builder: (context) => GlassButton(
    onPressed: () => showGlassPopover<void>(
      context: context,
      builder: (context) => const Text('48 of 64 GB are used.'),
    ),
    child: const Text('Storage'),
  ),
)
  ;

  Future<void> s488() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 260,
  padding: const EdgeInsets.all(16),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s489() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 320,
  padding: const EdgeInsets.all(28),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s490() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 260,
  padding: const EdgeInsets.all(16),
  barrierDismissible: false,
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s491() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 220,
  padding: const EdgeInsets.all(16),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s492() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 280,
  padding: const EdgeInsets.all(16),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s493() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 340,
  padding: const EdgeInsets.all(16),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s494() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 260,
  padding: const EdgeInsets.all(8),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s495() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 260,
  padding: const EdgeInsets.all(18),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s496() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 260,
  padding: const EdgeInsets.all(28),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s497() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 220,
  padding: const EdgeInsets.all(8),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s498() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 340,
  padding: const EdgeInsets.all(28),
  barrierDismissible: false,
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s499() async {
showGlassSheet<void>(
  context: context,
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s500() async {
await showGlassSheet<void>(
  context: context,
  barrierColor: const Color(0x73000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s501() async {
await showGlassSheet<void>(
  context: context,
  barrierColor: const Color(0x73000000),
  detents: const [GlassSheetDetent.medium, GlassSheetDetent.large],
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s502() async {
await showGlassSheet<void>(
  context: context,
  desktopMaxWidth: 360,
  barrierColor: const Color(0x73000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s503() async {
await showGlassSheet<void>(
  context: context,
  barrierColor: const Color(0x00000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s504() async {
await showGlassSheet<void>(
  context: context,
  barrierDismissible: false,
  barrierColor: const Color(0x99000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s505() async {
await showGlassSheet<void>(
  context: context,
  desktopMaxWidth: 320,
  barrierColor: const Color(0x73000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s506() async {
await showGlassSheet<void>(
  context: context,
  desktopMaxWidth: 480,
  barrierColor: const Color(0x73000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s507() async {
await showGlassSheet<void>(
  context: context,
  desktopMaxWidth: 640,
  barrierColor: const Color(0x73000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s508() async {
await showGlassSheet<void>(
  context: context,
  barrierColor: const Color(0x59000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s509() async {
await showGlassSheet<void>(
  context: context,
  barrierColor: const Color(0xB3000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s510() async {
await showGlassSheet<void>(
  context: context,
  barrierDismissible: false,
  barrierColor: const Color(0x73000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s511() async {
await showGlassSheet<void>(
  context: context,
  barrierColor: const Color(0x73000000),
  detents: const [GlassSheetDetent.height(360)],
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s512() async {
await showGlassSheet<void>(
  context: context,
  desktopMaxWidth: 320,
  barrierColor: const Color(0x00000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s513() async {
await showGlassSheet<void>(
  context: context,
  desktopMaxWidth: 640,
  barrierDismissible: false,
  barrierColor: const Color(0xB3000000),
  detents: const [GlassSheetDetent.height(360)],
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s514() async {
final bool? allow = await showGlassAlert<bool>(
  context: context,
  title: 'Allow notifications?',
  actions: const [
    GlassAlertAction(
      label: 'Cancel',
      value: false,
      role: GlassActionRole.cancel,
    ),
    GlassAlertAction(label: 'Allow', value: true, isDefault: true),
  ],
);
  }

  Future<void> s515() async {
final bool? answer = await showGlassAlert<bool>(
  context: context,
  title: 'Allow notifications?',
  message: 'Only when a friend shares a photo.',
  actions: const [
      GlassAlertAction(
        label: 'Cancel',
        value: false,
        role: GlassActionRole.cancel,
      ),
      GlassAlertAction(
        label: 'Allow',
        value: true,
        isDefault: true,
      ),
    ],
);
  }

  Future<void> s516() async {
final bool? answer = await showGlassAlert<bool>(
  context: context,
  title: 'Delete this album?',
  message: 'Its 24 photos go with it.',
  actions: const [
      GlassAlertAction(
        label: 'Cancel',
        value: false,
        role: GlassActionRole.cancel,
      ),
      GlassAlertAction(
        label: 'Delete',
        value: true,
        role: GlassActionRole.destructive,
      ),
    ],
);
  }

  Future<void> s517() async {
final bool? answer = await showGlassAlert<bool>(
  context: context,
  title: 'Allow notifications?',
  message: 'Only when a friend shares a photo.',
  actions: const [
      GlassAlertAction(
        label: 'Cancel',
        value: false,
        role: GlassActionRole.cancel,
      ),
      GlassAlertAction(
        label: 'Later',
      ),
      GlassAlertAction(
        label: 'Allow',
        value: true,
        isDefault: true,
      ),
    ],
);
  }

  Future<void> s518() async {
final bool? answer = await showGlassAlert<bool>(
  context: context,
  title: 'Allow notifications?',
  actions: const [
      GlassAlertAction(
        label: 'Cancel',
        value: false,
        role: GlassActionRole.cancel,
      ),
      GlassAlertAction(
        label: 'Allow',
        value: true,
        isDefault: true,
      ),
    ],
);
  }

  Future<void> s519() async {
final bool? answer = await showGlassAlert<bool>(
  context: context,
  title: 'Delete this album?',
  message: 'Its 24 photos go with it.',
  actions: const [
      GlassAlertAction(
        label: 'Cancel',
        value: false,
        role: GlassActionRole.cancel,
      ),
      GlassAlertAction(
        label: 'Later',
      ),
      GlassAlertAction(
        label: 'Delete',
        value: true,
        role: GlassActionRole.destructive,
      ),
    ],
);
  }

  Future<void> s520() async {
showGlassActionSheet<void>(
  context: context,
  title: 'This photo',
  actions: [
    GlassAlertAction(label: 'Duplicate', onPressed: duplicate),
    GlassAlertAction(
      label: 'Delete photo',
      role: GlassActionRole.destructive,
      onPressed: delete,
    ),
  ],
);
  }

  Future<void> s521() async {
await showGlassActionSheet<void>(
  context: context,
  title: 'This photo',
  actions: [
      GlassAlertAction(
        label: 'Share',
        onPressed: share,
      ),
      GlassAlertAction(
        label: 'Duplicate',
        onPressed: duplicate,
      ),
      GlassAlertAction(
        label: 'Delete photo',
        role: GlassActionRole.destructive,
        onPressed: delete,
      ),
    ],
);
  }

  Future<void> s522() async {
await showGlassActionSheet<void>(
  context: context,
  title: 'This photo',
  actions: [
      GlassAlertAction(
        label: 'Share',
        onPressed: share,
      ),
      GlassAlertAction(
        label: 'Duplicate',
        onPressed: duplicate,
      ),
    ],
);
  }

  Future<void> s523() async {
await showGlassActionSheet<void>(
  context: context,
  actions: [
      GlassAlertAction(
        label: 'Share',
        onPressed: share,
      ),
      GlassAlertAction(
        label: 'Duplicate',
        onPressed: duplicate,
      ),
      GlassAlertAction(
        label: 'Delete photo',
        role: GlassActionRole.destructive,
        onPressed: delete,
      ),
    ],
);
  }

  Future<void> s524() async {
await showGlassActionSheet<void>(
  context: context,
  title: 'This photo',
  actions: [
      GlassAlertAction(
        label: 'Duplicate',
        onPressed: duplicate,
      ),
      GlassAlertAction(
        label: 'Delete photo',
        role: GlassActionRole.destructive,
        onPressed: delete,
      ),
    ],
);
  }

  Future<void> s525() async {
await showGlassActionSheet<void>(
  context: context,
  title: 'This photo',
  actions: [
      GlassAlertAction(
        label: 'Share',
        onPressed: share,
      ),
      GlassAlertAction(
        label: 'Duplicate',
        onPressed: duplicate,
      ),
      GlassAlertAction(
        label: 'Delete photo',
        role: GlassActionRole.destructive,
        onPressed: delete,
      ),
    ],
  cancelLabel: 'Keep it',
);
  }

  Future<void> s526() async {
await showGlassActionSheet<void>(
  context: context,
  actions: [
      GlassAlertAction(
        label: 'Share',
        onPressed: share,
      ),
      GlassAlertAction(
        label: 'Duplicate',
        onPressed: duplicate,
      ),
    ],
  cancelLabel: 'Keep it',
);
  }

  Future<void> s527() async {
showGlassToast(
  context: context,
  message: 'Moved to Archive',
  icon: const Icon(Icons.archive_outlined),
  actionLabel: 'Undo',
  onAction: undo,
);
  }

  Future<void> s528() async {
showGlassToast(
  context: context,
  message: 'Saved to Photos',
  icon: const Icon(Icons.archive_outlined),
);
  }

  Future<void> s529() async {
showGlassToast(
  context: context,
  message: 'Moved to Archive',
);
  }

  Future<void> s530() async {
showGlassToast(
  context: context,
  message: 'Moved to Archive',
  icon: const Icon(Icons.archive_outlined),
  actionLabel: 'Undo',
  onAction: undo,
  duration: const Duration(seconds: 8),
);
  }

  Future<void> s531() async {
showGlassToast(
  context: context,
  message: 'Saved to Photos',
  icon: const Icon(Icons.archive_outlined),
  actionLabel: 'Undo',
  onAction: undo,
);
  }

  Future<void> s532() async {
showGlassToast(
  context: context,
  message: 'Message sent',
  icon: const Icon(Icons.archive_outlined),
  actionLabel: 'Undo',
  onAction: undo,
);
  }

  Future<void> s533() async {
showGlassToast(
  context: context,
  message: 'Moved to Archive',
  actionLabel: 'Undo',
  onAction: undo,
);
  }

  Future<void> s534() async {
showGlassToast(
  context: context,
  message: 'Moved to Archive',
  icon: const Icon(Icons.archive_outlined),
);
  }

  Future<void> s535() async {
showGlassToast(
  context: context,
  message: 'Moved to Archive',
  icon: const Icon(Icons.archive_outlined),
  actionLabel: 'Undo',
  onAction: undo,
  duration: const Duration(seconds: 1),
);
  }

  Future<void> s536() async {
showGlassToast(
  context: context,
  message: 'Message sent',
  duration: const Duration(seconds: 8),
);
  }

  Object? s537() => GlassSearchBar(
  placeholder: 'Search songs',
  onChanged: (query) => setState(() => this.query = query),
)
  ;

  Object? s538() => GlassSearchBar(
  placeholder: 'Search places',
  onChanged: (query) => setState(() => this.query = query),
)
  ;

  Object? s539() => GlassSearchBar(
  placeholder: 'Search songs',
  onSubmitted: (query) => setState(() => this.query = query),
)
  ;

  Object? s540() => GlassSearchBar(
  placeholder: 'Search settings',
  onChanged: (query) => setState(() => this.query = query),
)
  ;

  Object? s541() => GlassSearchBar(
  placeholder: 'Search songs',
  onChanged: (query) => setState(() => this.query = query),
  autofocus: true,
)
  ;

  Object? s542() => GlassSearchBar(
  placeholder: 'Search settings',
  onSubmitted: (query) => setState(() => this.query = query),
)
  ;

  Object? s543() => GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
  errorText: valid ? null : 'Enter an email address.',
)
  ;

  Object? s544() => GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
  prefix: const Icon(Icons.mail_outline),
)
  ;

  Object? s545() => GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
  prefix: const Icon(Icons.mail_outline),
  errorText: 'Enter an email address.',
)
  ;

  Object? s546() => GlassTextField(
  placeholder: 'Note',
  keyboardType: TextInputType.multiline,
  prefix: const Icon(Icons.notes),
  maxLines: 3,
)
  ;

  Object? s547() => GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
  prefix: const Icon(Icons.mail_outline),
  enabled: false,
)
  ;

  Object? s548() => GlassTextField(
  placeholder: 'Name',
  keyboardType: TextInputType.name,
  prefix: const Icon(Icons.person_outline),
)
  ;

  Object? s549() => GlassTextField(
  placeholder: 'Note',
  keyboardType: TextInputType.multiline,
  prefix: const Icon(Icons.notes),
)
  ;

  Object? s550() => GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
)
  ;

  Object? s551() => GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
  prefix: const Icon(Icons.mail_outline),
  obscureText: true,
)
  ;

  Object? s552() => GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
  prefix: const Icon(Icons.mail_outline),
  maxLines: 3,
)
  ;

  Object? s553() => GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
  prefix: const Icon(Icons.mail_outline),
  errorText: 'Enter an email address.',
  obscureText: true,
)
  ;

  Object? s554() => GlassTextField(
  placeholder: 'Note',
  keyboardType: TextInputType.multiline,
  enabled: false,
  maxLines: 3,
)
  ;

  Object? s555() => const GlassSecureField(
  placeholder: 'Password',
)
  ;

  Object? s556() => const GlassSecureField(
  placeholder: 'Password',
  errorText: 'Too short.',
)
  ;

  Object? s557() => const GlassSecureField(
  placeholder: 'Password',
  revealable: false,
)
  ;

  Object? s558() => const GlassSecureField(
  placeholder: 'Password',
  enabled: false,
)
  ;

  Object? s559() => const GlassSecureField(
  placeholder: 'Password',
  revealable: false,
  enabled: false,
)
  ;

  Object? s560() => const GlassTextEditor(
  placeholder: 'Write a note',
  minLines: 3,
)
  ;

  Object? s561() => const GlassTextEditor(
  placeholder: 'Write a note',
)
  ;

  Object? s562() => const GlassTextEditor(
  placeholder: 'Write a note',
  errorText: 'Write something first.',
)
  ;

  Object? s563() => const GlassTextEditor(
  placeholder: 'Write a note',
  enabled: false,
)
  ;

  Object? s564() => const GlassTextEditor(
  placeholder: 'Write a note',
  minLines: 2,
)
  ;

  Object? s565() => const GlassTextEditor(
  placeholder: 'Write a note',
  minLines: 6,
)
  ;

  Object? s566() => const GlassTextEditor(
  placeholder: 'Write a note',
  minLines: 2,
  errorText: 'Write something first.',
)
  ;

  Object? s567() => const GlassTextEditor(
  placeholder: 'Write a note',
  minLines: 6,
  enabled: false,
)
  ;

  Object? s568() => GlassCard(
  onPressed: openAlbum,
  child: const Text('Sunset'),
)
  ;

  Object? s569() => GlassCard(
  padding: const EdgeInsets.all(16),
  borderRadius: 28,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s570() => GlassCard(
  padding: const EdgeInsets.all(8),
  borderRadius: 16,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s571() => GlassCard(
  padding: const EdgeInsets.all(16),
  borderRadius: 28,
  child: const Text('Slow Harbour'),
)
  ;

  Object? s572() => GlassCard(
  padding: const EdgeInsets.all(8),
  borderRadius: 28,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s573() => GlassCard(
  padding: const EdgeInsets.all(18),
  borderRadius: 28,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s574() => GlassCard(
  padding: const EdgeInsets.all(28),
  borderRadius: 28,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s575() => GlassCard(
  padding: const EdgeInsets.all(16),
  borderRadius: 8,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s576() => GlassCard(
  padding: const EdgeInsets.all(16),
  borderRadius: 24,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s577() => GlassCard(
  padding: const EdgeInsets.all(16),
  borderRadius: 40,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s578() => GlassCard(
  padding: const EdgeInsets.all(8),
  borderRadius: 8,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s579() => GlassCard(
  padding: const EdgeInsets.all(28),
  borderRadius: 40,
  child: const Text('Slow Harbour'),
)
  ;

  Object? s580() => GlassListSection(
  header: 'Network',
  children: [
    GlassListTile(
      title: 'Bluetooth',
      leading: const Icon(Icons.bluetooth),
      trailing: const Text('On'),
      showChevron: true,
      onTap: openBluetooth,
    ),
  ],
)
  ;

  Object? s581() => GlassListSection(
  header: 'Network',
  footer: 'Nearby devices can find you.',
  children: [
    GlassListTile(
      title: 'Bluetooth',
      leading: const Icon(Icons.bluetooth),
      trailing: const Text('On'),
      showChevron: true,
      onTap: openBluetooth,
    ),
  ],
)
  ;

  Object? s582() => GlassListSection(
  header: 'Network',
  footer: 'Nearby devices can find you.',
  children: [
    GlassListTile(
      title: 'Bluetooth',
      subtitle: '2 devices',
      leading: const Icon(Icons.bluetooth),
      trailing: const Text('On'),
      showChevron: true,
      onTap: openBluetooth,
    ),
  ],
)
  ;

  Object? s583() => GlassListSection(
  children: [
    GlassListTile(
      title: 'Bluetooth',
      trailing: const Text('On'),
      showChevron: true,
      onTap: openBluetooth,
    ),
  ],
)
  ;

  Object? s584() => GlassListSection(
  footer: 'Nearby devices can find you.',
  children: [
    GlassListTile(
      title: 'Bluetooth',
      leading: const Icon(Icons.bluetooth),
      trailing: const Text('On'),
      showChevron: true,
      onTap: openBluetooth,
    ),
  ],
)
  ;

  Object? s585() => GlassListSection(
  header: 'Network',
  footer: 'Nearby devices can find you.',
  children: [
    GlassListTile(
      title: 'Bluetooth',
      trailing: const Text('On'),
      showChevron: true,
      onTap: openBluetooth,
    ),
  ],
)
  ;

  Object? s586() => GlassListSection(
  header: 'Network',
  footer: 'Nearby devices can find you.',
  children: [
    GlassListTile(
      title: 'Bluetooth',
      leading: const Icon(Icons.bluetooth),
      trailing: const Text('On'),
      onTap: openBluetooth,
    ),
  ],
)
  ;

  Object? s587() => GlassListSection(
  children: [
    GlassListTile(
      title: 'Bluetooth',
      trailing: const Text('On'),
      onTap: openBluetooth,
    ),
  ],
)
  ;

  Object? s588() => const GlassDisclosureGroup(
  title: 'Advanced',
  children: [Text('Proxy'), Text('DNS')],
)
  ;

  Object? s589() => GlassDisclosureGroup(
  title: 'Advanced',
  leading: const Icon(Icons.tune),
  expanded: open,
  onExpansionChanged: (v) => setState(() => open = v),
  children: const [Text('Proxy: off'), Text('DNS: automatic'), Text('IPv6: on')],
)
  ;

  Object? s590() => GlassDisclosureGroup(
  title: 'Advanced',
  expanded: open,
  onExpansionChanged: (v) => setState(() => open = v),
  children: const [Text('Proxy: off'), Text('DNS: automatic'), Text('IPv6: on')],
)
  ;

  Object? s591() => GlassDisclosureGroup(
  title: 'Advanced',
  leading: const Icon(Icons.tune),
  expanded: open,
  onExpansionChanged: (v) => setState(() => open = v),
  children: const [Text('Proxy: off'), Text('DNS: automatic'), Text('IPv6: on'), Text('Private address')],
)
  ;

  Object? s592() => GlassDisclosureGroup(
  title: 'Advanced',
  leading: const Icon(Icons.tune),
  expanded: open,
  onExpansionChanged: (v) => setState(() => open = v),
  children: const [Text('Proxy: off')],
)
  ;

  Object? s593() => GlassDisclosureGroup(
  title: 'Advanced',
  expanded: open,
  onExpansionChanged: (v) => setState(() => open = v),
  children: const [Text('Proxy: off'), Text('DNS: automatic'), Text('IPv6: on'), Text('Private address')],
)
  ;

  Object? s594() => GlassSwipeActions(
  trailing: [
    GlassSwipeAction(label: 'Delete', destructive: true, onPressed: delete),
  ],
  child: const GlassListTile(title: 'Harbour at dusk'),
)
  ;

  Object? s595() => GlassSwipeActions(
  leading: [GlassSwipeAction(label: 'Read', onPressed: done)],
  trailing: [
      GlassSwipeAction(label: 'Delete', destructive: true, onPressed: delete),
      GlassSwipeAction(label: 'Flag', onPressed: favourite),
    ],
  actionWidth: 76,
  child: const GlassListTile(title: 'Harbour at dusk'),
)
  ;

  Object? s596() => GlassSwipeActions(
  leading: [GlassSwipeAction(label: 'Read', onPressed: done)],
  trailing: [
      GlassSwipeAction(label: 'Delete', destructive: true, onPressed: delete),
      GlassSwipeAction(label: 'Flag', onPressed: favourite),
      GlassSwipeAction(label: 'Share', onPressed: share),
    ],
  actionWidth: 68,
  child: const GlassListTile(title: 'Harbour at dusk'),
)
  ;

  Object? s597() => GlassSwipeActions(
  leading: [GlassSwipeAction(label: 'Read', onPressed: done)],
  trailing: [
      GlassSwipeAction(label: 'Delete', destructive: true, onPressed: delete),
    ],
  actionWidth: 76,
  child: const GlassListTile(title: 'Harbour at dusk'),
)
  ;

  Object? s598() => GlassSwipeActions(
  leading: [GlassSwipeAction(label: 'Read', onPressed: done)],
  trailing: [
      GlassSwipeAction(label: 'Delete', destructive: true, onPressed: delete),
      GlassSwipeAction(label: 'Flag', onPressed: favourite),
      GlassSwipeAction(label: 'Share', onPressed: share),
    ],
  actionWidth: 76,
  child: const GlassListTile(title: 'Harbour at dusk'),
)
  ;

  Object? s599() => GlassSwipeActions(
  trailing: [
      GlassSwipeAction(label: 'Delete', destructive: true, onPressed: delete),
      GlassSwipeAction(label: 'Flag', onPressed: favourite),
    ],
  actionWidth: 76,
  child: const GlassListTile(title: 'Harbour at dusk'),
)
  ;

  Object? s600() => GlassSwipeActions(
  leading: [GlassSwipeAction(label: 'Read', onPressed: done)],
  trailing: [
      GlassSwipeAction(label: 'Delete', destructive: true, onPressed: delete),
      GlassSwipeAction(label: 'Flag', onPressed: favourite),
    ],
  allowsFullSwipe: false,
  actionWidth: 76,
  child: const GlassListTile(title: 'Harbour at dusk'),
)
  ;

  Object? s601() => GlassSwipeActions(
  leading: [GlassSwipeAction(label: 'Read', onPressed: done)],
  trailing: [
      GlassSwipeAction(label: 'Delete', destructive: true, onPressed: delete),
      GlassSwipeAction(label: 'Flag', onPressed: favourite),
    ],
  actionWidth: 64,
  child: const GlassListTile(title: 'Harbour at dusk'),
)
  ;

  Object? s602() => GlassSwipeActions(
  leading: [GlassSwipeAction(label: 'Read', onPressed: done)],
  trailing: [
      GlassSwipeAction(label: 'Delete', destructive: true, onPressed: delete),
      GlassSwipeAction(label: 'Flag', onPressed: favourite),
    ],
  child: const GlassListTile(title: 'Harbour at dusk'),
)
  ;

  Object? s603() => GlassSwipeActions(
  leading: [GlassSwipeAction(label: 'Read', onPressed: done)],
  trailing: [
      GlassSwipeAction(label: 'Delete', destructive: true, onPressed: delete),
      GlassSwipeAction(label: 'Flag', onPressed: favourite),
    ],
  actionWidth: 96,
  child: const GlassListTile(title: 'Harbour at dusk'),
)
  ;

  Object? s604() => GlassSwipeActions(
  leading: [GlassSwipeAction(label: 'Read', onPressed: done)],
  trailing: [
      GlassSwipeAction(label: 'Delete', destructive: true, onPressed: delete),
    ],
  actionWidth: 64,
  child: const GlassListTile(title: 'Harbour at dusk'),
)
  ;

  Object? s605() => GlassSwipeActions(
  trailing: [
      GlassSwipeAction(label: 'Delete', destructive: true, onPressed: delete),
      GlassSwipeAction(label: 'Flag', onPressed: favourite),
      GlassSwipeAction(label: 'Share', onPressed: share),
    ],
  allowsFullSwipe: false,
  actionWidth: 96,
  child: const GlassListTile(title: 'Harbour at dusk'),
)
  ;

  Object? s606() => GlassContentUnavailable(
  title: 'No results',
  icon: const Icon(Icons.search),
  description: 'Check the spelling or try another word.',
  actions: [GlassButton(onPressed: undo, child: const Text('Clear search'))],
)
  ;

  Object? s607() => GlassContentUnavailable(
  title: 'No results',
  icon: const Icon(Icons.search_off),
  description: 'Check the spelling or try another word.',
  actions: [GlassButton(onPressed: undo, child: const Text('Clear search'))],
)
  ;

  Object? s608() => GlassContentUnavailable(
  title: 'You are offline',
  icon: const Icon(Icons.wifi_off),
  description: 'Connect to the internet to see your feed.',
  actions: [GlassButton(onPressed: undo, child: const Text('Try again'))],
)
  ;

  Object? s609() => GlassContentUnavailable(
  title: 'No messages',
  icon: const Icon(Icons.inbox),
  description: 'New messages show up here.',
)
  ;

  Object? s610() => GlassContentUnavailable(
  title: 'No results',
)
  ;

  Object? s611() => GlassContentUnavailable(
  title: 'No messages',
  icon: const Icon(Icons.inbox),
  description: 'New messages show up here.',
  actions: [GlassButton(onPressed: undo, child: const Text('Write one'))],
)
  ;

  Object? s612() => GlassContentUnavailable(
  title: 'No results',
  description: 'Check the spelling or try another word.',
  actions: [GlassButton(onPressed: undo, child: const Text('Clear search'))],
)
  ;

  Object? s613() => GlassContentUnavailable(
  title: 'No results',
  icon: const Icon(Icons.search_off),
  actions: [GlassButton(onPressed: undo, child: const Text('Clear search'))],
)
  ;

  Object? s614() => GlassContentUnavailable(
  title: 'No results',
  icon: const Icon(Icons.search_off),
  description: 'Check the spelling or try another word.',
)
  ;

  Object? s615() => GlassContentUnavailable(
  title: 'No messages',
)
  ;
}

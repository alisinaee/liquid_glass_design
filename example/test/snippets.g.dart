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

  Object? s15() => GlassSurface(
  spec: GlassOpticalSpec.iosClear, // or iosRegular, frosted, droplet
  child: const SizedBox(width: 132, height: 72),
)
  ;

  Object? s16() => GlassSurface(
  spec: GlassOpticalSpec.iosRegular,
  borderRadius: 44,
  draggable: true,
  child: const Text('Regular'),
)
  ;

  Object? s17() => GlassSurface(
  spec: GlassOpticalSpec.iosClear,
  borderRadius: 44,
  draggable: true,
  child: const Text('Clear'),
)
  ;

  Object? s18() => GlassSurface(
  spec: GlassOpticalSpec.frosted,
  borderRadius: 44,
  draggable: true,
  child: const Text('Frosted'),
)
  ;

  Object? s19() => GlassSurface(
  spec: GlassOpticalSpec.droplet,
  borderRadius: 72,
  draggable: true,
  child: const Text('Droplet'),
)
  ;

  Object? s20() => GlassSurface(
  spec: GlassOpticalSpec.droplet,
  borderRadius: 44,
  draggable: true,
  child: const Text('Droplet'),
)
  ;

  Object? s21() => GlassSurface(
  spec: GlassOpticalSpec.iosRegular.copyWith(tint: -0.80),
  borderRadius: 44,
  draggable: true,
  child: const Text('Regular'),
)
  ;

  Object? s22() => GlassSurface(
  spec: GlassOpticalSpec.iosRegular.copyWith(tint: 0.80),
  borderRadius: 44,
  draggable: true,
  child: const Text('Regular'),
)
  ;

  Object? s23() => GlassSurface(
  spec: GlassOpticalSpec.iosRegular,
  borderRadius: 8,
  draggable: true,
  child: const Text('Regular'),
)
  ;

  Object? s24() => GlassSurface(
  spec: GlassOpticalSpec.iosRegular,
  borderRadius: 40,
  draggable: true,
  child: const Text('Regular'),
)
  ;

  Object? s25() => GlassSurface(
  spec: GlassOpticalSpec.iosRegular,
  borderRadius: 72,
  draggable: true,
  child: const Text('Regular'),
)
  ;

  Object? s26() => GlassSurface(
  spec: GlassOpticalSpec.iosRegular,
  borderRadius: 44,
  child: const Text('Regular'),
)
  ;

  Object? s27() => GlassSurface(
  spec: GlassOpticalSpec.iosRegular.copyWith(tint: -0.80),
  borderRadius: 8,
  draggable: true,
  child: const Text('Regular'),
)
  ;

  Object? s28() => GlassSurface(
  spec: GlassOpticalSpec.droplet.copyWith(tint: 0.80),
  borderRadius: 72,
  child: const Text('Droplet'),
)
  ;

  Object? s29() => GlassSurface(
  tint: const Color(0xFF007AFF).withValues(alpha: 0.75),
  child: const Text('Blue'),
)
  ;

  Object? s30() => GlassSurface(
  tint: const Color(0xFF0066D6).withValues(alpha: 0.75),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s31() => GlassSurface(
  tint: const Color(0xFFB51E50).withValues(alpha: 0.55),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s32() => GlassSurface(
  tint: const Color(0xFF17803D).withValues(alpha: 1.00),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s33() => GlassSurface(
  tint: const Color(0xFF6B30B0).withValues(alpha: 0.75),
  borderRadius: 60,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s34() => GlassSurface(
  tint: const Color(0xFF17803D).withValues(alpha: 0.75),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s35() => GlassSurface(
  tint: const Color(0xFFB94311).withValues(alpha: 0.75),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s36() => GlassSurface(
  tint: const Color(0xFFB51E50).withValues(alpha: 0.75),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s37() => GlassSurface(
  tint: const Color(0xFF6B30B0).withValues(alpha: 0.75),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s38() => GlassSurface(
  tint: const Color(0xFF0066D6).withValues(alpha: 0.50),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s39() => GlassSurface(
  tint: const Color(0xFF0066D6).withValues(alpha: 1.00),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s40() => GlassSurface(
  tint: const Color(0xFF0066D6).withValues(alpha: 0.75),
  borderRadius: 12,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s41() => GlassSurface(
  tint: const Color(0xFF0066D6).withValues(alpha: 0.75),
  borderRadius: 36,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s42() => GlassSurface(
  tint: const Color(0xFF0066D6).withValues(alpha: 0.75),
  borderRadius: 60,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s43() => GlassSurface(
  tint: const Color(0xFF0066D6).withValues(alpha: 0.75),
  borderRadius: 40,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s44() => GlassSurface(
  tint: const Color(0xFF0066D6).withValues(alpha: 0.50),
  borderRadius: 12,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s45() => GlassSurface(
  tint: const Color(0xFF6B30B0).withValues(alpha: 1.00),
  borderRadius: 60,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s46() => Container(
  decoration: const ShapeDecoration(
    color: Color(0x14FFFFFF),
    shape: SuperellipseBorder(radius: 36),
  ),
)
  ;

  Object? s47() => Container(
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

  Object? s48() => Container(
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

  Object? s49() => Container(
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

  Object? s50() => Container(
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

  Object? s51() => Container(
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

  Object? s52() => Container(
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

  Object? s53() => Container(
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

  Object? s54() => Container(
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

  Object? s55() => Container(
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

  Object? s56() => Container(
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

  Object? s57() => Container(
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

  Object? s58() => Container(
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

  Object? s59() => Container(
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

  Object? s60() => Container(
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

  Object? s61() => Container(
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

  Object? s62() => Container(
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

  Future<void> s63() async {
// Glass that can be pulled:
GlassSurface(draggable: true, stretch: 1.6, child: const Text('Pull me'));

// A spring for your own motion:
controller.animateWith(
  GlassSpring(start: controller.value, end: 1, dampingRatio: 0.8),
);
  }

  Future<void> s64() async {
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

  Future<void> s65() async {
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

  Future<void> s66() async {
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

  Future<void> s67() async {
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

  Future<void> s68() async {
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

  Future<void> s69() async {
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

  Future<void> s70() async {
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

  Future<void> s71() async {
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

  Future<void> s72() async {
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

  Future<void> s73() async {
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

  Future<void> s74() async {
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

  Future<void> s75() async {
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

  Future<void> s76() async {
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

  Future<void> s77() async {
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

  Future<void> s78() async {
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

  Object? s79() => GlassLayerGroup(
  child: Row(
    children: const [
      GlassSurface(child: Text('One')),
      SizedBox(width: 10),
      GlassSurface(child: Text('Two')),
    ],
  ),
)
  ;

  Future<Object?> s80() async {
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

  Object? s81() => Row(
  mainAxisSize: MainAxisSize.min,
  spacing: 10,
  children: const [
    GlassSurface(child: Text('Back')),
    GlassSurface(draggable: true, child: Text('Play')),
    GlassSurface(child: Text('Next')),
  ],
)
  ;

  Future<Object?> s82() async {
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

  Future<Object?> s83() async {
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

  Future<Object?> s84() async {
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

  Future<Object?> s85() async {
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

  Future<Object?> s86() async {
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

  Future<Object?> s87() async {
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

  Future<Object?> s88() async {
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

  Future<Object?> s89() async {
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

  Future<Object?> s90() async {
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

  Future<Object?> s91() async {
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

  Object? s92() => Row(
  mainAxisSize: MainAxisSize.min,
  spacing: 24,
  children: const [
    GlassSurface(child: Text('Back')),
    GlassSurface(draggable: true, child: Text('Play')),
    GlassSurface(child: Text('Next')),
  ],
)
  ;

  Object? s93() => GlassMerge(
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

  Object? s94() => GlassMerge(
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

  Object? s95() => GlassMerge(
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

  Object? s96() => GlassMerge(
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

  Object? s97() => GlassMerge(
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

  Object? s98() => GlassMerge(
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

  Object? s99() => GlassMerge(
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

  Object? s100() => GlassMerge(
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

  Object? s101() => GlassMerge(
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

  Object? s102() => GlassMerge(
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

  Object? s103() => GlassMerge(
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

  Object? s104() => GlassMerge(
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

  Object? s105() => GlassMerge(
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

  Object? s106() => GlassMerge(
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

  Object? s107() => GlassMerge(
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

  Object? s108() => GlassMerge(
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

  Object? s109() => GlassMerge(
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

  Object? s110() => GlassMerge(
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

  Object? s111() => GlassMerge(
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

  Object? s112() => GlassMerge(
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

  Object? s113() => GlassMerge(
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

  Object? s114() => GlassMerge(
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

  Object? s115() => GlassMerge(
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

  Object? s116() => GlassMerge(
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

  Object? s117() => GlassMerge(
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

  Object? s118() => GlassMerge(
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

  Object? s119() => GlassMerge(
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

  Object? s120() => GlassMerge(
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

  Object? s121() => GlassMerge(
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

  Object? s122() => GlassMerge(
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

  Object? s123() => GlassMerge(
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

  Object? s124() => GlassMerge(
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

  Object? s125() => GlassMerge(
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

  Object? s126() => GlassMerge(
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

  Future<Object?> s127() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 325, spin: 45);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Moving light')),
);
  }

  Future<Object?> s128() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 325);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Lit glass')),
);
  }

  Future<Object?> s129() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 90);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Lit glass')),
);
  }

  Future<Object?> s130() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 180);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Lit glass')),
);
  }

  Future<Object?> s131() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 325, spin: 45);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Lit glass')),
);
  }

  Future<Object?> s132() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 0);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Lit glass')),
);
  }

  Future<Object?> s133() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 360);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Lit glass')),
);
  }

  Future<Object?> s134() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 325, spin: 90);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Lit glass')),
);
  }

  Future<Object?> s135() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 360, spin: 90);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Lit glass')),
);
  }

  Object? s136() => GlassScene(
  background: Image.asset('assets/sea.webp', fit: BoxFit.cover),
  child: const Center(child: GlassSurface(child: Text('Hello'))),
)
  ;

  Object? s137() => GlassScene(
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

  Object? s138() => GlassScene(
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

  Object? s139() => GlassScene(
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

  Object? s140() => GlassScene(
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

  Object? s141() => GlassScene(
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

  Object? s142() => GlassScene(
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

  Object? s143() => GlassScene(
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

  Object? s144() => GlassScene(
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

  Object? s145() => GlassScene(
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

  Object? s146() => GlassScene(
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

  Object? s147() => GlassScene(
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

  Object? s148() => GlassNavigationBar(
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

  Object? s149() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
)
  ;

  Object? s150() => GlassNavigationBar(
  title: const Text('Library'),
)
  ;

  Object? s151() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
  borderRadius: 36,
)
  ;

  Object? s152() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
  height: 44,
  borderRadius: 14,
)
  ;

  Object? s153() => GlassNavigationBar(
  title: const Text('Library'),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
)
  ;

  Object? s154() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
)
  ;

  Object? s155() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
  height: 44,
)
  ;

  Object? s156() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
  height: 58,
)
  ;

  Object? s157() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
  height: 72,
)
  ;

  Object? s158() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
  borderRadius: 8,
)
  ;

  Object? s159() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
  height: 44,
  borderRadius: 8,
)
  ;

  Object? s160() => GlassNavigationBar(
  title: const Text('Library'),
  height: 72,
  borderRadius: 36,
)
  ;

  Object? s161() => CustomScrollView(
  slivers: [
    const SliverGlassNavigationBar(title: Text('Inbox')),
    SliverList.builder(
      itemBuilder: (context, i) => Text('Message $i'),
    ),
  ],
)
  ;

  Object? s162() => CustomScrollView(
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

  Object? s163() => CustomScrollView(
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

  Object? s164() => CustomScrollView(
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

  Object? s165() => CustomScrollView(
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

  Object? s166() => CustomScrollView(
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

  Object? s167() => CustomScrollView(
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

  Object? s168() => CustomScrollView(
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

  Object? s169() => CustomScrollView(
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

  Object? s170() => CustomScrollView(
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

  Object? s171() => CustomScrollView(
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

  Object? s172() => GlassTabBar(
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

  Object? s173() => GlassTabBar(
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

  Object? s174() => GlassTabBar(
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

  Object? s175() => GlassTabBar(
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

  Object? s176() => GlassTabBar(
  items: const [
      GlassTabItem(label: 'Listen', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Browse', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Radio', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Library', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Profile', icon: Icon(Icons.circle)),
    ],
  currentIndex: index,
  onTap: (i) => setState(() => index = i),
)
  ;

  Object? s177() => GlassTabBar(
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

  Object? s178() => GlassTabBar(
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

  Object? s179() => GlassTabBar(
  items: const [
      GlassTabItem(label: 'Listen', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Browse', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Radio', icon: Icon(Icons.circle)),
    ],
  currentIndex: index,
  onTap: (i) => setState(() => index = i),
)
  ;

  Object? s180() => GlassTabBar(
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

  Object? s181() => GlassTabBar(
  items: const [
      GlassTabItem(label: 'Listen', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Browse', icon: Icon(Icons.circle)),
    ],
  currentIndex: index,
  onTap: (i) => setState(() => index = i),
  minimized: true,
  searchIcon: const Icon(Icons.search),
  onSearchTap: openSearch,
  accessory: const Text('Slow Tide, Mira Vale'),
)
  ;

  Object? s182() => GlassToolbar(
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

  Object? s183() => GlassToolbar(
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

  Object? s184() => GlassToolbar(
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

  Object? s185() => GlassToolbar(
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

  Object? s186() => GlassToolbar(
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

  Object? s187() => GlassToolbar(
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

  Object? s188() => GlassToolbar(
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

  Object? s189() => GlassToolbar(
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

  Object? s190() => GlassToolbar(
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

  Object? s191() => GlassButtonGroup(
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

  Object? s192() => GlassButtonGroup(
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

  Object? s193() => GlassButtonGroup(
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

  Object? s194() => GlassButtonGroup(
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

  Object? s195() => GlassButtonGroup(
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

  Object? s196() => GlassButtonGroup(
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

  Object? s197() => GlassButtonGroup(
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

  Object? s198() => GlassButtonGroup(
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

  Object? s199() => GlassButtonGroup(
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

  Object? s200() => GlassSidebar(
  width: 220,
  collapsed: hidden,
  child: Column(children: rows),
)
  ;

  Object? s201() => GlassSidebar(
  width: 160,
  padding: const EdgeInsets.all(12),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s202() => GlassSidebar(
  width: 160,
  collapsed: true,
  padding: const EdgeInsets.all(12),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s203() => GlassSidebar(
  width: 130,
  padding: const EdgeInsets.all(6),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s204() => GlassSidebar(
  width: 130,
  padding: const EdgeInsets.all(12),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s205() => GlassSidebar(
  width: 165,
  padding: const EdgeInsets.all(12),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s206() => GlassSidebar(
  width: 200,
  padding: const EdgeInsets.all(12),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s207() => GlassSidebar(
  width: 160,
  padding: const EdgeInsets.all(6),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s208() => GlassSidebar(
  width: 160,
  padding: const EdgeInsets.all(13),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s209() => GlassSidebar(
  width: 160,
  padding: const EdgeInsets.all(20),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s210() => GlassSidebar(
  width: 160,
  padding: const EdgeInsets.all(12),
  borderRadius: 8,
  child: Column(children: rows),
)
  ;

  Object? s211() => GlassSidebar(
  width: 160,
  padding: const EdgeInsets.all(12),
  borderRadius: 36,
  child: Column(children: rows),
)
  ;

  Object? s212() => GlassSidebar(
  width: 130,
  collapsed: true,
  padding: const EdgeInsets.all(6),
  borderRadius: 8,
  child: Column(children: rows),
)
  ;

  Object? s213() => GlassSidebar(
  width: 200,
  padding: const EdgeInsets.all(20),
  borderRadius: 36,
  child: Column(children: rows),
)
  ;

  Object? s214() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarCollapsed: hidden,
)
  ;

  Object? s215() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 150,
  gap: 12,
  padding: const EdgeInsets.all(8),
)
  ;

  Object? s216() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 150,
  sidebarCollapsed: true,
  gap: 12,
  padding: const EdgeInsets.all(8),
)
  ;

  Object? s217() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 150,
  gap: 0,
  padding: const EdgeInsets.all(0),
)
  ;

  Object? s218() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 130,
  gap: 12,
  padding: const EdgeInsets.all(8),
)
  ;

  Object? s219() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 160,
  gap: 12,
  padding: const EdgeInsets.all(8),
)
  ;

  Object? s220() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 190,
  gap: 12,
  padding: const EdgeInsets.all(8),
)
  ;

  Object? s221() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 150,
  gap: 0,
  padding: const EdgeInsets.all(8),
)
  ;

  Object? s222() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 150,
  gap: 24,
  padding: const EdgeInsets.all(8),
)
  ;

  Object? s223() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 150,
  gap: 12,
  padding: const EdgeInsets.all(0),
)
  ;

  Object? s224() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 150,
  gap: 12,
  padding: const EdgeInsets.all(16),
)
  ;

  Object? s225() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 130,
  sidebarCollapsed: true,
  gap: 0,
  padding: const EdgeInsets.all(0),
)
  ;

  Object? s226() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 190,
  gap: 24,
  padding: const EdgeInsets.all(16),
)
  ;

  Object? s227() => GlassScrollEdge(
  top: 80,
  bottom: 96,
  child: ListView(children: rows),
)
  ;

  Object? s228() => GlassScrollEdge(
  top: 64,
  bottom: 64,
  child: ListView(children: rows),
)
  ;

  Object? s229() => GlassScrollEdge(
  top: 64,
  child: ListView(children: rows),
)
  ;

  Object? s230() => GlassScrollEdge(
  child: ListView(children: rows),
)
  ;

  Object? s231() => GlassScrollEdge(
  top: 64,
  bottom: 64,
  color: const Color(0xFF16161C),
  child: ListView(children: rows),
)
  ;

  Object? s232() => GlassScrollEdge(
  bottom: 64,
  child: ListView(children: rows),
)
  ;

  Object? s233() => GlassScrollEdge(
  top: 50,
  bottom: 64,
  child: ListView(children: rows),
)
  ;

  Object? s234() => GlassScrollEdge(
  top: 100,
  bottom: 64,
  child: ListView(children: rows),
)
  ;

  Object? s235() => GlassScrollEdge(
  top: 64,
  bottom: 50,
  child: ListView(children: rows),
)
  ;

  Object? s236() => GlassScrollEdge(
  top: 64,
  bottom: 100,
  child: ListView(children: rows),
)
  ;

  Object? s237() => GlassScrollEdge(
  color: const Color(0xFF16161C),
  child: ListView(children: rows),
)
  ;

  Object? s238() => GlassScrollEdge(
  top: 100,
  bottom: 100,
  child: ListView(children: rows),
)
  ;

  Object? s239() => GlassButton(
  onPressed: save,
  child: const Text('Save'),
)
  ;

  Object? s240() => GlassButton(
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s241() => GlassButton(
  variant: GlassButtonVariant.prominent,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s242() => GlassButton(
  variant: GlassButtonVariant.tinted,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.add), SizedBox(width: 8), Text('New note')],
  ),
)
  ;

  Object? s243() => GlassButton(
  variant: GlassButtonVariant.icon,
  semanticsLabel: 'Share',
  onPressed: save,
  child: const Icon(Icons.ios_share),
)
  ;

  Object? s244() => GlassButton(
  onPressed: null,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s245() => GlassButton(
  variant: GlassButtonVariant.tinted,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s246() => GlassButton(
  variant: GlassButtonVariant.icon,
  semanticsLabel: 'Play album',
  onPressed: save,
  child: const Icon(Icons.play_arrow),
)
  ;

  Object? s247() => GlassButton(
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.add), SizedBox(width: 8), Text('New note')],
  ),
)
  ;

  Object? s248() => GlassButton(
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.ios_share), SizedBox(width: 8), Text('Share')],
  ),
)
  ;

  Object? s249() => GlassButton(
  onPressed: save,
  child: const Text('Play album'),
)
  ;

  Object? s250() => GlassButton(
  borderRadius: 8,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s251() => GlassButton(
  borderRadius: 20,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s252() => GlassButton(
  variant: GlassButtonVariant.icon,
  semanticsLabel: 'Share',
  onPressed: null,
  child: const Icon(Icons.ios_share),
)
  ;

  Object? s253() => GlassChip(
  label: 'Music',
  selected: music,
  onPressed: () => setState(() => music = !music),
)
  ;

  Object? s254() => Wrap(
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

  Object? s255() => Wrap(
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

  Object? s256() => Wrap(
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

  Object? s257() => Wrap(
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

  Object? s258() => Wrap(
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

  Object? s259() => Wrap(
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

  Object? s260() => Wrap(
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

  Object? s261() => Wrap(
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

  Object? s262() => Wrap(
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

  Object? s263() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
)
  ;

  Object? s264() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(3),
  borderRadius: 22,
)
  ;

  Object? s265() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month'), 3: Text('Year')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(3),
  borderRadius: 22,
)
  ;

  Object? s266() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(3),
  borderRadius: 10,
)
  ;

  Object? s267() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: null,
  padding: const EdgeInsets.all(3),
  borderRadius: 22,
)
  ;

  Object? s268() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(3),
  borderRadius: 22,
)
  ;

  Object? s269() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(3),
  borderRadius: 6,
)
  ;

  Object? s270() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(3),
  borderRadius: 15,
)
  ;

  Object? s271() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(3),
  borderRadius: 24,
)
  ;

  Object? s272() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(2),
  borderRadius: 22,
)
  ;

  Object? s273() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(5),
  borderRadius: 22,
)
  ;

  Object? s274() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(8),
  borderRadius: 22,
)
  ;

  Object? s275() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(2),
  borderRadius: 6,
)
  ;

  Object? s276() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month'), 3: Text('Year')},
  groupValue: view,
  onValueChanged: null,
  padding: const EdgeInsets.all(8),
  borderRadius: 24,
)
  ;

  Object? s277() => GlassSlider(
  value: volume,
  onChanged: (v) => setState(() => volume = v),
  semanticsLabel: 'Volume',
)
  ;

  Object? s278() => GlassSlider(
  value: volume,
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s279() => GlassSlider(
  value: volume,
  divisions: 5,
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s280() => GlassSlider(
  value: volume,
  activeColor: const Color(0xFFFF9F0A),
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s281() => GlassSlider(
  value: volume,
  semanticsLabel: 'Volume',
  onChanged: null,
)
  ;

  Object? s282() => GlassSlider(
  value: volume,
  divisions: 10,
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s283() => GlassSlider(
  value: volume,
  activeColor: const Color(0xFFA550F0),
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s284() => GlassSlider(
  value: volume,
  activeColor: const Color(0xFF2BB856),
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s285() => GlassSlider(
  value: volume,
  activeColor: const Color(0xFFF5386F),
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s286() => GlassSlider(
  value: volume,
  divisions: 10,
  activeColor: const Color(0xFFF5386F),
  semanticsLabel: 'Volume',
  onChanged: null,
)
  ;

  Object? s287() => GlassSwitch(
  value: wifi,
  onChanged: (v) => setState(() => wifi = v),
  semanticsLabel: 'Wi-Fi',
)
  ;

  Object? s288() => GlassSwitch(
  value: wifi,
  onChanged: (v) => setState(() => wifi = v),
  activeColor: const Color(0xFFFF9F0A),
  semanticsLabel: 'Wi-Fi',
)
  ;

  Object? s289() => GlassSwitch(
  value: wifi,
  onChanged: null,
  semanticsLabel: 'Wi-Fi',
)
  ;

  Object? s290() => GlassSwitch(
  value: wifi,
  onChanged: (v) => setState(() => wifi = v),
  activeColor: const Color(0xFF007AFF),
  semanticsLabel: 'Wi-Fi',
)
  ;

  Object? s291() => GlassSwitch(
  value: wifi,
  onChanged: (v) => setState(() => wifi = v),
  activeColor: const Color(0xFFA550F0),
  semanticsLabel: 'Wi-Fi',
)
  ;

  Object? s292() => GlassSwitch(
  value: wifi,
  onChanged: (v) => setState(() => wifi = v),
  activeColor: const Color(0xFFF5386F),
  semanticsLabel: 'Wi-Fi',
)
  ;

  Object? s293() => GlassSwitch(
  value: wifi,
  onChanged: null,
  activeColor: const Color(0xFFF5386F),
  semanticsLabel: 'Wi-Fi',
)
  ;

  Object? s294() => GlassStepper(
  value: guests,
  max: 8,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)
  ;

  Object? s295() => GlassStepper(
  value: guests,
  min: 1,
  max: 8,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)
  ;

  Object? s296() => GlassStepper(
  value: guests,
  min: 2,
  max: 8,
  step: 2,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)
  ;

  Object? s297() => GlassStepper(
  value: guests,
  min: 1,
  max: 8,
  onChanged: null,
  semanticsLabel: 'Guests',
)
  ;

  Object? s298() => GlassStepper(
  value: guests,
  min: 3,
  max: 8,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)
  ;

  Object? s299() => GlassStepper(
  value: guests,
  min: 1,
  max: 4,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)
  ;

  Object? s300() => GlassStepper(
  value: guests,
  min: 1,
  max: 12,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)
  ;

  Object? s301() => GlassStepper(
  value: guests,
  min: 1,
  max: 8,
  step: 2,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)
  ;

  Object? s302() => GlassStepper(
  value: guests,
  max: 4,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)
  ;

  Object? s303() => GlassStepper(
  value: guests,
  min: 3,
  max: 12,
  step: 2,
  onChanged: null,
  semanticsLabel: 'Guests',
)
  ;

  Object? s304() => GlassPageControl(
  count: 5,
  currentIndex: page,
  onChanged: (i) => setState(() => page = i),
)
  ;

  Object? s305() => GlassPageControl(
  count: 4,
  currentIndex: page,
  onChanged: (i) => setState(() => page = i),
  semanticsLabel: 'Place',
)
  ;

  Object? s306() => GlassPageControl(
  count: 8,
  currentIndex: page,
  onChanged: (i) => setState(() => page = i),
  semanticsLabel: 'Place',
)
  ;

  Object? s307() => GlassPageControl(
  count: 4,
  currentIndex: page,
  semanticsLabel: 'Place',
)
  ;

  Object? s308() => GlassPageControl(
  count: 2,
  currentIndex: page,
  onChanged: (i) => setState(() => page = i),
  semanticsLabel: 'Place',
)
  ;

  Object? s309() => GlassPageControl(
  count: 8,
  currentIndex: page,
  semanticsLabel: 'Place',
)
  ;

  Object? s310() => const Column(
  children: [
    GlassProgress.linear(value: 0.65),
    GlassProgress.circular(), // unknown wait
  ],
)
  ;

  Object? s311() => GlassProgress.linear(
  value: 0.65,
  thickness: 8,
  semanticsLabel: 'Download',
)
  ;

  Object? s312() => GlassProgress.circular(
  value: 0.65,
  thickness: 8,
  size: 64,
  semanticsLabel: 'Download',
)
  ;

  Object? s313() => GlassProgress.circular(
  thickness: 8,
  size: 64,
  semanticsLabel: 'Download',
)
  ;

  Object? s314() => GlassProgress.linear(
  value: 1.00,
  thickness: 8,
  color: const Color(0xFF2BB856),
  semanticsLabel: 'Download',
)
  ;

  Object? s315() => GlassProgress.linear(
  value: 0.00,
  thickness: 8,
  semanticsLabel: 'Download',
)
  ;

  Object? s316() => GlassProgress.linear(
  value: 0.50,
  thickness: 8,
  semanticsLabel: 'Download',
)
  ;

  Object? s317() => GlassProgress.linear(
  value: 1.00,
  thickness: 8,
  semanticsLabel: 'Download',
)
  ;

  Object? s318() => GlassProgress.linear(
  thickness: 8,
  semanticsLabel: 'Download',
)
  ;

  Object? s319() => GlassProgress.linear(
  value: 0.65,
  thickness: 3,
  semanticsLabel: 'Download',
)
  ;

  Object? s320() => GlassProgress.linear(
  value: 0.65,
  thickness: 12,
  semanticsLabel: 'Download',
)
  ;

  Object? s321() => GlassProgress.linear(
  value: 0.65,
  thickness: 8,
  color: const Color(0xFF2BB856),
  semanticsLabel: 'Download',
)
  ;

  Object? s322() => GlassProgress.linear(
  value: 0.65,
  thickness: 8,
  color: const Color(0xFFFF9F0A),
  semanticsLabel: 'Download',
)
  ;

  Object? s323() => GlassProgress.linear(
  value: 0.65,
  thickness: 8,
  color: const Color(0xFFF5386F),
  semanticsLabel: 'Download',
)
  ;

  Object? s324() => GlassProgress.linear(
  thickness: 3,
  semanticsLabel: 'Download',
)
  ;

  Object? s325() => GlassProgress.circular(
  value: 1.00,
  thickness: 12,
  size: 80,
  color: const Color(0xFFF5386F),
  semanticsLabel: 'Download',
)
  ;

  Object? s326() => GlassBadge(
  count: 3,
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
  ;

  Object? s327() => GlassBadge(
  count: 128,
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
  ;

  Object? s328() => GlassBadge(
  label: 'NEW',
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
  ;

  Object? s329() => GlassBadge(
  semanticsLabel: 'New mail',
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
  ;

  Object? s330() => GlassBadge(
  count: 0,
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
  ;

  Object? s331() => GlassBadge(
  count: 70,
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
  ;

  Object? s332() => GlassBadge(
  count: 140,
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
  ;

  Object? s333() => GlassBadge(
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

  Object? s334() => GlassBadge(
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

  Object? s335() => GlassBadge(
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

  Object? s336() => GlassBadge(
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

  Object? s337() => GlassMenuButton(
  semanticsLabel: 'More actions',
  items: [
    GlassMenuItem(label: 'Copy', onSelected: copy),
    GlassMenuItem(label: 'Delete', destructive: true, onSelected: delete),
  ],
  child: const Icon(Icons.more_horiz),
)
  ;

  Object? s338() => GlassMenuButton(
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

  Object? s339() => GlassMenuButton(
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

  Object? s340() => GlassMenuButton(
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

  Object? s341() => GlassMenuButton(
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

  Object? s342() => GlassMenuButton(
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

  Object? s343() => GlassMenuButton(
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

  Object? s344() => GlassMenuButton(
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

  Object? s345() => GlassMenuButton(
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

  Object? s346() => GlassContextMenu(
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
  ],
)
  ;

  Object? s347() => GlassContextMenu(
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

  Object? s348() => GlassContextMenu(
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

  Object? s349() => GlassContextMenu(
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

  Object? s350() => GlassContextMenu(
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

  Object? s351() => GlassContextMenu(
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

  Object? s352() => GlassContextMenu(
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

  Object? s353() => GlassContextMenu(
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

  Object? s354() => GlassContextMenu(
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

  Object? s355() => GlassContextMenu(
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

  Object? s356() => GlassContextMenu(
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

  Object? s357() => GlassContextMenu(
  width: 180,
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

  Object? s358() => GlassContextMenu(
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

  Object? s359() => Builder(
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

  Future<void> s360() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 260,
  padding: const EdgeInsets.all(16),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s361() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 320,
  padding: const EdgeInsets.all(28),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s362() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 260,
  padding: const EdgeInsets.all(16),
  barrierDismissible: false,
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s363() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 220,
  padding: const EdgeInsets.all(16),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s364() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 280,
  padding: const EdgeInsets.all(16),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s365() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 340,
  padding: const EdgeInsets.all(16),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s366() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 260,
  padding: const EdgeInsets.all(8),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s367() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 260,
  padding: const EdgeInsets.all(18),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s368() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 260,
  padding: const EdgeInsets.all(28),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s369() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 220,
  padding: const EdgeInsets.all(8),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s370() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 340,
  padding: const EdgeInsets.all(28),
  barrierDismissible: false,
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s371() async {
showGlassSheet<void>(
  context: context,
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s372() async {
await showGlassSheet<void>(
  context: context,
  barrierColor: const Color(0x73000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s373() async {
await showGlassSheet<void>(
  context: context,
  desktopMaxWidth: 360,
  barrierColor: const Color(0x73000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s374() async {
await showGlassSheet<void>(
  context: context,
  barrierColor: const Color(0x00000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s375() async {
await showGlassSheet<void>(
  context: context,
  barrierDismissible: false,
  barrierColor: const Color(0x99000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s376() async {
await showGlassSheet<void>(
  context: context,
  desktopMaxWidth: 320,
  barrierColor: const Color(0x73000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s377() async {
await showGlassSheet<void>(
  context: context,
  desktopMaxWidth: 480,
  barrierColor: const Color(0x73000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s378() async {
await showGlassSheet<void>(
  context: context,
  desktopMaxWidth: 640,
  barrierColor: const Color(0x73000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s379() async {
await showGlassSheet<void>(
  context: context,
  barrierColor: const Color(0x59000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s380() async {
await showGlassSheet<void>(
  context: context,
  barrierColor: const Color(0xB3000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s381() async {
await showGlassSheet<void>(
  context: context,
  barrierDismissible: false,
  barrierColor: const Color(0x73000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s382() async {
await showGlassSheet<void>(
  context: context,
  desktopMaxWidth: 320,
  barrierColor: const Color(0x00000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s383() async {
await showGlassSheet<void>(
  context: context,
  desktopMaxWidth: 640,
  barrierDismissible: false,
  barrierColor: const Color(0xB3000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s384() async {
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

  Future<void> s385() async {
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

  Future<void> s386() async {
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

  Future<void> s387() async {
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

  Future<void> s388() async {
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

  Future<void> s389() async {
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

  Future<void> s390() async {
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

  Future<void> s391() async {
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

  Future<void> s392() async {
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

  Future<void> s393() async {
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

  Future<void> s394() async {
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

  Future<void> s395() async {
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

  Future<void> s396() async {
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

  Future<void> s397() async {
showGlassToast(
  context: context,
  message: 'Moved to Archive',
  icon: const Icon(Icons.archive_outlined),
  actionLabel: 'Undo',
  onAction: undo,
);
  }

  Future<void> s398() async {
showGlassToast(
  context: context,
  message: 'Saved to Photos',
  icon: const Icon(Icons.archive_outlined),
);
  }

  Future<void> s399() async {
showGlassToast(
  context: context,
  message: 'Moved to Archive',
);
  }

  Future<void> s400() async {
showGlassToast(
  context: context,
  message: 'Moved to Archive',
  icon: const Icon(Icons.archive_outlined),
  actionLabel: 'Undo',
  onAction: undo,
  duration: const Duration(seconds: 8),
);
  }

  Future<void> s401() async {
showGlassToast(
  context: context,
  message: 'Saved to Photos',
  icon: const Icon(Icons.archive_outlined),
  actionLabel: 'Undo',
  onAction: undo,
);
  }

  Future<void> s402() async {
showGlassToast(
  context: context,
  message: 'Message sent',
  icon: const Icon(Icons.archive_outlined),
  actionLabel: 'Undo',
  onAction: undo,
);
  }

  Future<void> s403() async {
showGlassToast(
  context: context,
  message: 'Moved to Archive',
  actionLabel: 'Undo',
  onAction: undo,
);
  }

  Future<void> s404() async {
showGlassToast(
  context: context,
  message: 'Moved to Archive',
  icon: const Icon(Icons.archive_outlined),
);
  }

  Future<void> s405() async {
showGlassToast(
  context: context,
  message: 'Moved to Archive',
  icon: const Icon(Icons.archive_outlined),
  actionLabel: 'Undo',
  onAction: undo,
  duration: const Duration(seconds: 1),
);
  }

  Future<void> s406() async {
showGlassToast(
  context: context,
  message: 'Message sent',
  duration: const Duration(seconds: 8),
);
  }

  Object? s407() => GlassSearchBar(
  placeholder: 'Search songs',
  onChanged: (query) => setState(() => this.query = query),
)
  ;

  Object? s408() => GlassSearchBar(
  placeholder: 'Search places',
  onChanged: (query) => setState(() => this.query = query),
)
  ;

  Object? s409() => GlassSearchBar(
  placeholder: 'Search songs',
  onSubmitted: (query) => setState(() => this.query = query),
)
  ;

  Object? s410() => GlassSearchBar(
  placeholder: 'Search settings',
  onChanged: (query) => setState(() => this.query = query),
)
  ;

  Object? s411() => GlassSearchBar(
  placeholder: 'Search songs',
  onChanged: (query) => setState(() => this.query = query),
  autofocus: true,
)
  ;

  Object? s412() => GlassSearchBar(
  placeholder: 'Search settings',
  onSubmitted: (query) => setState(() => this.query = query),
)
  ;

  Object? s413() => GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
  errorText: valid ? null : 'Enter an email address.',
)
  ;

  Object? s414() => GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
  prefix: const Icon(Icons.mail_outline),
)
  ;

  Object? s415() => GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
  prefix: const Icon(Icons.mail_outline),
  errorText: 'Enter an email address.',
)
  ;

  Object? s416() => GlassTextField(
  placeholder: 'Note',
  keyboardType: TextInputType.multiline,
  prefix: const Icon(Icons.notes),
  maxLines: 3,
)
  ;

  Object? s417() => GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
  prefix: const Icon(Icons.mail_outline),
  enabled: false,
)
  ;

  Object? s418() => GlassTextField(
  placeholder: 'Name',
  keyboardType: TextInputType.name,
  prefix: const Icon(Icons.person_outline),
)
  ;

  Object? s419() => GlassTextField(
  placeholder: 'Note',
  keyboardType: TextInputType.multiline,
  prefix: const Icon(Icons.notes),
)
  ;

  Object? s420() => GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
)
  ;

  Object? s421() => GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
  prefix: const Icon(Icons.mail_outline),
  obscureText: true,
)
  ;

  Object? s422() => GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
  prefix: const Icon(Icons.mail_outline),
  maxLines: 3,
)
  ;

  Object? s423() => GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
  prefix: const Icon(Icons.mail_outline),
  errorText: 'Enter an email address.',
  obscureText: true,
)
  ;

  Object? s424() => GlassTextField(
  placeholder: 'Note',
  keyboardType: TextInputType.multiline,
  enabled: false,
  maxLines: 3,
)
  ;

  Object? s425() => GlassCard(
  onPressed: openAlbum,
  child: const Text('Sunset'),
)
  ;

  Object? s426() => GlassCard(
  padding: const EdgeInsets.all(16),
  borderRadius: 28,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s427() => GlassCard(
  padding: const EdgeInsets.all(8),
  borderRadius: 16,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s428() => GlassCard(
  padding: const EdgeInsets.all(16),
  borderRadius: 28,
  child: const Text('Slow Harbour'),
)
  ;

  Object? s429() => GlassCard(
  padding: const EdgeInsets.all(8),
  borderRadius: 28,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s430() => GlassCard(
  padding: const EdgeInsets.all(18),
  borderRadius: 28,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s431() => GlassCard(
  padding: const EdgeInsets.all(28),
  borderRadius: 28,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s432() => GlassCard(
  padding: const EdgeInsets.all(16),
  borderRadius: 8,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s433() => GlassCard(
  padding: const EdgeInsets.all(16),
  borderRadius: 24,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s434() => GlassCard(
  padding: const EdgeInsets.all(16),
  borderRadius: 40,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s435() => GlassCard(
  padding: const EdgeInsets.all(8),
  borderRadius: 8,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s436() => GlassCard(
  padding: const EdgeInsets.all(28),
  borderRadius: 40,
  child: const Text('Slow Harbour'),
)
  ;

  Object? s437() => GlassListSection(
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

  Object? s438() => GlassListSection(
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

  Object? s439() => GlassListSection(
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

  Object? s440() => GlassListSection(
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

  Object? s441() => GlassListSection(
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

  Object? s442() => GlassListSection(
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

  Object? s443() => GlassListSection(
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

  Object? s444() => GlassListSection(
  children: [
    GlassListTile(
      title: 'Bluetooth',
      trailing: const Text('On'),
      onTap: openBluetooth,
    ),
  ],
)
  ;
}

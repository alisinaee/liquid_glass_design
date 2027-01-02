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

  Object? s15() => GlassCard(
  tilt: GlassTilt.card,
  child: const GlassDepth(z: 32, child: Text('Aurora')),
)
  ;

  Object? s16() => GlassCard(
  tilt: GlassTilt.subtle,
  child: const GlassDepth(z: 32, child: Text('Aurora')),
)
  ;

  Object? s17() => GlassCard(
  tilt: const GlassTilt(
      maxAngle: 0.262,
      glare: 0.60,
      lift: 0.060,
      dampingRatio: 0.48,
    ),
  child: const GlassDepth(z: 32, child: Text('Aurora')),
)
  ;

  Object? s18() => GlassCard(
  child: const Text('Aurora'),
)
  ;

  Object? s19() => GlassCard(
  tilt: const GlassTilt(
      maxAngle: 0.000,
      glare: 0.50,
      lift: 0.035,
      dampingRatio: 0.55,
    ),
  child: const GlassDepth(z: 32, child: Text('Aurora')),
)
  ;

  Object? s20() => GlassCard(
  tilt: const GlassTilt(
      maxAngle: 0.175,
      glare: 0.50,
      lift: 0.035,
      dampingRatio: 0.55,
    ),
  child: const GlassDepth(z: 32, child: Text('Aurora')),
)
  ;

  Object? s21() => GlassCard(
  tilt: const GlassTilt(
      maxAngle: 0.349,
      glare: 0.50,
      lift: 0.035,
      dampingRatio: 0.55,
    ),
  child: const GlassDepth(z: 32, child: Text('Aurora')),
)
  ;

  Object? s22() => GlassCard(
  tilt: const GlassTilt(
      maxAngle: 0.209,
      glare: 0.00,
      lift: 0.035,
      dampingRatio: 0.55,
    ),
  child: const GlassDepth(z: 32, child: Text('Aurora')),
)
  ;

  Object? s23() => GlassCard(
  tilt: const GlassTilt(
      maxAngle: 0.209,
      glare: 1.00,
      lift: 0.035,
      dampingRatio: 0.55,
    ),
  child: const GlassDepth(z: 32, child: Text('Aurora')),
)
  ;

  Object? s24() => GlassCard(
  tilt: const GlassTilt(
      maxAngle: 0.209,
      glare: 0.50,
      lift: 0.000,
      dampingRatio: 0.55,
    ),
  child: const GlassDepth(z: 32, child: Text('Aurora')),
)
  ;

  Object? s25() => GlassCard(
  tilt: const GlassTilt(
      maxAngle: 0.209,
      glare: 0.50,
      lift: 0.040,
      dampingRatio: 0.55,
    ),
  child: const GlassDepth(z: 32, child: Text('Aurora')),
)
  ;

  Object? s26() => GlassCard(
  tilt: const GlassTilt(
      maxAngle: 0.209,
      glare: 0.50,
      lift: 0.080,
      dampingRatio: 0.55,
    ),
  child: const GlassDepth(z: 32, child: Text('Aurora')),
)
  ;

  Object? s27() => GlassCard(
  tilt: const GlassTilt(
      maxAngle: 0.209,
      glare: 0.50,
      lift: 0.035,
      dampingRatio: 0.30,
    ),
  child: const GlassDepth(z: 32, child: Text('Aurora')),
)
  ;

  Object? s28() => GlassCard(
  tilt: const GlassTilt(
      maxAngle: 0.209,
      glare: 0.50,
      lift: 0.035,
      dampingRatio: 0.65,
    ),
  child: const GlassDepth(z: 32, child: Text('Aurora')),
)
  ;

  Object? s29() => GlassCard(
  tilt: const GlassTilt(
      maxAngle: 0.209,
      glare: 0.50,
      lift: 0.035,
      dampingRatio: 1.00,
    ),
  child: const GlassDepth(z: 32, child: Text('Aurora')),
)
  ;

  Object? s30() => GlassCard(
  tilt: GlassTilt.card,
  child: const Text('Aurora'),
)
  ;

  Object? s31() => GlassCard(
  tilt: GlassTilt.card,
  child: const GlassDepth(z: 24, child: Text('Aurora')),
)
  ;

  Object? s32() => GlassCard(
  tilt: GlassTilt.card,
  child: const GlassDepth(z: 48, child: Text('Aurora')),
)
  ;

  Object? s33() => GlassCard(
  tilt: const GlassTilt(
      maxAngle: 0.000,
      glare: 0.00,
      lift: 0.000,
      dampingRatio: 0.30,
    ),
  child: const Text('Aurora'),
)
  ;

  Object? s34() => GlassGlowScope(
  child: Column(
    children: [
      NeonText('Open late', style: const TextStyle(fontSize: 40)),
      NeonIcon(Icons.favorite, semanticLabel: 'Heart'),
      const GlassCard(child: Text('Lit by neon')),
    ],
  ),
)
  ;

  Object? s35() => GlassGlowScope(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      NeonIcon(
        Icons.favorite,
      ),
      const SizedBox(height: 16),
      const GlassCard(child: Text('Lit by neon')),
    ],
  ),
)
  ;

  Object? s36() => GlassGlowScope(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      NeonText(
        'Open',
        color: const Color(0xFF00E5FF),
      ),
      const SizedBox(height: 16),
      const GlassCard(child: Text('Lit by neon')),
    ],
  ),
)
  ;

  Object? s37() => GlassGlowScope(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      NeonPath(
        size: const Size(160, 24),
        path: (size) => Path()
            ..moveTo(0, size.height / 2)
            ..lineTo(size.width, size.height / 2),
        color: const Color(0xFFFFB020),
      ),
      const SizedBox(height: 16),
      const GlassCard(child: Text('Lit by neon')),
    ],
  ),
)
  ;

  Object? s38() => GlassGlowScope(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassGlow(
        color: const Color(0xFF30D158),
        child: const SizedBox.square(dimension: 24),
      ),
      const SizedBox(height: 16),
      const GlassCard(child: Text('Lit by neon')),
    ],
  ),
)
  ;

  Object? s39() => GlassGlowScope(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      NeonIcon(
        Icons.favorite,
        on: false,
      ),
      const SizedBox(height: 16),
      const GlassCard(child: Text('Lit by neon')),
    ],
  ),
)
  ;

  Object? s40() => GlassGlowScope(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      NeonText(
        'Open',
      ),
      const SizedBox(height: 16),
      const GlassCard(child: Text('Lit by neon')),
    ],
  ),
)
  ;

  Object? s41() => GlassGlowScope(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      NeonPath(
        size: const Size(160, 24),
        path: (size) => Path()
            ..moveTo(0, size.height / 2)
            ..lineTo(size.width, size.height / 2),
      ),
      const SizedBox(height: 16),
      const GlassCard(child: Text('Lit by neon')),
    ],
  ),
)
  ;

  Object? s42() => GlassGlowScope(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassGlow(
        color: const Color(0xFFFF2D95),
        child: const SizedBox.square(dimension: 24),
      ),
      const SizedBox(height: 16),
      const GlassCard(child: Text('Lit by neon')),
    ],
  ),
)
  ;

  Object? s43() => GlassGlowScope(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      NeonIcon(
        Icons.favorite,
        color: const Color(0xFF00E5FF),
      ),
      const SizedBox(height: 16),
      const GlassCard(child: Text('Lit by neon')),
    ],
  ),
)
  ;

  Object? s44() => GlassGlowScope(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      NeonIcon(
        Icons.favorite,
        color: const Color(0xFFFFB020),
      ),
      const SizedBox(height: 16),
      const GlassCard(child: Text('Lit by neon')),
    ],
  ),
)
  ;

  Object? s45() => GlassGlowScope(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      NeonIcon(
        Icons.favorite,
        color: const Color(0xFF30D158),
      ),
      const SizedBox(height: 16),
      const GlassCard(child: Text('Lit by neon')),
    ],
  ),
)
  ;

  Object? s46() => GlassGlowScope(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      NeonIcon(
        Icons.favorite,
        intensity: 0.20,
      ),
      const SizedBox(height: 16),
      const GlassCard(child: Text('Lit by neon')),
    ],
  ),
)
  ;

  Object? s47() => GlassGlowScope(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      NeonIcon(
        Icons.favorite,
        intensity: 0.60,
      ),
      const SizedBox(height: 16),
      const GlassCard(child: Text('Lit by neon')),
    ],
  ),
)
  ;

  Object? s48() => GlassGlowScope(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      NeonIcon(
        Icons.favorite,
        reach: 60,
      ),
      const SizedBox(height: 16),
      const GlassCard(child: Text('Lit by neon')),
    ],
  ),
)
  ;

  Object? s49() => GlassGlowScope(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      NeonIcon(
        Icons.favorite,
        reach: 180,
      ),
      const SizedBox(height: 16),
      const GlassCard(child: Text('Lit by neon')),
    ],
  ),
)
  ;

  Object? s50() => GlassGlowScope(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      NeonIcon(
        Icons.favorite,
        reach: 300,
      ),
      const SizedBox(height: 16),
      const GlassCard(child: Text('Lit by neon')),
    ],
  ),
)
  ;

  Object? s51() => GlassGlowScope(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      NeonText(
        'Open',
        intensity: 0.20,
        reach: 60,
      ),
      const SizedBox(height: 16),
      const GlassCard(child: Text('Lit by neon')),
    ],
  ),
)
  ;

  Object? s52() => GlassGlowScope(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassGlow(
        color: const Color(0xFF30D158),
        intensity: 0,
        radius: 300,
        child: const SizedBox.square(dimension: 24),
      ),
      const SizedBox(height: 16),
      const GlassCard(child: Text('Lit by neon')),
    ],
  ),
)
  ;

  Object? s53() => const Text('Liquid Glass').glassEffect(
  glass: Glass.regular.tint(const Color(0x660A84FF)).interactive(),
  shape: const GlassShape.roundedRectangle(20),
  padding: const EdgeInsets.all(16),
)
  ;

  Object? s54() => const Text('Liquid Glass').glassEffect(
  glass: Glass.regular.interactive(),
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s55() => const Text('Liquid Glass').glassEffect(
  glass: Glass.regular.tint(const Color(0x8C0A84FF)).interactive(),
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s56() => const Icon(Icons.play_arrow).glassEffect(
  glass: Glass.regular.tint(const Color(0x8CBF5AF2)).interactive(),
  shape: const GlassShape.circle(),
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s57() => const Text('Liquid Glass').glassEffect(
  glass: Glass.clear.interactive(),
  shape: const GlassShape.roundedRectangle(22),
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s58() => const Text('Liquid Glass').glassEffect(
  glass: Glass.clear.interactive(),
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s59() => const Text('Liquid Glass').glassEffect(
  glass: Glass.identity.interactive(),
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s60() => const Icon(Icons.play_arrow).glassEffect(
  glass: Glass.regular.interactive(),
  shape: const GlassShape.circle(),
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s61() => const Text('Liquid Glass').glassEffect(
  glass: Glass.regular.interactive(),
  shape: const GlassShape.roundedRectangle(22),
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s62() => const Text('Liquid Glass').glassEffect(
  glass: Glass.regular.tint(const Color(0x8CBF5AF2)).interactive(),
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s63() => const Text('Liquid Glass').glassEffect(
  glass: Glass.regular.tint(const Color(0x8C30D158)).interactive(),
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s64() => const Text('Liquid Glass').glassEffect(
  glass: Glass.regular.tint(const Color(0x8CFF9F0A)).interactive(),
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s65() => const Text('Liquid Glass').glassEffect(
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s66() => const Text('Liquid Glass').glassEffect(
  glass: Glass.identity.tint(const Color(0x8CFF9F0A)),
  shape: const GlassShape.roundedRectangle(40),
  padding: const EdgeInsets.all(20),
)
  ;

  Object? s67() => GlassSurface(
  spec: GlassOpticalSpec.iosClear, // or iosRegular, frosted, droplet
  child: const SizedBox(width: 132, height: 72),
)
  ;

  Object? s68() => GlassSurface(
  spec: GlassOpticalSpec.iosRegular,
  borderRadius: 44,
  draggable: true,
  child: const Text('Regular'),
)
  ;

  Object? s69() => GlassSurface(
  spec: GlassOpticalSpec.iosClear,
  borderRadius: 44,
  draggable: true,
  child: const Text('Clear'),
)
  ;

  Object? s70() => GlassSurface(
  spec: GlassOpticalSpec.frosted,
  borderRadius: 44,
  draggable: true,
  child: const Text('Frosted'),
)
  ;

  Object? s71() => GlassSurface(
  spec: GlassOpticalSpec.droplet,
  borderRadius: 72,
  draggable: true,
  child: const Text('Droplet'),
)
  ;

  Object? s72() => GlassSurface(
  spec: GlassOpticalSpec.droplet,
  borderRadius: 44,
  draggable: true,
  child: const Text('Droplet'),
)
  ;

  Object? s73() => GlassSurface(
  spec: GlassOpticalSpec.iosRegular.copyWith(tint: -0.80),
  borderRadius: 44,
  draggable: true,
  child: const Text('Regular'),
)
  ;

  Object? s74() => GlassSurface(
  spec: GlassOpticalSpec.iosRegular.copyWith(tint: 0.80),
  borderRadius: 44,
  draggable: true,
  child: const Text('Regular'),
)
  ;

  Object? s75() => GlassSurface(
  spec: GlassOpticalSpec.iosRegular,
  borderRadius: 8,
  draggable: true,
  child: const Text('Regular'),
)
  ;

  Object? s76() => GlassSurface(
  spec: GlassOpticalSpec.iosRegular,
  borderRadius: 40,
  draggable: true,
  child: const Text('Regular'),
)
  ;

  Object? s77() => GlassSurface(
  spec: GlassOpticalSpec.iosRegular,
  borderRadius: 72,
  draggable: true,
  child: const Text('Regular'),
)
  ;

  Object? s78() => GlassSurface(
  spec: GlassOpticalSpec.iosRegular,
  borderRadius: 44,
  child: const Text('Regular'),
)
  ;

  Object? s79() => GlassSurface(
  spec: GlassOpticalSpec.iosRegular.copyWith(tint: -0.80),
  borderRadius: 8,
  draggable: true,
  child: const Text('Regular'),
)
  ;

  Object? s80() => GlassSurface(
  spec: GlassOpticalSpec.droplet.copyWith(tint: 0.80),
  borderRadius: 72,
  child: const Text('Droplet'),
)
  ;

  Object? s81() => GlassSurface(
  tint: const Color(0xFF007AFF).withValues(alpha: 0.75),
  child: const Text('Blue'),
)
  ;

  Object? s82() => GlassSurface(
  tint: const Color(0xFF0066D6).withValues(alpha: 0.75),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s83() => GlassSurface(
  tint: const Color(0xFFB51E50).withValues(alpha: 0.55),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s84() => GlassSurface(
  tint: const Color(0xFF17803D).withValues(alpha: 1.00),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s85() => GlassSurface(
  tint: const Color(0xFF6B30B0).withValues(alpha: 0.75),
  borderRadius: 60,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s86() => GlassSurface(
  tint: const Color(0xFF17803D).withValues(alpha: 0.75),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s87() => GlassSurface(
  tint: const Color(0xFFB94311).withValues(alpha: 0.75),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s88() => GlassSurface(
  tint: const Color(0xFFB51E50).withValues(alpha: 0.75),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s89() => GlassSurface(
  tint: const Color(0xFF6B30B0).withValues(alpha: 0.75),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s90() => GlassSurface(
  tint: const Color(0xFF0066D6).withValues(alpha: 0.50),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s91() => GlassSurface(
  tint: const Color(0xFF0066D6).withValues(alpha: 1.00),
  borderRadius: 40,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s92() => GlassSurface(
  tint: const Color(0xFF0066D6).withValues(alpha: 0.75),
  borderRadius: 12,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s93() => GlassSurface(
  tint: const Color(0xFF0066D6).withValues(alpha: 0.75),
  borderRadius: 36,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s94() => GlassSurface(
  tint: const Color(0xFF0066D6).withValues(alpha: 0.75),
  borderRadius: 60,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s95() => GlassSurface(
  tint: const Color(0xFF0066D6).withValues(alpha: 0.75),
  borderRadius: 40,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s96() => GlassSurface(
  tint: const Color(0xFF0066D6).withValues(alpha: 0.50),
  borderRadius: 12,
  draggable: true,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s97() => GlassSurface(
  tint: const Color(0xFF6B30B0).withValues(alpha: 1.00),
  borderRadius: 60,
  child: const Text('Focus until 18:00'),
)
  ;

  Object? s98() => Container(
  decoration: const ShapeDecoration(
    color: Color(0x14FFFFFF),
    shape: SuperellipseBorder(radius: 36),
  ),
)
  ;

  Object? s99() => Container(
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

  Object? s100() => Container(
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

  Object? s101() => Container(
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

  Object? s102() => Container(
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

  Object? s103() => Container(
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

  Object? s104() => Container(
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

  Object? s105() => Container(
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

  Object? s106() => Container(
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

  Object? s107() => Container(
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

  Object? s108() => Container(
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

  Object? s109() => Container(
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

  Object? s110() => Container(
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

  Object? s111() => Container(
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

  Object? s112() => Container(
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

  Object? s113() => Container(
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

  Object? s114() => Container(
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

  Object? s115() => const GlassSurface(
  borderRadius: 44,
  child: SizedBox(
    width: 240,
    height: 160,
    child: GlassConcentricRectangle(inset: 10, color: Color(0x330A84FF)),
  ),
)
  ;

  Object? s116() => const GlassSurface(
  borderRadius: 44,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 12,
      minimum: 6,
      color: Color(0x1CFFFFFF),
      child: GlassConcentricRectangle(
        inset: 12,
        minimum: 6,
        color: Color(0x1CFFFFFF),
      ),
    ),
  ),
)
  ;

  Object? s117() => const GlassSurface(
  borderRadius: 64,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 12,
      minimum: 6,
      color: Color(0x1CFFFFFF),
      child: GlassConcentricRectangle(
        inset: 12,
        minimum: 6,
        color: Color(0x1CFFFFFF),
        child: GlassConcentricRectangle(
          inset: 12,
          minimum: 6,
          color: Color(0x1CFFFFFF),
        ),
      ),
    ),
  ),
)
  ;

  Object? s118() => const GlassSurface(
  borderRadius: 28,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 5,
      minimum: 6,
      color: Color(0x1CFFFFFF),
      child: GlassConcentricRectangle(
        inset: 5,
        minimum: 6,
        color: Color(0x1CFFFFFF),
      ),
    ),
  ),
)
  ;

  Object? s119() => const GlassSurface(
  borderRadius: 44,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 16,
      minimum: 6,
      color: Color(0x1CFFFFFF),
    ),
  ),
)
  ;

  Object? s120() => const GlassSurface(
  borderRadius: 16,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 12,
      minimum: 6,
      color: Color(0x1CFFFFFF),
      child: GlassConcentricRectangle(
        inset: 12,
        minimum: 6,
        color: Color(0x1CFFFFFF),
      ),
    ),
  ),
)
  ;

  Object? s121() => const GlassSurface(
  borderRadius: 40,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 12,
      minimum: 6,
      color: Color(0x1CFFFFFF),
      child: GlassConcentricRectangle(
        inset: 12,
        minimum: 6,
        color: Color(0x1CFFFFFF),
      ),
    ),
  ),
)
  ;

  Object? s122() => const GlassSurface(
  borderRadius: 64,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 12,
      minimum: 6,
      color: Color(0x1CFFFFFF),
      child: GlassConcentricRectangle(
        inset: 12,
        minimum: 6,
        color: Color(0x1CFFFFFF),
      ),
    ),
  ),
)
  ;

  Object? s123() => const GlassSurface(
  borderRadius: 44,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 4,
      minimum: 6,
      color: Color(0x1CFFFFFF),
      child: GlassConcentricRectangle(
        inset: 4,
        minimum: 6,
        color: Color(0x1CFFFFFF),
      ),
    ),
  ),
)
  ;

  Object? s124() => const GlassSurface(
  borderRadius: 44,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 14,
      minimum: 6,
      color: Color(0x1CFFFFFF),
      child: GlassConcentricRectangle(
        inset: 14,
        minimum: 6,
        color: Color(0x1CFFFFFF),
      ),
    ),
  ),
)
  ;

  Object? s125() => const GlassSurface(
  borderRadius: 44,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 24,
      minimum: 6,
      color: Color(0x1CFFFFFF),
      child: GlassConcentricRectangle(
        inset: 24,
        minimum: 6,
        color: Color(0x1CFFFFFF),
      ),
    ),
  ),
)
  ;

  Object? s126() => const GlassSurface(
  borderRadius: 44,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 12,
      color: Color(0x1CFFFFFF),
      child: GlassConcentricRectangle(
        inset: 12,
        color: Color(0x1CFFFFFF),
      ),
    ),
  ),
)
  ;

  Object? s127() => const GlassSurface(
  borderRadius: 44,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 12,
      minimum: 10,
      color: Color(0x1CFFFFFF),
      child: GlassConcentricRectangle(
        inset: 12,
        minimum: 10,
        color: Color(0x1CFFFFFF),
      ),
    ),
  ),
)
  ;

  Object? s128() => const GlassSurface(
  borderRadius: 44,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 12,
      minimum: 20,
      color: Color(0x1CFFFFFF),
      child: GlassConcentricRectangle(
        inset: 12,
        minimum: 20,
        color: Color(0x1CFFFFFF),
      ),
    ),
  ),
)
  ;

  Object? s129() => const GlassSurface(
  borderRadius: 44,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 12,
      minimum: 6,
      color: Color(0x1CFFFFFF),
    ),
  ),
)
  ;

  Object? s130() => const GlassSurface(
  borderRadius: 44,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 12,
      minimum: 6,
      color: Color(0x1CFFFFFF),
      child: GlassConcentricRectangle(
        inset: 12,
        minimum: 6,
        color: Color(0x1CFFFFFF),
        child: GlassConcentricRectangle(
          inset: 12,
          minimum: 6,
          color: Color(0x1CFFFFFF),
        ),
      ),
    ),
  ),
)
  ;

  Object? s131() => const GlassSurface(
  borderRadius: 16,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 4,
      color: Color(0x1CFFFFFF),
    ),
  ),
)
  ;

  Object? s132() => const GlassSurface(
  borderRadius: 64,
  child: SizedBox(
    width: 250,
    height: 170,
    child: GlassConcentricRectangle(
      inset: 24,
      minimum: 20,
      color: Color(0x1CFFFFFF),
      child: GlassConcentricRectangle(
        inset: 24,
        minimum: 20,
        color: Color(0x1CFFFFFF),
        child: GlassConcentricRectangle(
          inset: 24,
          minimum: 20,
          color: Color(0x1CFFFFFF),
        ),
      ),
    ),
  ),
)
  ;

  Future<void> s133() async {
// Glass that can be pulled:
GlassSurface(draggable: true, stretch: 1.6, child: const Text('Pull me'));

// A spring for your own motion:
controller.animateWith(
  GlassSpring(start: controller.value, end: 1, dampingRatio: 0.8),
);
  }

  Future<void> s134() async {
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

  Future<void> s135() async {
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

  Future<void> s136() async {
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

  Future<void> s137() async {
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

  Future<void> s138() async {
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

  Future<void> s139() async {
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

  Future<void> s140() async {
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

  Future<void> s141() async {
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

  Future<void> s142() async {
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

  Future<void> s143() async {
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

  Future<void> s144() async {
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

  Future<void> s145() async {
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

  Future<void> s146() async {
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

  Future<void> s147() async {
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

  Future<void> s148() async {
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

  Object? s149() => GlassLayerGroup(
  child: Row(
    children: const [
      GlassSurface(child: Text('One')),
      SizedBox(width: 10),
      GlassSurface(child: Text('Two')),
    ],
  ),
)
  ;

  Future<Object?> s150() async {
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

  Object? s151() => Row(
  mainAxisSize: MainAxisSize.min,
  spacing: 10,
  children: const [
    GlassSurface(child: Text('Back')),
    GlassSurface(draggable: true, child: Text('Play')),
    GlassSurface(child: Text('Next')),
  ],
)
  ;

  Future<Object?> s152() async {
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

  Future<Object?> s153() async {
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

  Future<Object?> s154() async {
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

  Future<Object?> s155() async {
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

  Future<Object?> s156() async {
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

  Future<Object?> s157() async {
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

  Future<Object?> s158() async {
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

  Future<Object?> s159() async {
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

  Future<Object?> s160() async {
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

  Future<Object?> s161() async {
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

  Object? s162() => Row(
  mainAxisSize: MainAxisSize.min,
  spacing: 24,
  children: const [
    GlassSurface(child: Text('Back')),
    GlassSurface(draggable: true, child: Text('Play')),
    GlassSurface(child: Text('Next')),
  ],
)
  ;

  Object? s163() => GlassMerge(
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

  Object? s164() => GlassMerge(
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

  Object? s165() => GlassMerge(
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

  Object? s166() => GlassMerge(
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

  Object? s167() => GlassMerge(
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

  Object? s168() => GlassMerge(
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

  Object? s169() => GlassMerge(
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

  Object? s170() => GlassMerge(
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

  Object? s171() => GlassMerge(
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

  Object? s172() => GlassMerge(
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

  Object? s173() => GlassMerge(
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

  Object? s174() => GlassMerge(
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

  Object? s175() => GlassMerge(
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

  Object? s176() => GlassMerge(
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

  Object? s177() => GlassMerge(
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

  Object? s178() => GlassMerge(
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

  Object? s179() => GlassMerge(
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

  Object? s180() => GlassMerge(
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

  Object? s181() => GlassMerge(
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

  Object? s182() => GlassMerge(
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

  Object? s183() => GlassMerge(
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

  Object? s184() => GlassMerge(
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

  Object? s185() => GlassMerge(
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

  Object? s186() => GlassMerge(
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

  Object? s187() => GlassMerge(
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

  Object? s188() => GlassMerge(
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

  Object? s189() => GlassMerge(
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

  Object? s190() => GlassMerge(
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

  Object? s191() => GlassMerge(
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

  Object? s192() => GlassMerge(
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

  Object? s193() => GlassMerge(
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

  Object? s194() => GlassMerge(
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

  Object? s195() => GlassMerge(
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

  Object? s196() => GlassMerge(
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

  Future<Object?> s197() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 325, spin: 45);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Moving light')),
);
  }

  Future<Object?> s198() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 325);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Lit glass')),
);
  }

  Future<Object?> s199() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 90);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Lit glass')),
);
  }

  Future<Object?> s200() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 180);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Lit glass')),
);
  }

  Future<Object?> s201() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 325, spin: 45);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Lit glass')),
);
  }

  Future<Object?> s202() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 0);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Lit glass')),
);
  }

  Future<Object?> s203() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 360);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Lit glass')),
);
  }

  Future<Object?> s204() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 325, spin: 90);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Lit glass')),
);
  }

  Future<Object?> s205() async {
// Keep the light in a State.
final light = GlassLight(angleDegrees: 360, spin: 90);

return GlassLayerGroup(
  light: light,
  child: const GlassSurface(child: Text('Lit glass')),
);
  }

  Object? s206() => GlassScene(
  background: Image.asset('assets/sea.webp', fit: BoxFit.cover),
  child: const Center(child: GlassSurface(child: Text('Hello'))),
)
  ;

  Object? s207() => GlassScene(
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

  Object? s208() => GlassScene(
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

  Object? s209() => GlassScene(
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

  Object? s210() => GlassScene(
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

  Object? s211() => GlassScene(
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

  Object? s212() => GlassScene(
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

  Object? s213() => GlassScene(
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

  Object? s214() => GlassScene(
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

  Object? s215() => GlassScene(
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

  Object? s216() => GlassScene(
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

  Object? s217() => GlassScene(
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

  Object? s218() => GlassBackgroundExtension(
  extent: const EdgeInsetsDirectional.only(start: 88),
  child: const ColoredBox(color: Color(0xFF2563EB)),
)
  ;

  Object? s219() => GlassBackgroundExtension(
  extent: const EdgeInsetsDirectional.only(start: 76),
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s220() => GlassBackgroundExtension(
  extent: const EdgeInsets.only(bottom: 60),
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s221() => GlassBackgroundExtension(
  extent: const EdgeInsets.all(56),
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s222() => GlassBackgroundExtension(
  extent: const EdgeInsetsDirectional.only(start: 96),
  blurSigma: 0,
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s223() => GlassBackgroundExtension(
  extent: const EdgeInsets.only(bottom: 76),
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s224() => GlassBackgroundExtension(
  extent: const EdgeInsets.all(76),
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s225() => GlassBackgroundExtension(
  extent: const EdgeInsetsDirectional.only(start: 56),
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s226() => GlassBackgroundExtension(
  extent: const EdgeInsetsDirectional.only(start: 78),
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s227() => GlassBackgroundExtension(
  extent: const EdgeInsetsDirectional.only(start: 100),
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s228() => GlassBackgroundExtension(
  extent: const EdgeInsetsDirectional.only(start: 76),
  blurSigma: 0,
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s229() => GlassBackgroundExtension(
  extent: const EdgeInsetsDirectional.only(start: 76),
  blurSigma: 15,
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s230() => GlassBackgroundExtension(
  extent: const EdgeInsetsDirectional.only(start: 76),
  blurSigma: 30,
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s231() => GlassBackgroundExtension(
  extent: const EdgeInsetsDirectional.only(start: 56),
  blurSigma: 0,
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s232() => GlassBackgroundExtension(
  extent: const EdgeInsets.all(100),
  blurSigma: 30,
  child: Image.asset('assets/dusk.webp', fit: BoxFit.cover),
)
  ;

  Object? s233() => GlassNavigationBar(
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

  Object? s234() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
)
  ;

  Object? s235() => GlassNavigationBar(
  title: const Text('Library'),
)
  ;

  Object? s236() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
  borderRadius: 36,
)
  ;

  Object? s237() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
  height: 44,
  borderRadius: 14,
)
  ;

  Object? s238() => GlassNavigationBar(
  title: const Text('Library'),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
)
  ;

  Object? s239() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
)
  ;

  Object? s240() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
  height: 44,
)
  ;

  Object? s241() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
  height: 58,
)
  ;

  Object? s242() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
  height: 72,
)
  ;

  Object? s243() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
  borderRadius: 8,
)
  ;

  Object? s244() => GlassNavigationBar(
  title: const Text('Library'),
  leading: GlassPressable(onPressed: back, semanticsLabel: 'Back', child: const Icon(Icons.arrow_back)),
  trailing: GlassPressable(onPressed: more, semanticsLabel: 'More', child: const Icon(Icons.more_horiz)),
  height: 44,
  borderRadius: 8,
)
  ;

  Object? s245() => GlassNavigationBar(
  title: const Text('Library'),
  height: 72,
  borderRadius: 36,
)
  ;

  Object? s246() => CustomScrollView(
  slivers: [
    const SliverGlassNavigationBar(title: Text('Inbox')),
    SliverList.builder(
      itemBuilder: (context, i) => Text('Message $i'),
    ),
  ],
)
  ;

  Object? s247() => CustomScrollView(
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

  Object? s248() => CustomScrollView(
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

  Object? s249() => CustomScrollView(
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

  Object? s250() => CustomScrollView(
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

  Object? s251() => CustomScrollView(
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

  Object? s252() => CustomScrollView(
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

  Object? s253() => CustomScrollView(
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

  Object? s254() => CustomScrollView(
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

  Object? s255() => CustomScrollView(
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

  Object? s256() => CustomScrollView(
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

  Object? s257() => GlassTabBar(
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

  Object? s258() => GlassTabBar(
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

  Object? s259() => GlassTabBar(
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

  Object? s260() => GlassTabBar(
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

  Object? s261() => GlassTabBar(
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

  Object? s262() => GlassTabBar(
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

  Object? s263() => GlassTabBar(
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

  Object? s264() => GlassTabBar(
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

  Object? s265() => GlassTabBar(
  items: const [
      GlassTabItem(label: 'Listen', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Browse', icon: Icon(Icons.circle)),
      GlassTabItem(label: 'Radio', icon: Icon(Icons.circle)),
    ],
  currentIndex: index,
  onTap: (i) => setState(() => index = i),
)
  ;

  Object? s266() => GlassTabBar(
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

  Object? s267() => GlassTabBar(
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

  Object? s268() => GlassTabBar(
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

  Object? s269() => GlassToolbar(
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

  Object? s270() => GlassToolbar(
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

  Object? s271() => GlassToolbar(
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

  Object? s272() => GlassToolbar(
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

  Object? s273() => GlassToolbar(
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

  Object? s274() => GlassToolbar(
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

  Object? s275() => GlassToolbar(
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

  Object? s276() => GlassToolbar(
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

  Object? s277() => GlassToolbar(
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

  Object? s278() => GlassToolbar(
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

  Object? s279() => GlassToolbar(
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

  Object? s280() => GlassToolbar(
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

  Object? s281() => GlassToolbar(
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

  Object? s282() => GlassToolbar(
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

  Object? s283() => GlassButtonGroup(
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

  Object? s284() => GlassButtonGroup(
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

  Object? s285() => GlassButtonGroup(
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

  Object? s286() => GlassButtonGroup(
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

  Object? s287() => GlassButtonGroup(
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

  Object? s288() => GlassButtonGroup(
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

  Object? s289() => GlassButtonGroup(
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

  Object? s290() => GlassButtonGroup(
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

  Object? s291() => GlassButtonGroup(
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

  Object? s292() => GlassSidebar(
  width: 220,
  collapsed: hidden,
  child: Column(children: rows),
)
  ;

  Object? s293() => GlassSidebar(
  width: 160,
  padding: const EdgeInsets.all(12),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s294() => GlassSidebar(
  width: 160,
  collapsed: true,
  padding: const EdgeInsets.all(12),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s295() => GlassSidebar(
  width: 130,
  padding: const EdgeInsets.all(6),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s296() => GlassSidebar(
  width: 130,
  padding: const EdgeInsets.all(12),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s297() => GlassSidebar(
  width: 165,
  padding: const EdgeInsets.all(12),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s298() => GlassSidebar(
  width: 200,
  padding: const EdgeInsets.all(12),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s299() => GlassSidebar(
  width: 160,
  padding: const EdgeInsets.all(6),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s300() => GlassSidebar(
  width: 160,
  padding: const EdgeInsets.all(13),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s301() => GlassSidebar(
  width: 160,
  padding: const EdgeInsets.all(20),
  borderRadius: 22,
  child: Column(children: rows),
)
  ;

  Object? s302() => GlassSidebar(
  width: 160,
  padding: const EdgeInsets.all(12),
  borderRadius: 8,
  child: Column(children: rows),
)
  ;

  Object? s303() => GlassSidebar(
  width: 160,
  padding: const EdgeInsets.all(12),
  borderRadius: 36,
  child: Column(children: rows),
)
  ;

  Object? s304() => GlassSidebar(
  width: 130,
  collapsed: true,
  padding: const EdgeInsets.all(6),
  borderRadius: 8,
  child: Column(children: rows),
)
  ;

  Object? s305() => GlassSidebar(
  width: 200,
  padding: const EdgeInsets.all(20),
  borderRadius: 36,
  child: Column(children: rows),
)
  ;

  Object? s306() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarCollapsed: hidden,
)
  ;

  Object? s307() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 150,
  gap: 12,
  padding: const EdgeInsets.all(8),
)
  ;

  Object? s308() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 150,
  sidebarCollapsed: true,
  gap: 12,
  padding: const EdgeInsets.all(8),
)
  ;

  Object? s309() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 150,
  gap: 0,
  padding: const EdgeInsets.all(0),
)
  ;

  Object? s310() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 130,
  gap: 12,
  padding: const EdgeInsets.all(8),
)
  ;

  Object? s311() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 160,
  gap: 12,
  padding: const EdgeInsets.all(8),
)
  ;

  Object? s312() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 190,
  gap: 12,
  padding: const EdgeInsets.all(8),
)
  ;

  Object? s313() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 150,
  gap: 0,
  padding: const EdgeInsets.all(8),
)
  ;

  Object? s314() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 150,
  gap: 24,
  padding: const EdgeInsets.all(8),
)
  ;

  Object? s315() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 150,
  gap: 12,
  padding: const EdgeInsets.all(0),
)
  ;

  Object? s316() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 150,
  gap: 12,
  padding: const EdgeInsets.all(16),
)
  ;

  Object? s317() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 130,
  sidebarCollapsed: true,
  gap: 0,
  padding: const EdgeInsets.all(0),
)
  ;

  Object? s318() => GlassSplitView(
  sidebar: Column(children: rows),
  detail: NoteView(note: current),
  sidebarWidth: 190,
  gap: 24,
  padding: const EdgeInsets.all(16),
)
  ;

  Object? s319() => GlassInspector(
  isPresented: open,
  onDismiss: () => setState(() => open = false),
  inspector: const Text('Details'),
  child: const Text('Document'),
)
  ;

  Object? s320() => GlassInspector(
  isPresented: open,
  onDismiss: () => setState(() => open = false),
  width: 190,
  inspector: const Text('Details'),
  child: const Text('Document'),
)
  ;

  Object? s321() => GlassInspector(
  isPresented: open,
  onDismiss: () => setState(() => open = false),
  width: 240,
  inspector: const Text('Details'),
  child: const Text('Document'),
)
  ;

  Object? s322() => GlassInspector(
  isPresented: open,
  onDismiss: () => setState(() => open = false),
  width: 190,
  breakpoint: 1000,
  inspector: const Text('Details'),
  child: const Text('Document'),
)
  ;

  Object? s323() => GlassInspector(
  isPresented: open,
  onDismiss: () => setState(() => open = false),
  width: 150,
  inspector: const Text('Details'),
  child: const Text('Document'),
)
  ;

  Object? s324() => GlassInspector(
  isPresented: open,
  onDismiss: () => setState(() => open = false),
  width: 195,
  inspector: const Text('Details'),
  child: const Text('Document'),
)
  ;

  Object? s325() => GlassInspector(
  isPresented: open,
  onDismiss: () => setState(() => open = false),
  width: 240,
  breakpoint: 1000,
  inspector: const Text('Details'),
  child: const Text('Document'),
)
  ;

  Object? s326() => GlassScrollEdge(
  top: 80,
  bottom: 96,
  child: ListView(children: rows),
)
  ;

  Object? s327() => GlassScrollEdge(
  top: 64,
  bottom: 64,
  child: ListView(children: rows),
)
  ;

  Object? s328() => GlassScrollEdge(
  top: 64,
  child: ListView(children: rows),
)
  ;

  Object? s329() => GlassScrollEdge(
  top: 64,
  bottom: 64,
  style: GlassScrollEdgeStyle.hard,
  child: ListView(children: rows),
)
  ;

  Object? s330() => GlassScrollEdge(
  top: 64,
  bottom: 64,
  color: const Color(0xFF16161C),
  child: ListView(children: rows),
)
  ;

  Object? s331() => GlassScrollEdge(
  bottom: 64,
  child: ListView(children: rows),
)
  ;

  Object? s332() => GlassScrollEdge(
  top: 50,
  bottom: 64,
  child: ListView(children: rows),
)
  ;

  Object? s333() => GlassScrollEdge(
  top: 100,
  bottom: 64,
  child: ListView(children: rows),
)
  ;

  Object? s334() => GlassScrollEdge(
  top: 64,
  bottom: 50,
  child: ListView(children: rows),
)
  ;

  Object? s335() => GlassScrollEdge(
  top: 64,
  bottom: 100,
  child: ListView(children: rows),
)
  ;

  Object? s336() => GlassScrollEdge(
  color: const Color(0xFF16161C),
  child: ListView(children: rows),
)
  ;

  Object? s337() => GlassScrollEdge(
  top: 100,
  bottom: 100,
  style: GlassScrollEdgeStyle.hard,
  child: ListView(children: rows),
)
  ;

  Object? s338() => GlassButton(
  onPressed: save,
  child: const Text('Save'),
)
  ;

  Object? s339() => GlassButton(
  tilt: GlassTilt.button,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s340() => GlassButton(
  variant: GlassButtonVariant.prominent,
  controlSize: GlassControlSize.extraLarge,
  tilt: GlassTilt.button,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s341() => GlassButton(
  shape: GlassButtonShape.roundedRectangle,
  role: GlassActionRole.destructive,
  tilt: GlassTilt.button,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.ios_share), SizedBox(width: 8), Text('Share')],
  ),
)
  ;

  Object? s342() => GlassButton(
  variant: GlassButtonVariant.icon,
  controlSize: GlassControlSize.small,
  shape: GlassButtonShape.circle,
  tilt: GlassTilt.button,
  semanticsLabel: 'New note',
  onPressed: save,
  child: const Icon(Icons.add),
)
  ;

  Object? s343() => GlassButton(
  onPressed: null,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s344() => GlassButton(
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s345() => GlassButton(
  variant: GlassButtonVariant.prominent,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s346() => GlassButton(
  variant: GlassButtonVariant.tinted,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s347() => GlassButton(
  variant: GlassButtonVariant.icon,
  semanticsLabel: 'Play album',
  onPressed: save,
  child: const Icon(Icons.play_arrow),
)
  ;

  Object? s348() => GlassButton(
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.add), SizedBox(width: 8), Text('New note')],
  ),
)
  ;

  Object? s349() => GlassButton(
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.ios_share), SizedBox(width: 8), Text('Share')],
  ),
)
  ;

  Object? s350() => GlassButton(
  onPressed: save,
  child: const Text('Play album'),
)
  ;

  Object? s351() => GlassButton(
  controlSize: GlassControlSize.mini,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s352() => GlassButton(
  controlSize: GlassControlSize.small,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s353() => GlassButton(
  controlSize: GlassControlSize.large,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s354() => GlassButton(
  controlSize: GlassControlSize.extraLarge,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s355() => GlassButton(
  shape: GlassButtonShape.capsule,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s356() => GlassButton(
  shape: GlassButtonShape.roundedRectangle,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s357() => GlassButton(
  shape: GlassButtonShape.circle,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s358() => GlassButton(
  role: GlassActionRole.destructive,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s359() => GlassButton(
  controlSize: GlassControlSize.mini,
  tilt: GlassTilt.button,
  onPressed: save,
  child: const Row(
    mainAxisSize: MainAxisSize.min,
    children: [Icon(Icons.play_arrow), SizedBox(width: 8), Text('Play album')],
  ),
)
  ;

  Object? s360() => GlassButton(
  variant: GlassButtonVariant.icon,
  controlSize: GlassControlSize.extraLarge,
  shape: GlassButtonShape.circle,
  semanticsLabel: 'Play album',
  onPressed: null,
  child: const Icon(Icons.play_arrow),
)
  ;

  Object? s361() => GlassChip(
  label: 'Music',
  selected: music,
  onPressed: () => setState(() => music = !music),
)
  ;

  Object? s362() => Wrap(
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

  Object? s363() => Wrap(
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

  Object? s364() => Wrap(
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

  Object? s365() => Wrap(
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

  Object? s366() => Wrap(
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

  Object? s367() => Wrap(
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

  Object? s368() => Wrap(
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

  Object? s369() => Wrap(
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

  Object? s370() => Wrap(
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

  Object? s371() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
)
  ;

  Object? s372() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(3),
  borderRadius: 22,
)
  ;

  Object? s373() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month'), 3: Text('Year')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(3),
  borderRadius: 22,
)
  ;

  Object? s374() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(3),
  borderRadius: 10,
)
  ;

  Object? s375() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: null,
  padding: const EdgeInsets.all(3),
  borderRadius: 22,
)
  ;

  Object? s376() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(3),
  borderRadius: 22,
)
  ;

  Object? s377() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(3),
  borderRadius: 6,
)
  ;

  Object? s378() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(3),
  borderRadius: 15,
)
  ;

  Object? s379() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(3),
  borderRadius: 24,
)
  ;

  Object? s380() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(2),
  borderRadius: 22,
)
  ;

  Object? s381() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(5),
  borderRadius: 22,
)
  ;

  Object? s382() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(8),
  borderRadius: 22,
)
  ;

  Object? s383() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week')},
  groupValue: view,
  onValueChanged: (v) => setState(() => view = v),
  padding: const EdgeInsets.all(2),
  borderRadius: 6,
)
  ;

  Object? s384() => GlassSegmentedControl<int>(
  children: const {0: Text('Day'), 1: Text('Week'), 2: Text('Month'), 3: Text('Year')},
  groupValue: view,
  onValueChanged: null,
  padding: const EdgeInsets.all(8),
  borderRadius: 24,
)
  ;

  Object? s385() => GlassSlider(
  value: volume,
  onChanged: (v) => setState(() => volume = v),
  semanticsLabel: 'Volume',
)
  ;

  Object? s386() => GlassSlider(
  value: volume,
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s387() => GlassSlider(
  value: volume,
  divisions: 5,
  showTicks: true,
  minimumLabel: const Icon(Icons.volume_mute),
  maximumLabel: const Icon(Icons.volume_up),
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s388() => GlassSlider(
  value: volume,
  neutralValue: 0.5,
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s389() => GlassSlider(
  value: volume,
  showThumb: false,
  activeColor: const Color(0xFFFF9F0A),
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s390() => GlassSlider(
  value: volume,
  semanticsLabel: 'Volume',
  onChanged: null,
)
  ;

  Object? s391() => GlassSlider(
  value: volume,
  divisions: 10,
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s392() => GlassSlider(
  value: volume,
  showTicks: true,
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s393() => GlassSlider(
  value: volume,
  minimumLabel: const Icon(Icons.volume_mute),
  maximumLabel: const Icon(Icons.volume_up),
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s394() => GlassSlider(
  value: volume,
  showThumb: false,
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s395() => GlassSlider(
  value: volume,
  activeColor: const Color(0xFFA550F0),
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s396() => GlassSlider(
  value: volume,
  activeColor: const Color(0xFF2BB856),
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s397() => GlassSlider(
  value: volume,
  activeColor: const Color(0xFFFF9F0A),
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s398() => GlassSlider(
  value: volume,
  activeColor: const Color(0xFFF5386F),
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s399() => GlassSlider(
  value: volume,
  showTicks: true,
  neutralValue: 0.5,
  minimumLabel: const Icon(Icons.volume_mute),
  maximumLabel: const Icon(Icons.volume_up),
  semanticsLabel: 'Volume',
  onChanged: (v) => setState(() => volume = v),
)
  ;

  Object? s400() => GlassSlider(
  value: volume,
  divisions: 10,
  showThumb: false,
  activeColor: const Color(0xFFF5386F),
  semanticsLabel: 'Volume',
  onChanged: null,
)
  ;

  Object? s401() => GlassSwitch(
  value: wifi,
  onChanged: (v) => setState(() => wifi = v),
  semanticsLabel: 'Wi-Fi',
)
  ;

  Object? s402() => GlassSwitch(
  value: wifi,
  onChanged: (v) => setState(() => wifi = v),
  activeColor: const Color(0xFFFF9F0A),
  semanticsLabel: 'Wi-Fi',
)
  ;

  Object? s403() => GlassSwitch(
  value: wifi,
  onChanged: null,
  semanticsLabel: 'Wi-Fi',
)
  ;

  Object? s404() => GlassSwitch(
  value: wifi,
  onChanged: (v) => setState(() => wifi = v),
  activeColor: const Color(0xFF007AFF),
  semanticsLabel: 'Wi-Fi',
)
  ;

  Object? s405() => GlassSwitch(
  value: wifi,
  onChanged: (v) => setState(() => wifi = v),
  activeColor: const Color(0xFFA550F0),
  semanticsLabel: 'Wi-Fi',
)
  ;

  Object? s406() => GlassSwitch(
  value: wifi,
  onChanged: (v) => setState(() => wifi = v),
  activeColor: const Color(0xFFF5386F),
  semanticsLabel: 'Wi-Fi',
)
  ;

  Object? s407() => GlassSwitch(
  value: wifi,
  onChanged: null,
  activeColor: const Color(0xFFF5386F),
  semanticsLabel: 'Wi-Fi',
)
  ;

  Object? s408() => GlassStepper(
  value: guests,
  max: 8,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)
  ;

  Object? s409() => GlassStepper(
  value: guests,
  min: 1,
  max: 8,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)
  ;

  Object? s410() => GlassStepper(
  value: guests,
  min: 2,
  max: 8,
  step: 2,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)
  ;

  Object? s411() => GlassStepper(
  value: guests,
  min: 1,
  max: 8,
  onChanged: null,
  semanticsLabel: 'Guests',
)
  ;

  Object? s412() => GlassStepper(
  value: guests,
  min: 3,
  max: 8,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)
  ;

  Object? s413() => GlassStepper(
  value: guests,
  min: 1,
  max: 4,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)
  ;

  Object? s414() => GlassStepper(
  value: guests,
  min: 1,
  max: 12,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)
  ;

  Object? s415() => GlassStepper(
  value: guests,
  min: 1,
  max: 8,
  step: 2,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)
  ;

  Object? s416() => GlassStepper(
  value: guests,
  max: 4,
  onChanged: (v) => setState(() => guests = v),
  semanticsLabel: 'Guests',
)
  ;

  Object? s417() => GlassStepper(
  value: guests,
  min: 3,
  max: 12,
  step: 2,
  onChanged: null,
  semanticsLabel: 'Guests',
)
  ;

  Object? s418() => GlassPageControl(
  count: 5,
  currentIndex: page,
  onChanged: (i) => setState(() => page = i),
)
  ;

  Object? s419() => GlassPageControl(
  count: 4,
  currentIndex: page,
  onChanged: (i) => setState(() => page = i),
  semanticsLabel: 'Place',
)
  ;

  Object? s420() => GlassPageControl(
  count: 8,
  currentIndex: page,
  onChanged: (i) => setState(() => page = i),
  semanticsLabel: 'Place',
)
  ;

  Object? s421() => GlassPageControl(
  count: 4,
  currentIndex: page,
  semanticsLabel: 'Place',
)
  ;

  Object? s422() => GlassPageControl(
  count: 2,
  currentIndex: page,
  onChanged: (i) => setState(() => page = i),
  semanticsLabel: 'Place',
)
  ;

  Object? s423() => GlassPageControl(
  count: 8,
  currentIndex: page,
  semanticsLabel: 'Place',
)
  ;

  Object? s424() => const Column(
  children: [
    GlassProgress.linear(value: 0.65),
    GlassProgress.circular(), // unknown wait
  ],
)
  ;

  Object? s425() => GlassProgress.linear(
  value: 0.65,
  thickness: 8,
  semanticsLabel: 'Download',
)
  ;

  Object? s426() => GlassProgress.circular(
  value: 0.65,
  thickness: 8,
  size: 64,
  semanticsLabel: 'Download',
)
  ;

  Object? s427() => GlassProgress.circular(
  thickness: 8,
  size: 64,
  semanticsLabel: 'Download',
)
  ;

  Object? s428() => GlassProgress.linear(
  value: 1.00,
  thickness: 8,
  color: const Color(0xFF2BB856),
  semanticsLabel: 'Download',
)
  ;

  Object? s429() => GlassProgress.linear(
  value: 0.00,
  thickness: 8,
  semanticsLabel: 'Download',
)
  ;

  Object? s430() => GlassProgress.linear(
  value: 0.50,
  thickness: 8,
  semanticsLabel: 'Download',
)
  ;

  Object? s431() => GlassProgress.linear(
  value: 1.00,
  thickness: 8,
  semanticsLabel: 'Download',
)
  ;

  Object? s432() => GlassProgress.linear(
  thickness: 8,
  semanticsLabel: 'Download',
)
  ;

  Object? s433() => GlassProgress.linear(
  value: 0.65,
  thickness: 3,
  semanticsLabel: 'Download',
)
  ;

  Object? s434() => GlassProgress.linear(
  value: 0.65,
  thickness: 12,
  semanticsLabel: 'Download',
)
  ;

  Object? s435() => GlassProgress.linear(
  value: 0.65,
  thickness: 8,
  color: const Color(0xFF2BB856),
  semanticsLabel: 'Download',
)
  ;

  Object? s436() => GlassProgress.linear(
  value: 0.65,
  thickness: 8,
  color: const Color(0xFFFF9F0A),
  semanticsLabel: 'Download',
)
  ;

  Object? s437() => GlassProgress.linear(
  value: 0.65,
  thickness: 8,
  color: const Color(0xFFF5386F),
  semanticsLabel: 'Download',
)
  ;

  Object? s438() => GlassProgress.linear(
  thickness: 3,
  semanticsLabel: 'Download',
)
  ;

  Object? s439() => GlassProgress.circular(
  value: 1.00,
  thickness: 12,
  size: 80,
  color: const Color(0xFFF5386F),
  semanticsLabel: 'Download',
)
  ;

  Object? s440() => const GlassGauge.circular(
  value: 0.72,
  label: 'Battery',
)
  ;

  Object? s441() => const GlassGauge.circular(
  value: 0.72,
  label: 'Battery',
  thickness: 10,
)
  ;

  Object? s442() => const GlassGauge.circular(
  value: 0.72,
  label: 'Battery',
  gradient: [Color(0xFF30D158), Color(0xFFFFD60A), Color(0xFFFF453A)],
  minLabel: '0',
  maxLabel: '100',
  thickness: 10,
)
  ;

  Object? s443() => const GlassGauge.linear(
  value: 0.72,
  label: 'Battery',
)
  ;

  Object? s444() => const GlassGauge.linear(
  value: 0.40,
  label: 'Battery',
  gradient: [Color(0xFF30D158), Color(0xFFFFD60A), Color(0xFFFF453A)],
  minLabel: '0',
  maxLabel: '100',
)
  ;

  Object? s445() => const GlassGauge.circular(
  value: 0.00,
  label: 'Battery',
  thickness: 10,
)
  ;

  Object? s446() => const GlassGauge.circular(
  value: 0.50,
  label: 'Battery',
  thickness: 10,
)
  ;

  Object? s447() => const GlassGauge.circular(
  value: 1.00,
  label: 'Battery',
  thickness: 10,
)
  ;

  Object? s448() => const GlassGauge.circular(
  value: 0.72,
  label: 'Battery',
  thickness: 4,
)
  ;

  Object? s449() => const GlassGauge.circular(
  value: 0.72,
  label: 'Battery',
  thickness: 16,
)
  ;

  Object? s450() => const GlassGauge.circular(
  value: 0.72,
  label: 'Battery',
  gradient: [Color(0xFF30D158), Color(0xFFFFD60A), Color(0xFFFF453A)],
  thickness: 10,
)
  ;

  Object? s451() => const GlassGauge.circular(
  value: 0.72,
  label: 'Battery',
  minLabel: '0',
  maxLabel: '100',
  thickness: 10,
)
  ;

  Object? s452() => const GlassGauge.circular(
  value: 0.00,
  label: 'Battery',
  gradient: [Color(0xFF30D158), Color(0xFFFFD60A), Color(0xFFFF453A)],
  minLabel: '0',
  maxLabel: '100',
  thickness: 4,
)
  ;

  Object? s453() => const GlassGauge.linear(
  value: 1.00,
  label: 'Battery',
  thickness: 16,
)
  ;

  Object? s454() => GlassBadge(
  count: 3,
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
  ;

  Object? s455() => GlassBadge(
  count: 128,
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
  ;

  Object? s456() => GlassBadge(
  label: 'NEW',
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
  ;

  Object? s457() => GlassBadge(
  semanticsLabel: 'New mail',
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
  ;

  Object? s458() => GlassBadge(
  count: 0,
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
  ;

  Object? s459() => GlassBadge(
  count: 70,
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
  ;

  Object? s460() => GlassBadge(
  count: 140,
  child: GlassButton(
    variant: GlassButtonVariant.icon,
    semanticsLabel: 'Mail',
    onPressed: openMail,
    child: const Icon(Icons.mail_outline),
  ),
)
  ;

  Object? s461() => GlassBadge(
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

  Object? s462() => GlassBadge(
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

  Object? s463() => GlassBadge(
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

  Object? s464() => GlassBadge(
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

  Object? s465() => GlassPicker<int>(
  options: const {0: 'Daily', 1: 'Weekly', 2: 'Monthly'},
  value: view,
  onChanged: (v) => setState(() => view = v),
  semanticsLabel: 'Repeat',
)
  ;

  Object? s466() => GlassPicker<int>(
  options: const {0: 'Never', 1: 'Daily', 2: 'Weekly', 3: 'Monthly', 4: 'Yearly'},
  value: view,
  onChanged: (v) => setState(() => view = v),
  semanticsLabel: 'Repeat',
  style: GlassPickerStyle.wheel,
)
  ;

  Object? s467() => GlassPicker<int>(
  options: const {0: 'Never', 1: 'Daily', 2: 'Weekly', 3: 'Monthly'},
  value: view,
  onChanged: (v) => setState(() => view = v),
  semanticsLabel: 'Repeat',
)
  ;

  Object? s468() => GlassPicker<int>(
  options: const {0: 'Never', 1: 'Daily', 2: 'Weekly', 3: 'Monthly'},
  value: view,
  onChanged: null,
  semanticsLabel: 'Repeat',
)
  ;

  Object? s469() => GlassPicker<int>(
  options: const {0: 'Never', 1: 'Daily', 2: 'Weekly', 3: 'Monthly', 4: 'Yearly', 5: 'Custom'},
  value: view,
  onChanged: (v) => setState(() => view = v),
  semanticsLabel: 'Repeat',
  style: GlassPickerStyle.wheel,
)
  ;

  Object? s470() => GlassPicker<int>(
  options: const {0: 'Never', 1: 'Daily', 2: 'Weekly', 3: 'Monthly'},
  value: view,
  onChanged: (v) => setState(() => view = v),
  semanticsLabel: 'Repeat',
  style: GlassPickerStyle.wheel,
)
  ;

  Object? s471() => GlassPicker<int>(
  options: const {0: 'Never', 1: 'Daily'},
  value: view,
  onChanged: (v) => setState(() => view = v),
  semanticsLabel: 'Repeat',
)
  ;

  Object? s472() => GlassPicker<int>(
  options: const {0: 'Never', 1: 'Daily', 2: 'Weekly', 3: 'Monthly', 4: 'Yearly', 5: 'Custom'},
  value: view,
  onChanged: (v) => setState(() => view = v),
  semanticsLabel: 'Repeat',
)
  ;

  Object? s473() => GlassPicker<int>(
  options: const {0: 'Never', 1: 'Daily', 2: 'Weekly', 3: 'Monthly', 4: 'Yearly', 5: 'Custom'},
  value: view,
  onChanged: null,
  semanticsLabel: 'Repeat',
  style: GlassPickerStyle.wheel,
)
  ;

  Object? s474() => GlassDatePicker(
  value: due,
  onChanged: (v) => setState(() => due = v),
  style: GlassDatePickerStyle.graphical,
)
  ;

  Object? s475() => GlassDatePicker(
  value: due,
  onChanged: (v) => setState(() => due = v),
)
  ;

  Object? s476() => GlassDatePicker(
  value: due,
  onChanged: (v) => setState(() => due = v),
  mode: GlassDatePickerMode.time,
  style: GlassDatePickerStyle.graphical,
)
  ;

  Object? s477() => GlassDatePicker(
  value: due,
  onChanged: (v) => setState(() => due = v),
  mode: GlassDatePickerMode.dateAndTime,
)
  ;

  Object? s478() => GlassDatePicker(
  value: due,
  onChanged: (v) => setState(() => due = v),
  mode: GlassDatePickerMode.dateAndTime,
  style: GlassDatePickerStyle.graphical,
)
  ;

  Object? s479() => GlassDatePicker(
  value: due,
  onChanged: (v) => setState(() => due = v),
  style: GlassDatePickerStyle.graphical,
  use24HourFormat: true,
)
  ;

  Object? s480() => GlassDatePicker(
  value: due,
  onChanged: (v) => setState(() => due = v),
  style: GlassDatePickerStyle.graphical,
  firstDayOfWeek: DateTime.sunday,
)
  ;

  Object? s481() => GlassDatePicker(
  value: due,
  onChanged: null,
  style: GlassDatePickerStyle.graphical,
)
  ;

  Object? s482() => GlassDatePicker(
  value: due,
  onChanged: (v) => setState(() => due = v),
  use24HourFormat: true,
  firstDayOfWeek: DateTime.sunday,
)
  ;

  Object? s483() => GlassDatePicker(
  value: due,
  onChanged: null,
  mode: GlassDatePickerMode.dateAndTime,
  style: GlassDatePickerStyle.graphical,
)
  ;

  Object? s484() => GlassColorPicker(
  color: colour,
  onChanged: (v) => setState(() => colour = v),
  semanticsLabel: 'Accent colour',
)
  ;

  Object? s485() => GlassColorPicker(
  color: colour,
  onChanged: (v) => setState(() => colour = v),
  semanticsLabel: 'Accent colour',
  style: GlassColorPickerStyle.inline,
)
  ;

  Object? s486() => GlassColorPicker(
  color: colour,
  onChanged: (v) => setState(() => colour = v),
  semanticsLabel: 'Accent colour',
  style: GlassColorPickerStyle.inline,
  supportsOpacity: false,
)
  ;

  Object? s487() => GlassColorPicker(
  color: colour,
  onChanged: null,
  semanticsLabel: 'Accent colour',
  style: GlassColorPickerStyle.inline,
)
  ;

  Object? s488() => GlassColorPicker(
  color: colour,
  onChanged: null,
  semanticsLabel: 'Accent colour',
  style: GlassColorPickerStyle.inline,
  supportsOpacity: false,
)
  ;

  Object? s489() => GlassMenuButton(
  semanticsLabel: 'More actions',
  items: [
    GlassMenuItem(label: 'Copy', onSelected: copy),
    GlassMenuItem(label: 'Delete', destructive: true, onSelected: delete),
  ],
  child: const Icon(Icons.more_horiz),
)
  ;

  Object? s490() => GlassMenuButton(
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

  Object? s491() => GlassMenuButton(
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

  Object? s492() => GlassMenuButton(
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

  Object? s493() => GlassMenuButton(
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

  Object? s494() => GlassMenuButton(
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

  Object? s495() => GlassMenuButton(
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

  Object? s496() => GlassMenuButton(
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

  Object? s497() => GlassMenuButton(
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

  Object? s498() => GlassMenuButton(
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

  Object? s499() => GlassMenuButton(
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

  Object? s500() => GlassMenuButton(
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

  Object? s501() => GlassMenuButton(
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

  Object? s502() => GlassMenuButton(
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

  Object? s503() => GlassMenuButton(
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

  Object? s504() => GlassMenuButton(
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

  Object? s505() => GlassContextMenu(
  items: [
    GlassMenuItem(
      label: 'Copy',
      icon: const Icon(Icons.copy),
      onSelected: copy,
    ),
  ],
)
  ;

  Object? s506() => GlassContextMenu(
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

  Object? s507() => GlassContextMenu(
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

  Object? s508() => GlassContextMenu(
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

  Object? s509() => GlassContextMenu(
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

  Object? s510() => GlassContextMenu(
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

  Object? s511() => GlassContextMenu(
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

  Object? s512() => GlassContextMenu(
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

  Object? s513() => GlassContextMenu(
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

  Object? s514() => GlassContextMenu(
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

  Object? s515() => GlassContextMenu(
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

  Object? s516() => GlassContextMenu(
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

  Object? s517() => GlassContextMenu(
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

  Object? s518() => GlassContextMenu(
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

  Object? s519() => GlassContextMenu(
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

  Object? s520() => GlassContextMenu(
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

  Object? s521() => GlassContextMenu(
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

  Object? s522() => GlassContextMenu(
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

  Object? s523() => GlassContextMenu(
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

  Object? s524() => Builder(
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

  Future<void> s525() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 260,
  padding: const EdgeInsets.all(16),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s526() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 320,
  padding: const EdgeInsets.all(28),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s527() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 260,
  padding: const EdgeInsets.all(16),
  barrierDismissible: false,
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s528() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 220,
  padding: const EdgeInsets.all(16),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s529() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 280,
  padding: const EdgeInsets.all(16),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s530() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 340,
  padding: const EdgeInsets.all(16),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s531() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 260,
  padding: const EdgeInsets.all(8),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s532() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 260,
  padding: const EdgeInsets.all(18),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s533() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 260,
  padding: const EdgeInsets.all(28),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s534() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 220,
  padding: const EdgeInsets.all(8),
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s535() async {
await showGlassPopover<void>(
  context: context,
  maxWidth: 340,
  padding: const EdgeInsets.all(28),
  barrierDismissible: false,
  builder: (context) => const Text('48 of 64 GB are used.'),
);
  }

  Future<void> s536() async {
showGlassSheet<void>(
  context: context,
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s537() async {
await showGlassSheet<void>(
  context: context,
  barrierColor: const Color(0x73000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s538() async {
await showGlassSheet<void>(
  context: context,
  barrierColor: const Color(0x73000000),
  detents: const [GlassSheetDetent.medium, GlassSheetDetent.large],
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s539() async {
await showGlassSheet<void>(
  context: context,
  desktopMaxWidth: 360,
  barrierColor: const Color(0x73000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s540() async {
await showGlassSheet<void>(
  context: context,
  barrierColor: const Color(0x00000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s541() async {
await showGlassSheet<void>(
  context: context,
  barrierDismissible: false,
  barrierColor: const Color(0x99000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s542() async {
await showGlassSheet<void>(
  context: context,
  desktopMaxWidth: 320,
  barrierColor: const Color(0x73000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s543() async {
await showGlassSheet<void>(
  context: context,
  desktopMaxWidth: 480,
  barrierColor: const Color(0x73000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s544() async {
await showGlassSheet<void>(
  context: context,
  desktopMaxWidth: 640,
  barrierColor: const Color(0x73000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s545() async {
await showGlassSheet<void>(
  context: context,
  barrierColor: const Color(0x59000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s546() async {
await showGlassSheet<void>(
  context: context,
  barrierColor: const Color(0xB3000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s547() async {
await showGlassSheet<void>(
  context: context,
  barrierDismissible: false,
  barrierColor: const Color(0x73000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s548() async {
await showGlassSheet<void>(
  context: context,
  barrierColor: const Color(0x73000000),
  detents: const [GlassSheetDetent.height(360)],
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s549() async {
await showGlassSheet<void>(
  context: context,
  desktopMaxWidth: 320,
  barrierColor: const Color(0x00000000),
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s550() async {
await showGlassSheet<void>(
  context: context,
  desktopMaxWidth: 640,
  barrierDismissible: false,
  barrierColor: const Color(0xB3000000),
  detents: const [GlassSheetDetent.height(360)],
  builder: (context) => const PlaylistPicker(),
);
  }

  Future<void> s551() async {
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

  Future<void> s552() async {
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

  Future<void> s553() async {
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

  Future<void> s554() async {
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

  Future<void> s555() async {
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

  Future<void> s556() async {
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

  Future<void> s557() async {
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

  Future<void> s558() async {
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

  Future<void> s559() async {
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

  Future<void> s560() async {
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

  Future<void> s561() async {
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

  Future<void> s562() async {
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

  Future<void> s563() async {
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

  Future<void> s564() async {
showGlassToast(
  context: context,
  message: 'Moved to Archive',
  icon: const Icon(Icons.archive_outlined),
  actionLabel: 'Undo',
  onAction: undo,
);
  }

  Future<void> s565() async {
showGlassToast(
  context: context,
  message: 'Saved to Photos',
  icon: const Icon(Icons.archive_outlined),
);
  }

  Future<void> s566() async {
showGlassToast(
  context: context,
  message: 'Moved to Archive',
);
  }

  Future<void> s567() async {
showGlassToast(
  context: context,
  message: 'Moved to Archive',
  icon: const Icon(Icons.archive_outlined),
  actionLabel: 'Undo',
  onAction: undo,
  duration: const Duration(seconds: 8),
);
  }

  Future<void> s568() async {
showGlassToast(
  context: context,
  message: 'Saved to Photos',
  icon: const Icon(Icons.archive_outlined),
  actionLabel: 'Undo',
  onAction: undo,
);
  }

  Future<void> s569() async {
showGlassToast(
  context: context,
  message: 'Message sent',
  icon: const Icon(Icons.archive_outlined),
  actionLabel: 'Undo',
  onAction: undo,
);
  }

  Future<void> s570() async {
showGlassToast(
  context: context,
  message: 'Moved to Archive',
  actionLabel: 'Undo',
  onAction: undo,
);
  }

  Future<void> s571() async {
showGlassToast(
  context: context,
  message: 'Moved to Archive',
  icon: const Icon(Icons.archive_outlined),
);
  }

  Future<void> s572() async {
showGlassToast(
  context: context,
  message: 'Moved to Archive',
  icon: const Icon(Icons.archive_outlined),
  actionLabel: 'Undo',
  onAction: undo,
  duration: const Duration(seconds: 1),
);
  }

  Future<void> s573() async {
showGlassToast(
  context: context,
  message: 'Message sent',
  duration: const Duration(seconds: 8),
);
  }

  Object? s574() => GlassSearchBar(
  placeholder: 'Search songs',
  onChanged: (query) => setState(() => this.query = query),
)
  ;

  Object? s575() => GlassSearchBar(
  placeholder: 'Search places',
  onChanged: (query) => setState(() => this.query = query),
)
  ;

  Object? s576() => GlassSearchBar(
  placeholder: 'Search songs',
  onSubmitted: (query) => setState(() => this.query = query),
)
  ;

  Object? s577() => GlassSearchBar(
  placeholder: 'Search settings',
  onChanged: (query) => setState(() => this.query = query),
)
  ;

  Object? s578() => GlassSearchBar(
  placeholder: 'Search songs',
  onChanged: (query) => setState(() => this.query = query),
  autofocus: true,
)
  ;

  Object? s579() => GlassSearchBar(
  placeholder: 'Search settings',
  onSubmitted: (query) => setState(() => this.query = query),
)
  ;

  Object? s580() => GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
  errorText: valid ? null : 'Enter an email address.',
)
  ;

  Object? s581() => GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
  prefix: const Icon(Icons.mail_outline),
)
  ;

  Object? s582() => GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
  prefix: const Icon(Icons.mail_outline),
  errorText: 'Enter an email address.',
)
  ;

  Object? s583() => GlassTextField(
  placeholder: 'Note',
  keyboardType: TextInputType.multiline,
  prefix: const Icon(Icons.notes),
  maxLines: 3,
)
  ;

  Object? s584() => GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
  prefix: const Icon(Icons.mail_outline),
  enabled: false,
)
  ;

  Object? s585() => GlassTextField(
  placeholder: 'Name',
  keyboardType: TextInputType.name,
  prefix: const Icon(Icons.person_outline),
)
  ;

  Object? s586() => GlassTextField(
  placeholder: 'Note',
  keyboardType: TextInputType.multiline,
  prefix: const Icon(Icons.notes),
)
  ;

  Object? s587() => GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
)
  ;

  Object? s588() => GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
  prefix: const Icon(Icons.mail_outline),
  obscureText: true,
)
  ;

  Object? s589() => GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
  prefix: const Icon(Icons.mail_outline),
  maxLines: 3,
)
  ;

  Object? s590() => GlassTextField(
  placeholder: 'Email',
  keyboardType: TextInputType.emailAddress,
  prefix: const Icon(Icons.mail_outline),
  errorText: 'Enter an email address.',
  obscureText: true,
)
  ;

  Object? s591() => GlassTextField(
  placeholder: 'Note',
  keyboardType: TextInputType.multiline,
  enabled: false,
  maxLines: 3,
)
  ;

  Object? s592() => const GlassSecureField(
  placeholder: 'Password',
)
  ;

  Object? s593() => const GlassSecureField(
  placeholder: 'Password',
  errorText: 'Too short.',
)
  ;

  Object? s594() => const GlassSecureField(
  placeholder: 'Password',
  revealable: false,
)
  ;

  Object? s595() => const GlassSecureField(
  placeholder: 'Password',
  enabled: false,
)
  ;

  Object? s596() => const GlassSecureField(
  placeholder: 'Password',
  revealable: false,
  enabled: false,
)
  ;

  Object? s597() => const GlassTextEditor(
  placeholder: 'Write a note',
  minLines: 3,
)
  ;

  Object? s598() => const GlassTextEditor(
  placeholder: 'Write a note',
)
  ;

  Object? s599() => const GlassTextEditor(
  placeholder: 'Write a note',
  errorText: 'Write something first.',
)
  ;

  Object? s600() => const GlassTextEditor(
  placeholder: 'Write a note',
  enabled: false,
)
  ;

  Object? s601() => const GlassTextEditor(
  placeholder: 'Write a note',
  minLines: 2,
)
  ;

  Object? s602() => const GlassTextEditor(
  placeholder: 'Write a note',
  minLines: 6,
)
  ;

  Object? s603() => const GlassTextEditor(
  placeholder: 'Write a note',
  minLines: 2,
  errorText: 'Write something first.',
)
  ;

  Object? s604() => const GlassTextEditor(
  placeholder: 'Write a note',
  minLines: 6,
  enabled: false,
)
  ;

  Object? s605() => GlassCard(
  onPressed: openAlbum,
  child: const Text('Sunset'),
)
  ;

  Object? s606() => GlassCard(
  tilt: GlassTilt.card,
  padding: const EdgeInsets.all(16),
  borderRadius: 28,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s607() => GlassCard(
  tilt: GlassTilt.card,
  padding: const EdgeInsets.all(8),
  borderRadius: 16,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s608() => GlassCard(
  tilt: GlassTilt.card,
  padding: const EdgeInsets.all(16),
  borderRadius: 28,
  child: const Text('Slow Harbour'),
)
  ;

  Object? s609() => GlassCard(
  padding: const EdgeInsets.all(8),
  borderRadius: 28,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s610() => GlassCard(
  padding: const EdgeInsets.all(18),
  borderRadius: 28,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s611() => GlassCard(
  padding: const EdgeInsets.all(28),
  borderRadius: 28,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s612() => GlassCard(
  padding: const EdgeInsets.all(16),
  borderRadius: 8,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s613() => GlassCard(
  padding: const EdgeInsets.all(16),
  borderRadius: 24,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s614() => GlassCard(
  padding: const EdgeInsets.all(16),
  borderRadius: 40,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s615() => GlassCard(
  padding: const EdgeInsets.all(16),
  borderRadius: 28,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s616() => GlassCard(
  padding: const EdgeInsets.all(16),
  borderRadius: 28,
  child: const Text('Slow Harbour'),
)
  ;

  Object? s617() => GlassCard(
  tilt: GlassTilt.card,
  padding: const EdgeInsets.all(8),
  borderRadius: 8,
  onPressed: openAlbum,
  semanticsLabel: 'Open the album',
  child: const Text('Slow Harbour'),
)
  ;

  Object? s618() => GlassCard(
  padding: const EdgeInsets.all(28),
  borderRadius: 40,
  child: const Text('Slow Harbour'),
)
  ;

  Object? s619() => GlassListSection(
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

  Object? s620() => GlassListSection(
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

  Object? s621() => GlassListSection(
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

  Object? s622() => GlassListSection(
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

  Object? s623() => GlassListSection(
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

  Object? s624() => GlassListSection(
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

  Object? s625() => GlassListSection(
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

  Object? s626() => GlassListSection(
  children: [
    GlassListTile(
      title: 'Bluetooth',
      trailing: const Text('On'),
      onTap: openBluetooth,
    ),
  ],
)
  ;

  Object? s627() => const GlassDisclosureGroup(
  title: 'Advanced',
  children: [Text('Proxy'), Text('DNS')],
)
  ;

  Object? s628() => GlassDisclosureGroup(
  title: 'Advanced',
  leading: const Icon(Icons.tune),
  expanded: open,
  onExpansionChanged: (v) => setState(() => open = v),
  children: const [Text('Proxy: off'), Text('DNS: automatic'), Text('IPv6: on')],
)
  ;

  Object? s629() => GlassDisclosureGroup(
  title: 'Advanced',
  expanded: open,
  onExpansionChanged: (v) => setState(() => open = v),
  children: const [Text('Proxy: off'), Text('DNS: automatic'), Text('IPv6: on')],
)
  ;

  Object? s630() => GlassDisclosureGroup(
  title: 'Advanced',
  leading: const Icon(Icons.tune),
  expanded: open,
  onExpansionChanged: (v) => setState(() => open = v),
  children: const [Text('Proxy: off'), Text('DNS: automatic'), Text('IPv6: on'), Text('Private address')],
)
  ;

  Object? s631() => GlassDisclosureGroup(
  title: 'Advanced',
  leading: const Icon(Icons.tune),
  expanded: open,
  onExpansionChanged: (v) => setState(() => open = v),
  children: const [Text('Proxy: off')],
)
  ;

  Object? s632() => GlassDisclosureGroup(
  title: 'Advanced',
  expanded: open,
  onExpansionChanged: (v) => setState(() => open = v),
  children: const [Text('Proxy: off'), Text('DNS: automatic'), Text('IPv6: on'), Text('Private address')],
)
  ;

  Object? s633() => GlassSwipeActions(
  trailing: [
    GlassSwipeAction(label: 'Delete', destructive: true, onPressed: delete),
  ],
  child: const GlassListTile(title: 'Harbour at dusk'),
)
  ;

  Object? s634() => GlassSwipeActions(
  leading: [GlassSwipeAction(label: 'Read', onPressed: done)],
  trailing: [
      GlassSwipeAction(label: 'Delete', destructive: true, onPressed: delete),
      GlassSwipeAction(label: 'Flag', onPressed: favourite),
    ],
  actionWidth: 76,
  child: const GlassListTile(title: 'Harbour at dusk'),
)
  ;

  Object? s635() => GlassSwipeActions(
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

  Object? s636() => GlassSwipeActions(
  leading: [GlassSwipeAction(label: 'Read', onPressed: done)],
  trailing: [
      GlassSwipeAction(label: 'Delete', destructive: true, onPressed: delete),
    ],
  actionWidth: 76,
  child: const GlassListTile(title: 'Harbour at dusk'),
)
  ;

  Object? s637() => GlassSwipeActions(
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

  Object? s638() => GlassSwipeActions(
  trailing: [
      GlassSwipeAction(label: 'Delete', destructive: true, onPressed: delete),
      GlassSwipeAction(label: 'Flag', onPressed: favourite),
    ],
  actionWidth: 76,
  child: const GlassListTile(title: 'Harbour at dusk'),
)
  ;

  Object? s639() => GlassSwipeActions(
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

  Object? s640() => GlassSwipeActions(
  leading: [GlassSwipeAction(label: 'Read', onPressed: done)],
  trailing: [
      GlassSwipeAction(label: 'Delete', destructive: true, onPressed: delete),
      GlassSwipeAction(label: 'Flag', onPressed: favourite),
    ],
  actionWidth: 64,
  child: const GlassListTile(title: 'Harbour at dusk'),
)
  ;

  Object? s641() => GlassSwipeActions(
  leading: [GlassSwipeAction(label: 'Read', onPressed: done)],
  trailing: [
      GlassSwipeAction(label: 'Delete', destructive: true, onPressed: delete),
      GlassSwipeAction(label: 'Flag', onPressed: favourite),
    ],
  child: const GlassListTile(title: 'Harbour at dusk'),
)
  ;

  Object? s642() => GlassSwipeActions(
  leading: [GlassSwipeAction(label: 'Read', onPressed: done)],
  trailing: [
      GlassSwipeAction(label: 'Delete', destructive: true, onPressed: delete),
      GlassSwipeAction(label: 'Flag', onPressed: favourite),
    ],
  actionWidth: 96,
  child: const GlassListTile(title: 'Harbour at dusk'),
)
  ;

  Object? s643() => GlassSwipeActions(
  leading: [GlassSwipeAction(label: 'Read', onPressed: done)],
  trailing: [
      GlassSwipeAction(label: 'Delete', destructive: true, onPressed: delete),
    ],
  actionWidth: 64,
  child: const GlassListTile(title: 'Harbour at dusk'),
)
  ;

  Object? s644() => GlassSwipeActions(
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

  Object? s645() => GlassContentUnavailable(
  title: 'No results',
  icon: const Icon(Icons.search),
  description: 'Check the spelling or try another word.',
  actions: [GlassButton(onPressed: undo, child: const Text('Clear search'))],
)
  ;

  Object? s646() => GlassContentUnavailable(
  title: 'No results',
  icon: const Icon(Icons.search_off),
  description: 'Check the spelling or try another word.',
  actions: [GlassButton(onPressed: undo, child: const Text('Clear search'))],
)
  ;

  Object? s647() => GlassContentUnavailable(
  title: 'You are offline',
  icon: const Icon(Icons.wifi_off),
  description: 'Connect to the internet to see your feed.',
  actions: [GlassButton(onPressed: undo, child: const Text('Try again'))],
)
  ;

  Object? s648() => GlassContentUnavailable(
  title: 'No messages',
  icon: const Icon(Icons.inbox),
  description: 'New messages show up here.',
)
  ;

  Object? s649() => GlassContentUnavailable(
  title: 'No results',
)
  ;

  Object? s650() => GlassContentUnavailable(
  title: 'No messages',
  icon: const Icon(Icons.inbox),
  description: 'New messages show up here.',
  actions: [GlassButton(onPressed: undo, child: const Text('Write one'))],
)
  ;

  Object? s651() => GlassContentUnavailable(
  title: 'No results',
  description: 'Check the spelling or try another word.',
  actions: [GlassButton(onPressed: undo, child: const Text('Clear search'))],
)
  ;

  Object? s652() => GlassContentUnavailable(
  title: 'No results',
  icon: const Icon(Icons.search_off),
  actions: [GlassButton(onPressed: undo, child: const Text('Clear search'))],
)
  ;

  Object? s653() => GlassContentUnavailable(
  title: 'No results',
  icon: const Icon(Icons.search_off),
  description: 'Check the spelling or try another word.',
)
  ;

  Object? s654() => GlassContentUnavailable(
  title: 'No messages',
)
  ;
}

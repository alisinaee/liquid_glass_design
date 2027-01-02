// The site: the rows behind, the boxes of the current place, and the bar.
import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'about.dart';
import 'contact.dart';
import 'content.dart';
import 'dock.dart';
import 'glass_box.dart';
import 'hero.dart';
import 'look.dart';
import 'packages.dart';
import 'simple_page.dart';
import 'site_controller.dart';
import 'skills.dart';
import 'widgets.dart';
import 'work.dart';

class SiteShell extends StatelessWidget {
  const SiteShell({
    super.key,
    required this.controller,
    required this.content,
    required this.background,
  });

  final SiteController controller;
  final SiteContent content;

  /// The moving rows, with the [MenuLayer] on them.
  final Widget background;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final look = SiteLook(
      content.look,
      media.size,
      media.padding.top,
      media.padding.bottom,
    );
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final scene = controller.scene;
        final simple = scene == SiteScene.simple;
        return Title(
          title: titleOf(content, scene.name, controller.item),
          color: const Color(0xFF09090A),
          child: SiteScope(
            look: look,
            content: content,
            controller: controller,
            child: DefaultTextStyle(
              style: look.body(look.rem).copyWith(shadows: kHalo),
              child: CallbackShortcuts(
                bindings: {
                  const SingleActivator(LogicalKeyboardKey.escape): () =>
                      controller.escape(wide: look.wide),
                },
                child: Focus(
                  autofocus: true,
                  skipTraversal: true,
                  child: FocusTraversalGroup(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        background,
                        // The boxes also leave when the Simple page comes,
                        // and the bar stays until that page covers it.
                        _Place(scene),
                        ExcludeSemantics(
                          excluding: simple,
                          child: ExcludeFocus(
                            excluding: simple,
                            child: IgnorePointer(
                              ignoring: simple,
                              child: const Dock(),
                            ),
                          ),
                        ),
                        // The rows turn to paper first (0.36 s), then the
                        // page fades in.
                        _Sheet(simple),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// What leaves can no longer be pressed, read or focused. Those that stay and
/// those that leave are wrapped alike: a change of the wrapping would build them
/// anew, and a box that leaves would start to come in again.
Widget _layered(Widget? current, List<Widget> previous) => Stack(
  fit: StackFit.expand,
  children: [
    for (final c in [...previous, ?current])
      IgnorePointer(
        key: c.key,
        ignoring: c != current,
        child: ExcludeSemantics(
          excluding: c != current,
          child: ExcludeFocus(excluding: c != current, child: c),
        ),
      ),
  ],
);

/// The boxes of the current place. Those of the place before leave first.
class _Place extends StatelessWidget {
  const _Place(this.scene);
  final SiteScene scene;

  @override
  Widget build(BuildContext context) {
    final Widget boxes = switch (scene) {
      SiteScene.home => const HeroBox(),
      SiteScene.about => const AboutSection(),
      SiteScene.skills => const SkillsSection(),
      SiteScene.experience => const WorkSection(),
      SiteScene.packages => const PackagesSection(),
      SiteScene.contact => const ContactSection(),
      SiteScene.menu || SiteScene.simple => const SizedBox.shrink(),
    };
    return AnimatedSwitcher(
      duration: Duration.zero,
      // Reduced motion fades it too, and only does not shrink it. The engine
      // runs an animation twenty times as fast then, so it is given as long.
      reverseDuration: Duration(
        milliseconds: SemanticsBinding.instance.disableAnimations
            ? _gone * 20
            : _gone,
      ),
      layoutBuilder: _layered,
      transitionBuilder: (child, animation) => AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (context, child) {
          // `hide()`: the glass goes by a spring of 2.6 Hz, and gets smaller by
          // one of 2.3 Hz that swings a little, as `boxIn: zoom` does.
          final t = (1 - animation.value) * _gone / 1000;
          final left = animation.value == 1
              ? 1.0
              : clampD(1 - _spring(t, 2.6, 1), 0, 1);
          final size = calmOf(context) || animation.value == 1
              ? 1.0
              : 1 - .2 * _spring(t, 2.3, .6);
          return Leaving(
            left: left,
            child: Transform.scale(scale: size, child: child),
          );
        },
      ),
      child: KeyedSubtree(key: ValueKey(scene), child: boxes),
    );
  }

  /// Milliseconds until the site draws no glass of a leaving box any more: its
  /// alpha, a smoothstep of the 2.6 Hz spring, falls to .002 (`gl/stage.ts`).
  static const _gone = 340;

  static double _spring(double t, double hz, double ratio) {
    if (t <= 0) return 0;
    final w = 2 * math.pi * hz;
    if (ratio >= 1) return 1 - (1 + w * t) * math.exp(-w * t);
    final wd = w * math.sqrt(1 - ratio * ratio);
    return 1 -
        math.exp(-ratio * w * t) *
            (math.cos(wd * t) + ratio * w / wd * math.sin(wd * t));
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet(this.on);
  final bool on;

  @override
  Widget build(BuildContext context) {
    final calm = calmOf(context);
    return AnimatedSwitcher(
      duration: Duration(milliseconds: calm ? 140 : 600),
      reverseDuration: Duration(milliseconds: calm ? 140 : 200),
      switchInCurve: calm
          ? Curves.easeOut
          : const Interval(.6, 1, curve: Curves.easeOut),
      layoutBuilder: _layered,
      child: on ? const SimplePage() : const SizedBox.shrink(),
    );
  }
}

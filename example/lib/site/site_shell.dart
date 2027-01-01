// The site: the rows behind, the boxes of the current place, and the bar.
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
        return SiteScope(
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
                      if (simple)
                        const SimplePage()
                      else ...[
                        _Place(scene),
                        const Dock(),
                      ],
                    ],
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
      reverseDuration: Duration(milliseconds: calmOf(context) ? 0 : 320),
      layoutBuilder: (current, previous) => Stack(
        fit: StackFit.expand,
        children: [
          // What leaves can no longer be pressed, read or focused.
          for (final p in previous)
            IgnorePointer(
              child: ExcludeSemantics(child: ExcludeFocus(child: p)),
            ),
          if (current != null) current,
        ],
      ),
      transitionBuilder: (child, animation) => AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (context, child) {
          final v = animation.value;
          return Leaving(
            left: v,
            child: Transform.scale(scale: 0.8 + 0.2 * v, child: child),
          );
        },
      ),
      child: KeyedSubtree(key: ValueKey(scene), child: boxes),
    );
  }
}

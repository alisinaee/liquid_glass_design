// package:flutter/material.dart is deprecated in Flutter >=3.47, but
// Flutter >=3.24 compatibility requires keeping it.
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../data/portfolio_data.dart';

/// Main portfolio view mirroring `res_web`'s Site route.
class SiteView extends StatefulWidget {
  const SiteView({
    super.key,
    required this.onOpenLab,
    required this.onOpenPaper,
  });

  final VoidCallback onOpenLab;
  final VoidCallback onOpenPaper;

  @override
  State<SiteView> createState() => _SiteViewState();
}

class _SiteViewState extends State<SiteView> {
  String _platformFilter = 'All';

  List<String> get _platforms => const <String>[
        'All',
        'Android',
        'iOS',
        'Web',
        'macOS',
      ];

  List<ExperienceItem> get _filteredExperience {
    if (_platformFilter == 'All') {
      return PortfolioData.experience;
    }
    return PortfolioData.experience
        .where((ExperienceItem e) => e.platforms.contains(_platformFilter))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool isWide = MediaQuery.sizeOf(context).width >= 820;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        isWide ? 28 : 16,
        isWide ? 24 : 16,
        isWide ? 28 : 16,
        112,
      ),
      children: <Widget>[
        _HeroCard(
          theme: theme,
          isWide: isWide,
          onOpenLab: widget.onOpenLab,
          onOpenPaper: widget.onOpenPaper,
        ),
        const SizedBox(height: 20),
        _SectionCard(
          title: 'About',
          subtitle: PortfolioData.profile.place,
          child: Text(
            PortfolioData.aboutSummary,
            style: theme.typography.body.copyWith(
              color: theme.colors.secondaryLabel,
              height: 1.55,
            ),
          ),
        ),
        const SizedBox(height: 20),
        _SectionCard(
          title: 'pub.dev Packages',
          subtitle: '${PortfolioData.packages.length} published',
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              for (final PackageItem pkg in PortfolioData.packages)
                SizedBox(
                  width: isWide ? 340 : double.infinity,
                  child: _PackageCard(pkg: pkg),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _SectionCard(
          title: 'Work',
          subtitle: '${_filteredExperience.length} roles & shipped apps',
          trailing: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              for (final String p in _platforms)
                GestureDetector(
                  onTap: () => setState(() => _platformFilter = p),
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: _platformFilter == p
                          ? theme.colors.sky.plate
                          : theme.colors.separator.withValues(alpha: 0.25),
                      shape: SuperellipseBorder(radius: theme.radii.pill),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      child: Text(
                        p,
                        style: theme.typography.caption1.copyWith(
                          fontWeight: FontWeight.w600,
                          color: _platformFilter == p
                              ? const Color(0xFFFFFFFF)
                              : theme.colors.label,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          child: Column(
            children: <Widget>[
              for (final ExperienceItem item in _filteredExperience)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ExperienceTile(item: item),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _SectionCard(
          title: 'Open-Source Projects',
          subtitle: '${PortfolioData.projects.length} featured repos',
          child: Column(
            children: <Widget>[
              for (final ProjectItem proj in PortfolioData.projects)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ProjectTile(proj: proj),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _SectionCard(
          title: 'Skills',
          subtitle: '${PortfolioData.skills.length} domains',
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              for (final SkillGroup group in PortfolioData.skills)
                SizedBox(
                  width: isWide ? 280 : double.infinity,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: theme.colors.elevatedBackground
                          .withValues(alpha: 0.55),
                      shape: SuperellipseBorder(
                        radius: theme.radii.row,
                        side: BorderSide(
                          color: theme.colors.separator.withValues(alpha: 0.35),
                          width: 0.75,
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  group.name,
                                  style: theme.typography.headline.copyWith(
                                    color: theme.colors.label,
                                  ),
                                ),
                              ),
                              Text(
                                group.note,
                                style: theme.typography.caption1.copyWith(
                                  color: theme.colors.sky.line,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: <Widget>[
                              for (final String skill in group.items.take(8))
                                DecoratedBox(
                                  decoration: ShapeDecoration(
                                    color: theme.colors.separator
                                        .withValues(alpha: 0.22),
                                    shape: SuperellipseBorder(
                                      radius: theme.radii.chip,
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    child: Text(
                                      skill,
                                      style: theme.typography.caption2.copyWith(
                                        color: theme.colors.secondaryLabel,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _SectionCard(
          title: 'Contact',
          subtitle: PortfolioData.contactEmail,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                PortfolioData.contactHeadline,
                style: theme.typography.title2.copyWith(
                  color: theme.colors.label,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                PortfolioData.contactText,
                style: theme.typography.body.copyWith(
                  color: theme.colors.secondaryLabel,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  for (final ContactLink link in PortfolioData.contactLinks)
                    GlassButton(
                      onPressed: () {},
                      child: Text('${link.label} · ${link.note}'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.theme,
    required this.isWide,
    required this.onOpenLab,
    required this.onOpenPaper,
  });

  final AppleThemeData theme;
  final bool isWide;
  final VoidCallback onOpenLab;
  final VoidCallback onOpenPaper;

  @override
  Widget build(BuildContext context) {
    final PortfolioProfile profile = PortfolioData.profile;
    return GlassSurface(
      borderRadius: theme.radii.card,
      padding: EdgeInsets.all(isWide ? 32 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          DecoratedBox(
            decoration: ShapeDecoration(
              color: theme.colors.green.plate.withValues(alpha: 0.2),
              shape: SuperellipseBorder(radius: theme.radii.pill),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              child: Text(
                profile.status,
                style: theme.typography.caption1.copyWith(
                  color: theme.colors.green.line,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            profile.name,
            style: theme.typography.largeTitle.copyWith(
              fontSize: isWide ? 44 : 34,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.8,
              color: theme.colors.label,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${profile.role} · ${profile.role2}',
            style: theme.typography.title3.copyWith(
              color: theme.colors.sky.line,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            profile.intro,
            style: theme.typography.body.copyWith(
              color: theme.colors.secondaryLabel,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              GlassButton(
                variant: GlassButtonVariant.prominent,
                onPressed: onOpenLab,
                child: const Text('Open Glass Inspector'),
              ),
              GlassButton(
                onPressed: onOpenPaper,
                child: const Text('Editorial Resume'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    return GlassSurface(
      borderRadius: theme.radii.card,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: theme.typography.title2.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colors.label,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: theme.typography.caption1.copyWith(
                      color: theme.colors.secondaryLabel,
                    ),
                  ),
                ],
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _PackageCard extends StatelessWidget {
  const _PackageCard({required this.pkg});

  final PackageItem pkg;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: theme.colors.elevatedBackground.withValues(alpha: 0.55),
        shape: SuperellipseBorder(
          radius: theme.radii.row,
          side: BorderSide(
            color: theme.colors.separator.withValues(alpha: 0.35),
            width: 0.75,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    pkg.name,
                    style: theme.typography.headline.copyWith(
                      color: theme.colors.label,
                    ),
                  ),
                ),
                Text(
                  pkg.score,
                  style: theme.typography.caption1.copyWith(
                    color: theme.colors.green.line,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'v${pkg.version} · ${pkg.downloads} dl/30d',
              style: theme.typography.caption2.copyWith(
                color: theme.colors.secondaryLabel,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              pkg.what,
              style: theme.typography.subheadline.copyWith(
                color: theme.colors.label,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              pkg.install,
              style: theme.typography.caption1.copyWith(
                color: theme.colors.sky.line,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExperienceTile extends StatelessWidget {
  const _ExperienceTile({required this.item});

  final ExperienceItem item;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: theme.colors.elevatedBackground.withValues(alpha: 0.48),
        shape: SuperellipseBorder(
          radius: theme.radii.row,
          side: BorderSide(
            color: theme.colors.separator.withValues(alpha: 0.3),
            width: 0.75,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Text(
                  item.name,
                  style: theme.typography.headline.copyWith(
                    color: theme.colors.label,
                  ),
                ),
                Text(
                  '· ${item.company}',
                  style: theme.typography.footnote.copyWith(
                    color: theme.colors.secondaryLabel,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              '${item.role} · ${item.period}',
              style: theme.typography.caption1.copyWith(
                color: theme.colors.sky.line,
              ),
            ),
            if (item.summary.isNotEmpty) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                item.summary,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.typography.subheadline.copyWith(
                  color: theme.colors.secondaryLabel,
                  height: 1.45,
                ),
              ),
            ],
            if (item.platforms.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: <Widget>[
                  for (final String p in item.platforms)
                    Text(
                      p,
                      style: theme.typography.caption2.copyWith(
                        color: theme.colors.secondaryLabel,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProjectTile extends StatelessWidget {
  const _ProjectTile({required this.proj});

  final ProjectItem proj;

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: theme.colors.elevatedBackground.withValues(alpha: 0.48),
        shape: SuperellipseBorder(
          radius: theme.radii.row,
          side: BorderSide(
            color: theme.colors.separator.withValues(alpha: 0.3),
            width: 0.75,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    proj.name,
                    style: theme.typography.headline.copyWith(
                      color: theme.colors.label,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    proj.what,
                    style: theme.typography.subheadline.copyWith(
                      color: theme.colors.secondaryLabel,
                    ),
                  ),
                ],
              ),
            ),
            if (proj.stars > 0)
              Text(
                '★ ${proj.stars}',
                style: theme.typography.caption1.copyWith(
                  color: theme.colors.amber.line,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

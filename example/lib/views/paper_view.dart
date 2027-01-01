// package:flutter/material.dart is deprecated in Flutter >=3.47, but
// Flutter >=3.24 compatibility requires keeping it.
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../data/portfolio_data.dart';

/// Editorial / printable resume view mirroring `res_web/print.html` &
/// `simple.html`.
class PaperView extends StatelessWidget {
  const PaperView({super.key});

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool isWide = MediaQuery.sizeOf(context).width >= 820;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        isWide ? 36 : 16,
        24,
        isWide ? 36 : 16,
        112,
      ),
      children: <Widget>[
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: const Color(0xFFFAFAFC),
                shape: SuperellipseBorder(
                  radius: 16,
                  side: const BorderSide(color: Color(0x22000000)),
                ),
                shadows: const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x40000000),
                    blurRadius: 32,
                    offset: Offset(0, 14),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.all(isWide ? 40 : 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      PortfolioData.profile.name,
                      style: theme.typography.largeTitle.copyWith(
                        color: const Color(0xFF0A0A0B),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${PortfolioData.profile.role} · ${PortfolioData.profile.role2} · ${PortfolioData.profile.place}',
                      style: theme.typography.subheadline.copyWith(
                        color: const Color(0xFF3F3F46),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      PortfolioData.contactEmail,
                      style: theme.typography.footnote.copyWith(
                        color: const Color(0xFF0070E0),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const ColoredBox(
                      color: Color(0xFFD4D4D8),
                      child: SizedBox(height: 1, width: double.infinity),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'SUMMARY',
                      style: theme.typography.caption1.copyWith(
                        color: const Color(0xFF52525B),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      PortfolioData.aboutSummary,
                      style: theme.typography.subheadline.copyWith(
                        color: const Color(0xFF18181B),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'EXPERIENCE',
                      style: theme.typography.caption1.copyWith(
                        color: const Color(0xFF52525B),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final ExperienceItem item
                        in PortfolioData.experience.take(8))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    '${item.name} — ${item.company}',
                                    style: theme.typography.headline.copyWith(
                                      color: const Color(0xFF0A0A0B),
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                Text(
                                  item.period,
                                  style: theme.typography.caption2.copyWith(
                                    color: const Color(0xFF52525B),
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              item.role,
                              style: theme.typography.caption1.copyWith(
                                color: const Color(0xFF0070E0),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (item.summary.isNotEmpty)
                              Text(
                                item.summary,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.typography.footnote.copyWith(
                                  color: const Color(0xFF27272A),
                                ),
                              ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 12),
                    Text(
                      'PUBLISHED PACKAGES',
                      style: theme.typography.caption1.copyWith(
                        color: const Color(0xFF52525B),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 6),
                    for (final PackageItem pkg in PortfolioData.packages)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          '• ${pkg.name} (v${pkg.version}, ${pkg.score}) — ${pkg.what}',
                          style: theme.typography.footnote.copyWith(
                            color: const Color(0xFF18181B),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

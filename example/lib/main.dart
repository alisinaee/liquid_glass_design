// package:flutter/material.dart is deprecated in Flutter >=3.47, but
// Flutter >=3.24 compatibility requires keeping it.
// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import 'views/lab_view.dart';
import 'views/paper_view.dart';
import 'views/playground_view.dart';
import 'views/site_view.dart';

void main() {
  runApp(const PortfolioGlassApp());
}

/// Interactive Flutter portfolio showcase of `alisinaee.github.io` powered by
/// `liquid_glass_design`.
class PortfolioGlassApp extends StatefulWidget {
  const PortfolioGlassApp({super.key});

  @override
  State<PortfolioGlassApp> createState() => _PortfolioGlassAppState();
}

class _PortfolioGlassAppState extends State<PortfolioGlassApp> {
  int _tab = 0;
  bool _darkMode = true;
  bool _sidebarCollapsed = false;
  GlassRendererTier _tier = GlassRendererTier.fastFallback;
  GlassOpticalSpec _spec = GlassOpticalSpec.resWebDefault;

  @override
  Widget build(BuildContext context) {
    final GlassTierPolicy policy = GlassTierPolicy(forcedTier: _tier);
    final AppleThemeData theme = (_darkMode
            ? AppleThemeData.resWeb(tierPolicy: policy)
            : AppleThemeData.light(tierPolicy: policy))
        .copyWith(glass: _spec);

    return AppleTheme(
      data: theme,
      child: MaterialApp(
        title: 'Ali Sinaee — liquid_glass_design Portfolio',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: theme.brightness,
          scaffoldBackgroundColor: theme.colors.systemBackground,
          useMaterial3: true,
        ),
        home: _PortfolioShell(
          tab: _tab,
          onTabChanged: (int idx) => setState(() => _tab = idx),
          darkMode: _darkMode,
          onDarkModeChanged: (bool v) => setState(() => _darkMode = v),
          sidebarCollapsed: _sidebarCollapsed,
          onToggleSidebar: () =>
              setState(() => _sidebarCollapsed = !_sidebarCollapsed),
          tier: _tier,
          onTierChanged: (GlassRendererTier t) => setState(() => _tier = t),
          spec: _spec,
          onSpecChanged: (GlassOpticalSpec s) => setState(() => _spec = s),
        ),
      ),
    );
  }
}

class _PortfolioShell extends StatelessWidget {
  const _PortfolioShell({
    required this.tab,
    required this.onTabChanged,
    required this.darkMode,
    required this.onDarkModeChanged,
    required this.sidebarCollapsed,
    required this.onToggleSidebar,
    required this.tier,
    required this.onTierChanged,
    required this.spec,
    required this.onSpecChanged,
  });

  final int tab;
  final ValueChanged<int> onTabChanged;
  final bool darkMode;
  final ValueChanged<bool> onDarkModeChanged;
  final bool sidebarCollapsed;
  final VoidCallback onToggleSidebar;
  final GlassRendererTier tier;
  final ValueChanged<GlassRendererTier> onTierChanged;
  final GlassOpticalSpec spec;
  final ValueChanged<GlassOpticalSpec> onSpecChanged;

  static const List<GlassTabItem> _tabs = <GlassTabItem>[
    GlassTabItem(label: 'Site', icon: Icon(Icons.person_outline_rounded)),
    GlassTabItem(label: 'Lab', icon: Icon(Icons.tune_rounded)),
    GlassTabItem(label: 'Paper', icon: Icon(Icons.description_outlined)),
    GlassTabItem(label: 'Kit', icon: Icon(Icons.widgets_outlined)),
  ];

  Widget _buildBody() => switch (tab) {
        1 => LabView(
            tier: tier,
            onTierChanged: onTierChanged,
            spec: spec,
            onSpecChanged: onSpecChanged,
            darkMode: darkMode,
            onDarkModeChanged: onDarkModeChanged,
          ),
        2 => const PaperView(),
        3 => const PlaygroundView(),
        _ => SiteView(
            onOpenLab: () => onTabChanged(1),
            onOpenPaper: () => onTabChanged(2),
          ),
      };

  @override
  Widget build(BuildContext context) {
    final AppleThemeData theme = AppleTheme.of(context);
    final bool isDesktop = MediaQuery.sizeOf(context).width >= 960;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          _AmbientBackdrop(darkMode: darkMode),
          SafeArea(
            child: isDesktop
                ? GlassSplitView(
                    sidebarCollapsed: sidebarCollapsed,
                    sidebar: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
                          'Ali Sinaee',
                          style: theme.typography.headline.copyWith(
                            color: theme.colors.label,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'liquid_glass_design showcase',
                          style: theme.typography.caption1.copyWith(
                            color: theme.colors.secondaryLabel,
                          ),
                        ),
                        const SizedBox(height: 18),
                        for (int i = 0; i < _tabs.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: GlassButton(
                              variant: tab == i
                                  ? GlassButtonVariant.prominent
                                  : GlassButtonVariant.regular,
                              onPressed: () => onTabChanged(i),
                              child: Row(
                                children: <Widget>[
                                  _tabs[i].icon,
                                  const SizedBox(width: 8),
                                  Text(_tabs[i].label),
                                ],
                              ),
                            ),
                          ),
                        const Spacer(),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                darkMode ? 'Dark' : 'Light',
                                style: theme.typography.caption1.copyWith(
                                  color: theme.colors.secondaryLabel,
                                ),
                              ),
                            ),
                            GlassSwitch(
                              value: darkMode,
                              onChanged: onDarkModeChanged,
                            ),
                          ],
                        ),
                      ],
                    ),
                    detail: Column(
                      children: <Widget>[
                        GlassNavigationBar(
                          leading: GlassButton(
                            variant: GlassButtonVariant.icon,
                            semanticsLabel: 'Toggle sidebar',
                            onPressed: onToggleSidebar,
                            child: const Icon(Icons.menu_rounded),
                          ),
                          title: Text(_tabs[tab].label),
                          trailing: Text(
                            tier.name,
                            style: theme.typography.caption1.copyWith(
                              color: theme.colors.sky.line,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Expanded(child: _buildBody()),
                      ],
                    ),
                  )
                : Stack(
                    children: <Widget>[
                      _buildBody(),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: GlassTabBar(
                            items: _tabs,
                            currentIndex: tab,
                            onTap: onTabChanged,
                            searchIcon: Icon(
                              darkMode
                                  ? Icons.light_mode_rounded
                                  : Icons.dark_mode_rounded,
                            ),
                            searchSemanticsLabel: 'Toggle theme',
                            onSearchTap: () => onDarkModeChanged(!darkMode),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _AmbientBackdrop extends StatelessWidget {
  const _AmbientBackdrop({required this.darkMode});

  final bool darkMode;

  @override
  Widget build(BuildContext context) {
    final Color base =
        darkMode ? const Color(0xFF09090A) : const Color(0xFFF3F5FA);
    final Color orb1 =
        darkMode ? const Color(0x550A84FF) : const Color(0x4438BDF8);
    final Color orb2 =
        darkMode ? const Color(0x50A550F0) : const Color(0x3DA78BFA);
    final Color orb3 =
        darkMode ? const Color(0x382BB856) : const Color(0x3034D399);

    return ColoredBox(
      color: base,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Positioned(
            top: -140,
            left: -100,
            child: _GlowOrb(color: orb1, size: 460),
          ),
          Positioned(
            top: 80,
            right: -120,
            child: _GlowOrb(color: orb2, size: 420),
          ),
          Positioned(
            bottom: -140,
            left: 160,
            child: _GlowOrb(color: orb3, size: 400),
          ),
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: <Color>[
              color,
              color.withValues(alpha: 0.0),
            ],
          ),
        ),
      ),
    );
  }
}

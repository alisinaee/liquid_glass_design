import 'package:flutter/material.dart';
import 'package:liquid_glass_design/liquid_glass_design.dart';

import '../entry.dart';

Color _ink(BuildContext context) => AppleTheme.of(context).colors.label;

Widget _search(BuildContext context) =>
    const GlassSearchBar(placeholder: 'Search songs');

Widget _field(BuildContext context) => GlassTextField(
  placeholder: 'Name',
  prefix: Icon(Icons.person_outline_rounded, size: 20, color: _ink(context)),
);

Widget _card(BuildContext context) {
  final AppleThemeData theme = AppleTheme.of(context);
  return GlassCard(
    onPressed: () {},
    child: Row(
      children: <Widget>[
        Icon(
          Icons.wb_twilight_rounded,
          size: 36,
          color: theme.colors.amber.line,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                'Sunset',
                style: theme.typography.headline.copyWith(color: _ink(context)),
              ),
              Text(
                'Today at 17:04',
                style: theme.typography.footnote.copyWith(
                  color: theme.colors.secondaryLabel,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _list(BuildContext context) => Keep<bool>(
  true,
  (BuildContext context, bool wifi, ValueChanged<bool> set) => GlassListSection(
    children: <Widget>[
      GlassListTile(
        title: 'Wi-Fi',
        leading: const Icon(Icons.wifi_rounded),
        trailing: GlassSwitch(
          value: wifi,
          onChanged: set,
          semanticsLabel: 'Wi-Fi',
        ),
      ),
      GlassListTile(
        title: 'Bluetooth',
        leading: const Icon(Icons.bluetooth_rounded),
        trailing: const Text('On'),
        showChevron: true,
        onTap: () {},
      ),
      GlassListTile(
        title: 'Hotspot',
        subtitle: 'Off',
        leading: const Icon(Icons.wifi_tethering_rounded),
        showChevron: true,
        onTap: () {},
      ),
    ],
  ),
);

final List<Demo> inputEntries = <Demo>[
  Demo(
    slug: 'search-bar',
    height: 50,
    shotWidth: 300,
    demo: _search,
    width: 300,
  ),
  Demo(
    slug: 'text-field',
    height: 70,
    shotWidth: 280,
    demo: _field,
    width: 280,
    states: <(String, WidgetBuilder)>[
      (
        'With an error',
        (BuildContext context) => const GlassTextField(
          placeholder: 'Email',
          errorText: 'Enter an email address.',
        ),
      ),
      (
        'Disabled',
        (BuildContext context) =>
            const GlassTextField(placeholder: 'Not yet', enabled: false),
      ),
    ],
  ),
  Demo(slug: 'card', height: 90, shotWidth: 280, demo: _card, width: 280),
  Demo(slug: 'list', height: 200, shotWidth: 300, demo: _list, width: 300),
];

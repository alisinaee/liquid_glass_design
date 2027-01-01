import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

const String repository = 'https://github.com/alisinaee/liquid_glass_design';
const String pubPage = 'https://pub.dev/packages/liquid_glass_design';

/// Opens an address outside the site.
Future<void> openLink(String url) => launchUrl(Uri.parse(url));

/// Opens the portfolio that lies beside the catalog, or the one online from elsewhere.
Future<void> openPortfolio() => launchUrl(
  kIsWeb
      ? Uri.base.resolve('portfolio/')
      : Uri.parse('https://alisinaee.github.io/liquid_glass_design/portfolio/'),
  webOnlyWindowName: '_self',
);

/// The way from one page to another.
abstract class SiteRouting {
  /// The address of the page that is shown.
  Uri get location;

  /// Opens the page at [address].
  void go(String address);

  /// Writes [address] for the page that is shown, without a new step in the history: for a
  /// page that keeps its state in its address.
  void replace(BuildContext context, String address);

  /// Goes back to the page below.
  void back();

  /// From light to dark and back.
  void toggleTheme();
}

/// Gives every page its [SiteRouting].
class SiteNav extends InheritedWidget {
  const SiteNav({super.key, required this.routing, required super.child});

  final SiteRouting routing;

  static SiteRouting of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SiteNav>()!.routing;

  @override
  bool updateShouldNotify(SiteNav old) => old.routing != routing;
}

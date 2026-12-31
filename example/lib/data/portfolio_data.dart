/// Structured portfolio data ported from `res_web/data/content.json`.
library;

/// Profile header metadata.
class PortfolioProfile {
  const PortfolioProfile({
    required this.name,
    required this.role,
    required this.role2,
    required this.place,
    required this.intro,
    required this.status,
    required this.skills,
  });

  final String name;
  final String role;
  final String role2;
  final String place;
  final String intro;
  final String status;
  final List<String> skills;
}

/// Work experience item.
class ExperienceItem {
  const ExperienceItem({
    required this.name,
    required this.company,
    required this.role,
    required this.type,
    required this.period,
    required this.what,
    required this.summary,
    required this.platforms,
    required this.stores,
  });

  final String name;
  final String company;
  final String role;
  final String type;
  final String period;
  final String what;
  final String summary;
  final List<String> platforms;
  final List<String> stores;
}

/// Open-source project item.
class ProjectItem {
  const ProjectItem({
    required this.name,
    required this.what,
    required this.summary,
    required this.url,
    required this.stars,
    required this.start,
  });

  final String name;
  final String what;
  final String summary;
  final String url;
  final int stars;
  final String start;
}

/// Published pub.dev package item.
class PackageItem {
  const PackageItem({
    required this.name,
    required this.pubName,
    required this.version,
    required this.score,
    required this.downloads,
    required this.install,
    required this.what,
    required this.summary,
    required this.platforms,
  });

  final String name;
  final String pubName;
  final String version;
  final String score;
  final int downloads;
  final String install;
  final String what;
  final String summary;
  final List<String> platforms;
}

/// Categorized skill group.
class SkillGroup {
  const SkillGroup({
    required this.name,
    required this.note,
    required this.items,
  });

  final String name;
  final String note;
  final List<String> items;
}

/// Contact link entry.
class ContactLink {
  const ContactLink({
    required this.label,
    required this.note,
    required this.url,
  });

  final String label;
  final String note;
  final String url;
}

/// Complete static snapshot of Ali Sinaee's portfolio.
abstract final class PortfolioData {
  static const PortfolioProfile profile = PortfolioProfile(
    name: 'Ali Sinaee',
    role: 'Senior Flutter Developer',
    role2: 'AI-Agent Engineer',
    place: 'Tehran, Iran',
    intro:
        'I build production Flutter apps, and the AI-agent tooling that ships them faster.',
    status: 'Open to remote freelance and contract projects',
    skills: <String>[
      'Flutter',
      'Dart',
      'iOS',
      'Android',
      'MCP servers',
      'AI agents'
    ],
  );

  static const String aboutSummary =
      'I build production Flutter apps, and the AI-agent tooling that ships them faster. Since 2017 I have shipped apps for iOS, Android and the web with 2.3M+ installs in total: ToBank, the neobank of Tourism Bank (1.6M+), the school super-app Hamkelasi (360K+), Aban VPN (205K+), Tanin Vahy (122K+), and Home Palette, an AI interior-design app of my own.\n\nRight now I build ToBank SDUI, the next ToBank: 200+ screens that change without an app-store release, on AppStudio Runtime, our Flutter engine. Most of my engineering runs through AI agents, and I build what keeps them reliable: MCP servers, agent skills, validators and evals. I also publish Flutter and Dart packages on pub.dev: LogSpy, flutter_atlas, pubpilot and back_button_handler.';
  static const String contactHeadline =
      'Have a Flutter app or an AI-agent project in mind?';
  static const String contactText =
      'Hire me for remote freelance and contract work: Flutter MVPs, AI features, fintech-grade apps, MCP servers, and AI-agent setup for teams. Email is the fastest way to reach me.';
  static const String contactEmail = 'alisinaiasl@gmail.com';

  static const List<ContactLink> contactLinks = <ContactLink>[
    ContactLink(
        label: 'LinkedIn',
        note: 'in/alisinaee',
        url: 'https://www.linkedin.com/in/alisinaee'),
    ContactLink(
        label: 'GitHub',
        note: '@alisinaee',
        url: 'https://github.com/alisinaee'),
    ContactLink(
        label: 'pub.dev',
        note: 'logspy',
        url: 'https://pub.dev/packages/logspy'),
  ];

  static const List<SkillGroup> skills = <SkillGroup>[
    SkillGroup(name: 'Mobile', note: 'Expert', items: <String>[
      'Flutter',
      'Dart',
      'iOS',
      'Android',
      'Flutter Web',
      'Platform channels',
      'Bluetooth Low Energy',
      'In-app purchases',
      'Push notifications',
      'PWA',
      'App Store and Google Play releases',
      'Desktop apps',
      'iBeacon',
      'REST APIs',
      'Fintech apps',
      'Right-to-left and localization'
    ]),
    SkillGroup(name: 'Native iOS', note: 'Mid-level', items: <String>[
      'Swift and SwiftUI',
      'UIKit',
      'Xcode',
      'Method channels',
      'Plugins in Swift and Objective-C',
      'Face ID and Touch ID',
      'APNs',
      'Universal Links and deep links',
      'Background tasks',
      'Keychain',
      'iOS permissions',
      'Code signing and provisioning',
      'CocoaPods',
      'App Store optimization'
    ]),
    SkillGroup(name: 'AI agents and LLMs', note: 'Daily work', items: <String>[
      'Claude Code',
      'OpenAI Codex',
      'Gemini CLI',
      'Cursor',
      'GitHub Copilot',
      'MCP servers',
      'Agent skills',
      'Subagents',
      'Agent rules',
      'Validators and hooks',
      'Eval harnesses',
      'Prompt engineering',
      'LLM features in apps',
      'Generative AI',
      'Multi-model routing',
      'Sandboxed agents'
    ]),
    SkillGroup(name: 'Architecture', note: 'Expert', items: <String>[
      'Server-driven UI (STAC)',
      'Clean Architecture',
      'Melos monorepo',
      'BLoC',
      'MVVM',
      'MVC',
      'Repository',
      'SOLID',
      'TDD',
      'DDD',
      'Dependency injection',
      'Factory',
      'Observer',
      'Singleton',
      'Builder',
      'Layered',
      'Hexagonal',
      'Scoped Model',
      'DRY',
      'KISS',
      'Separation of concerns',
      'Law of Demeter',
      'Inversion of control',
      'Single level of abstraction'
    ]),
    SkillGroup(
        name: 'State management',
        note: 'Expert',
        items: <String>['BLoC and Cubit', 'GetX', 'Provider', 'Riverpod']),
    SkillGroup(
        name: 'Security and identity',
        note: 'In production',
        items: <String>[
          'OTP and biometrics',
          'End-to-end encryption',
          'Android Keystore',
          'iOS Keychain',
          'WebCrypto',
          'Certificates and PDF signing',
          'Device and session binding',
          'Device integrity checks',
          'Secure storage',
          'Face and video identity checks'
        ]),
    SkillGroup(name: 'Tools and CI/CD', note: 'Daily work', items: <String>[
      'Git',
      'GitHub',
      'GitLab',
      'Bitbucket',
      'Fastlane',
      'Codemagic',
      'Firebase',
      'Sentry',
      'Xcode',
      'Android Studio',
      'VS Code',
      'Postman',
      'Swagger',
      'Jira',
      'Notion',
      'IntelliJ IDEA',
      'Visual Studio',
      'Docker',
      'Google Cloud',
      'App Store Connect',
      'Google Play Console',
      'TestFlight',
      'Firebase App Distribution',
      'Trello',
      'Slack',
      'Playwright',
      'OpenAPI'
    ]),
    SkillGroup(name: 'Design', note: 'Working knowledge', items: <String>[
      'Figma',
      'Adobe XD',
      'User interface design',
      'User experience',
      'After Effects',
      'Premiere Pro'
    ]),
    SkillGroup(
        name: 'Other languages',
        note: 'Working knowledge',
        items: <String>[
          'Swift',
          'Kotlin',
          'Java',
          'Python',
          'Django',
          'PHP',
          'Laravel',
          'Vue.js',
          'SQL and MySQL',
          'C and C++',
          'C#',
          'Go',
          'JavaScript',
          'HTML and CSS',
          'Bash',
          'Fiber (basics)',
          'WPF (basics)',
          'Qt (basics)'
        ]),
    SkillGroup(name: 'Flutter packages', note: 'In production', items: <String>[
      'LogSpy (my own)',
      'flutter_atlas (my own)',
      'pubpilot (my own)',
      'back_button_handler (my own)',
      'flutter_bloc',
      'riverpod',
      'get_it',
      'injectable',
      'dio',
      'retrofit',
      'freezed',
      'json_serializable',
      'go_router',
      'auto_route',
      'hive',
      'sqlite3',
      'grpc',
      'protobuf',
      'rxdart',
      'stomp',
      'in_app_purchase',
      'STAC',
      'hooks_riverpod',
      'flutter_hooks',
      'provider',
      'get',
      'get_storage',
      'shared_preferences',
      'http',
      'dio_smart_retry',
      'flutter_loggy_dio',
      'swagger_parser',
      'json_annotation',
      'freezed_annotation',
      'dart_jsonwebtoken',
      'sqlite3_flutter_libs',
      'path_provider',
      'intl',
      'firebase_core',
      'firebase_messaging',
      'sentry_flutter',
      'mockito'
    ]),
    SkillGroup(
        name: 'UI and device packages',
        note: 'In production',
        items: <String>[
          'flutter_blue_plus',
          'nordic_dfu',
          'just_audio',
          'record',
          'lottie',
          'audioplayers',
          'audio_service',
          'flutter_animate',
          'animations',
          'fl_chart',
          'flutter_svg',
          'cached_network_image',
          'google_fonts',
          'dynamic_color',
          'flutter_adaptive_scaffold',
          'fluentui_system_icons',
          'wolt_modal_sheet',
          'carousel_slider',
          'flutter_slidable',
          'percent_indicator',
          'animated_toggle_switch',
          'easy_refresh',
          'flutter_list_view',
          'pinput',
          'qr_flutter',
          'image_picker',
          'in_app_review',
          'flutter_local_notifications',
          'flutter_foreground_task',
          'background_fetch',
          'background_service',
          'neat_periodic_task',
          'device_info_plus',
          'flutter_displaymode',
          'flutter_easy_permission',
          'flutter_keyboard_visibility',
          'flutter_fgbg',
          'flutter_native_splash',
          'flutter_launcher_icons',
          'flutterwebapp_reload_detector',
          'url_launcher'
        ]),
  ];

  static const List<ExperienceItem> experience = <ExperienceItem>[
    ExperienceItem(
      name: 'ToBank SDUI',
      company: 'Arsham - IPAAM Fintech, Tourism Bank',
      role: 'Senior Flutter Developer',
      type: 'Full-time',
      period: '2026-07 – Present',
      what: 'neobank app with server-driven UI',
      summary:
          'The next ToBank app, built as server-driven UI in AppStudio with an AI-agent workflow of my own. Every screen is a JSON flow that a Flutter runtime turns into native UI, so changes need no app-store release. The source is private.',
      platforms: <String>['Android', 'iOS', 'Web'],
      stores: <String>[],
    ),
    ExperienceItem(
      name: 'AppStudio Runtime',
      company: 'Arsham - IPAAM Fintech, Tourism Bank',
      role: 'Senior Flutter Developer',
      type: 'Full-time',
      period: '2026-10 – Present',
      what: 'server-driven UI in Flutter',
      summary:
          'The core runtime of the next ToBank app: a server-driven UI engine in Flutter that turns JSON into a full banking app for Android, iOS and the web. It is a team project. I build features in the engine, and the screens that run on it. The source is private.',
      platforms: <String>['Android', 'iOS', 'Web'],
      stores: <String>[],
    ),
    ExperienceItem(
      name: 'ToBank',
      company: 'Arsham - IPAAM Fintech, Tourism Bank',
      role: 'Senior Flutter Developer',
      type: 'Full-time',
      period: '2024-10 – Present',
      what: 'Flutter neobank app of Tourism Bank',
      summary:
          'The neobank and virtual branch of Tourism Bank (Bank Gardeshgari), launched in 2021 for Android, iOS and web: account opening, Shetab card transfers, bill payment, top-up, wallet, insurance and loans.',
      platforms: <String>['Android', 'iOS', 'Web'],
      stores: <String>[],
    ),
    ExperienceItem(
      name: 'Home Palette',
      company: 'IDA Company',
      role: 'Senior Flutter Developer',
      type: 'Freelance',
      period: '2024-10 – Present',
      what: 'AI interior-design app in Flutter',
      summary:
          'AI interior-design app: people photograph a room and get realistic redesigns with new furniture, colors, floors and decor.',
      platforms: <String>['Android', 'iOS'],
      stores: <String>[],
    ),
    ExperienceItem(
      name: 'Dusk VPN',
      company: 'Dusk',
      role: 'Senior Flutter Expert and PM',
      type: 'Project',
      period: '2024-06 – 2024-10',
      what: 'Flutter VPN client, Sing-box & Xray',
      summary:
          'Cross-platform VPN client built on the Sing-box and Xray cores, for reaching restricted services fast and privately.',
      platforms: <String>['Windows', 'macOS', 'Linux', 'Android', 'iOS'],
      stores: <String>[],
    ),
    ExperienceItem(
      name: 'Dolphin Tracker',
      company: 'Dolphin Spadana',
      role: 'Senior Flutter Expert',
      type: 'Project',
      period: '2024-04 – 2024-06',
      what: 'GPS fleet tracker app in Flutter',
      summary:
          'Flutter companion app for the Dolphin DC100 fleet GPS tracker (2G/4G): live tracking, BLE setup, sensor details, firmware updates and alerts.',
      platforms: <String>['Android', 'iOS'],
      stores: <String>[],
    ),
    ExperienceItem(
      name: 'Hamkelasi',
      company: 'Rastak Company (Hamkelasi System)',
      role: 'Senior Flutter Expert',
      type: 'Full-time',
      period: '2021-06 – 2024-06',
      what: 'school management app in Flutter',
      summary:
          'School-management super-app for students, parents, teachers and staff: online classes and exams, homework, report cards, discipline records, food and library booking, and in-app messaging.',
      platforms: <String>['Android', 'iOS', 'PWA'],
      stores: <String>[],
    ),
    ExperienceItem(
      name: 'Aban VPN',
      company: 'Aban VPN',
      role: 'Senior Flutter Expert',
      type: 'Project',
      period: '2021-03 – 2021-09',
      what: 'V2Ray VPN app in Flutter',
      summary:
          'Global VPN app with servers in America, Europe and Asia (V2Ray, Shadowsocks, Trojan), no sign-up and a strict no-logging policy.',
      platforms: <String>['Android', 'iOS'],
      stores: <String>[],
    ),
    ExperienceItem(
      name: 'Tanin Vahy',
      company: 'Raimun',
      role: 'Senior Flutter Developer',
      type: 'Full-time',
      period: '2021-03 – 2021-06',
      what: 'Quran audio app in Flutter',
      summary:
          'The first dramatized audio translation of the Holy Quran, recorded with 160+ voice actors, with verse-by-verse Persian translation, search, sharing and an audio player.',
      platforms: <String>['Android', 'iOS'],
      stores: <String>[],
    ),
    ExperienceItem(
      name: 'EPS Man',
      company: 'Entekhab Industrial Group',
      role: 'Senior Flutter Developer',
      type: 'Full-time',
      period: '2020-12 – 2021-03',
      what: 'HR app in Flutter for desktop and web',
      summary:
          'Human-resources management app for a polystyrene company, built with Flutter for Windows, Android, macOS, Linux and the web.',
      platforms: <String>['Windows', 'macOS', 'Linux', 'Android', 'Web'],
      stores: <String>[],
    ),
    ExperienceItem(
      name: 'Radar Tracker',
      company: 'Radar GPS',
      role: 'Senior Flutter Expert',
      type: 'Project',
      period: '2020-06 – 2021-02',
      what: 'vehicle tracking app in Flutter',
      summary:
          'Vehicle tracker app: live location, remote engine cut-off and door lock, statistics, reports and alerts.',
      platforms: <String>['Android', 'iOS'],
      stores: <String>[],
    ),
    ExperienceItem(
      name: 'Zigorat',
      company: 'Niko Dade Majazi Zigorat',
      role: 'Software Engineer',
      type: 'Full-time',
      period: '2020 – 2020',
      what: 'software engineering',
      summary: '',
      platforms: <String>[],
      stores: <String>[],
    ),
    ExperienceItem(
      name: 'ZigZag',
      company: 'Rock Machine Co',
      role: 'Flutter Developer',
      type: '',
      period: '2019-01 – 2020-11',
      what: 'heavy machinery marketplace in Flutter',
      summary:
          'Trade platform for heavy machinery: people browse, buy and sell crushers and other equipment for road construction and mining.',
      platforms: <String>['Android', 'iOS'],
      stores: <String>[],
    ),
    ExperienceItem(
      name: 'Mocatag',
      company: 'mocatag (موکاتگ)',
      role: 'Computer Engineer',
      type: 'Freelance',
      period: '2018-01 – 2020',
      what: 'freelance engineering',
      summary: '',
      platforms: <String>[],
      stores: <String>[],
    ),
    ExperienceItem(
      name: 'Kargozar',
      company: 'Nicode',
      role: 'Flutter Developer',
      type: '',
      period: '2017 – 2019',
      what: 'insurance app in Flutter',
      summary:
          'App that makes insurance tasks easier, with more than 10,000 active users.',
      platforms: <String>['Android', 'iOS'],
      stores: <String>[],
    ),
  ];

  static const List<ProjectItem> projects = <ProjectItem>[
    ProjectItem(
      name: 'Codex Account Manager',
      what: 'Codex account switcher app',
      summary:
          'Desktop app for OpenAI Codex accounts that keeps switching, quota monitoring and automation in one local workflow.',
      url: 'https://github.com/alisinaee/Codex-Account-Manager',
      stars: 13,
      start: '2026-04',
    ),
    ProjectItem(
      name: 'Lightning',
      what: 'multi-network download manager',
      summary:
          'Download manager that combines Wi-Fi, Ethernet, tethering and VPN to fetch one file over every network at once.',
      url: 'https://github.com/alisinaee/Lightning',
      stars: 3,
      start: '2026-10',
    ),
    ProjectItem(
      name: 'Windows Manager',
      what: 'save window layouts on macOS',
      summary:
          'macOS menu bar app that saves how your windows are arranged and puts them back with one click.',
      url: 'https://github.com/alisinaee/windows-manager',
      stars: 0,
      start: '2026-10',
    ),
    ProjectItem(
      name: 'Helm',
      what: 'dashboard for Claude Code projects',
      summary:
          'Live dashboard and job tracker for projects built with Claude Code. People use the GUI; AI agents use the same data through a --json CLI.',
      url: 'https://github.com/alisinaee/helm',
      stars: 0,
      start: '2026-10',
    ),
    ProjectItem(
      name: 'Rashnu',
      what: 'price comparison Chrome extension',
      summary:
          'Chrome side-panel extension that compares prices across shopping sites while you browse.',
      url: 'https://github.com/alisinaee/rashnu',
      stars: 3,
      start: '2026-04',
    ),
  ];

  static const List<PackageItem> packages = <PackageItem>[
    PackageItem(
      name: 'LogSpy',
      pubName: 'logspy',
      version: '1.5.1',
      score: '160/160',
      downloads: 496,
      install: 'flutter pub add logspy',
      what: 'remote debugging and logs for Flutter',
      summary:
          'Remote debugging for Flutter: console, errors, network calls, screens and storage from any device, live in your browser. Includes 14 companion packages for Dio, Talker, Riverpod, Bloc, MCP and CLI.',
      platforms: <String>['Android', 'iOS', 'Web', 'macOS', 'Windows', 'Linux'],
    ),
    PackageItem(
      name: 'flutter_atlas',
      pubName: 'flutter_atlas',
      version: '0.1.0',
      score: '160/160',
      downloads: 0,
      install: 'dart pub global activate flutter_atlas',
      what: 'static architecture map and API explorer for Flutter',
      summary:
          'Scans a Flutter project statically — without running, building or modifying it — and builds an offline HTML studio with screens, navigation, state, API calls, storage, health rules and a 15-tool MCP server. Every fact carries a file:line source link.',
      platforms: <String>['Android', 'iOS', 'macOS', 'Windows', 'Linux'],
    ),
    PackageItem(
      name: 'pubpilot',
      pubName: 'pubpilot',
      version: '0.3.0',
      score: '160/160',
      downloads: 218,
      install: 'dart install pubpilot',
      what: 'pub.dev maintainer CLI and MCP server',
      summary:
          'A command-line tool and MCP server that helps humans, CI and AI agents audit, bump, prepare and safely publish Dart and Flutter packages to pub.dev — including pub workspace and Melos monorepos.',
      platforms: <String>['macOS', 'Windows', 'Linux'],
    ),
    PackageItem(
      name: 'back_button_handler',
      pubName: 'back_button_handler',
      version: '0.2.0',
      score: '160/160',
      downloads: 92,
      install: 'flutter pub add back_button_handler',
      what: 'unified back button handling for Flutter',
      summary:
          'One back behavior for your whole Flutter app. Android system back, iOS edge swipe, browser back and desktop mouse/keyboard back all follow the same rule, with any router.',
      platforms: <String>['Android', 'iOS', 'Web', 'macOS', 'Windows', 'Linux'],
    ),
  ];
}

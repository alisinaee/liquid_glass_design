// The line icons and the marks of stores and sites, drawn from the SVG of the
// website by a small painter: paths, circles, rects and gradients.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'look.dart';

const Map<String, String> kIcons = {
  'menu': r'<path d="M4 16.5 16.5 4M7.5 20 20 7.5"/>',
  'home':
      r'<path d="M4.5 10.8 12 4.500l7.500 6.300v6.400a2.300 2.300 0 0 1-2.300 2.300H6.800a2.300 2.300 0 0 1-2.300-2.300Z"/>',
  'out': r'<path d="M8 16 16.5 7.5M9 7h8v8"/>',
  'back': r'<path d="m14.5 5.5-6.5 6.5 6.5 6.5"/>',
  'next': r'<path d="m9.5 5.5 6.5 6.5-6.5 6.5"/>',
  'go': r'<path d="M5 12h13.500M13 6.500l5.500 5.500-5.500 5.500"/>',
  'close': r'<path d="m7 7 10 10M17 7 7 17"/>',
  'simple': r'<path d="M5 6.500h14M5 12h14M5 17.500h8.500"/>',
  'sun':
      r'<circle cx="12" cy="12" r="3.800"/><path d="M12 3.200v1.800M12 19v1.800M3.200 12H5M19 12h1.800M5.800 5.800 7 7M17 17l1.200 1.200M18.200 5.800 17 7M7 17l-1.200 1.200"/>',
  'moon':
      r'<path d="M19.500 14.200A8 8 0 0 1 9.800 4.500a8 8 0 1 0 9.700 9.700Z"/>',
  'star':
      r'<path fill="currentColor" d="m12 4.2 2.4 4.9 5.4.8-3.9 3.8.9 5.4-4.8-2.6-4.8 2.6.9-5.4-3.9-3.8 5.4-.8Z"/>',
  'about':
      r'<circle cx="12" cy="8.2" r="3.6"/><path d="M4.8 19.6a7.2 7.2 0 0 1 14.4 0"/>',
  'skills':
      r'<path d="m12 4 8.5 4.5L12 13 3.5 8.5Z"/><path d="m3.5 12.6 8.5 4.5 8.5-4.5M3.5 16.5 12 21l8.5-4.5"/>',
  'experience':
      r'<rect x="3.5" y="7.5" width="17" height="12" rx="2.4"/><path d="M9 7.5V6a2 2 0 0 1 2-2h2a2 2 0 0 1 2 2v1.5M3.5 12.8h17"/>',
  'packages':
      r'<path d="m12 3.2 8 4.2v9.2l-8 4.2-8-4.2V7.4Z"/><path d="m4 7.4 8 4.2 8-4.2M12 11.6v9.2"/>',
  'contact':
      r'<rect x="3.5" y="5.5" width="17" height="13" rx="2.4"/><path d="m4.5 7 7.5 6 7.5-6"/>',
  'pin':
      r'<path d="M12 20.8s6.5-5.6 6.5-10.8a6.5 6.5 0 1 0-13 0c0 5.2 6.5 10.8 6.5 10.8Z"/><circle cx="12" cy="10" r="2.2"/>',
  'clock': r'<circle cx="12" cy="12" r="8.2"/><path d="M12 7.5V12l3.2 2"/>',
  'globe':
      r'<circle cx="12" cy="12" r="8.2"/><path d="M3.8 12h16.4M12 3.8a12.5 12.5 0 0 1 0 16.4M12 3.8a12.5 12.5 0 0 0 0 16.4"/>',
  'edu':
      r'<path d="m2.8 9.6 9.2-4.4 9.2 4.4-9.2 4.4Z"/><path d="M6.4 11.4v4.4c0 1.4 2.5 2.7 5.6 2.7s5.6-1.3 5.6-2.7v-4.4M21.2 9.6v5"/>',
  'building':
      r'<rect x="4.5" y="3.5" width="11" height="17" rx="1.6"/><path d="M15.5 9.5h2.5a1.5 1.5 0 0 1 1.5 1.5v9.5H15.5M8.2 7.8h3.6M8.2 11.5h3.6M8.2 15.2h3.6"/>',
  'code':
      r'<path d="m8.2 8.2-4.2 3.8 4.2 3.8M15.8 8.2 20 12l-4.2 3.8M13.5 6l-3 12"/>',
  'spark':
      r'<path d="m12 3.5 1.9 5.6L19.5 11l-5.6 1.9L12 18.5l-1.9-5.6L4.5 11l5.6-1.9Z"/>',
  'phone':
      r'<rect x="6.5" y="3.2" width="11" height="17.6" rx="2.4"/><path d="M10.8 17.4h2.4"/>',
  'cpu':
      r'<rect x="6.5" y="6.5" width="11" height="11" rx="2"/><path d="M10 10h4v4h-4ZM9.5 3.5v3M14.5 3.5v3M9.5 17.5v3M14.5 17.5v3M3.5 9.5h3M3.5 14.5h3M17.5 9.5h3M17.5 14.5h3"/>',
  'apple':
      r'<path d="M12 8c1.300-.8 2.600-1.200 3.900-1.100 2.300.2 3.700 2 3.700 4.600 0 3.900-2.500 8.700-4.900 8.700-1 0-1.700-.6-2.700-.6s-1.700.6-2.700.6c-2.400 0-4.900-4.800-4.900-8.700 0-2.600 1.400-4.400 3.700-4.600C9.400 6.800 10.700 7.200 12 8Z"/><path d="M12 8c0-2.300 1-4 2.900-4.800"/>',
  'brush':
      r'<path d="M19.800 4.200c-1.500-1.200-7.700 4-9.800 7.200l2.600 2.600c3.200-2.100 8.400-8.300 7.200-9.800Z"/><path d="M9 13c-2.300 0-3.300 1.500-3.500 3.300-.1 1.300-.8 2.200-1.700 2.700 3 1.300 7.200.7 7.200-3"/>',
  'layers':
      r'<path d="m12 4 8.5 4.5L12 13 3.5 8.5Z"/><path d="m3.5 12.6 8.5 4.5 8.5-4.5M3.5 16.5 12 21l8.5-4.5"/>',
  'branch':
      r'<circle cx="6.8" cy="6.5" r="2.2"/><circle cx="6.8" cy="17.5" r="2.2"/><circle cx="17.2" cy="9.2" r="2.2"/><path d="M6.8 8.7v6.6M17.2 11.4c0 3.2-3.4 4-10.4 4"/>',
  'wrench':
      r'<path d="M14.6 6.2a4.6 4.6 0 0 0-5.4 5.4L4.2 16.6a2.1 2.1 0 0 0 3 3l5-5a4.6 4.6 0 0 0 5.4-5.4l-2.6 2.6-2.8-.6-.6-2.8Z"/>',
  'pkg':
      r'<path d="m12 3.2 8 4.2v9.2l-8 4.2-8-4.2V7.4Z"/><path d="m4 7.4 8 4.2 8-4.2M12 11.6v9.2"/>',
  'bluetooth': r'<path d="m7.2 7.5 9.6 9L12 20.8V3.2l4.8 4.3-9.6 9"/>',
  'rocket':
      r'<path d="M12 3.5c3.5 2.4 5 6.4 5 10.2l-5 3.6-5-3.6c0-3.8 1.5-7.8 5-10.2Z"/><path d="M7 13.7 4.2 16.5l2.8.8M17 13.7l2.8 2.8-2.8.8M12 17.3v3.2"/><circle cx="12" cy="10" r="1.6"/>',
  'device':
      r'<rect x="3.2" y="5" width="12.6" height="9.600" rx="1.800"/><path d="M6.500 18.800h6M9.500 14.600v4.200"/><rect x="15.200" y="9" width="5.800" height="10.200" rx="1.500"/>',
  'shield':
      r'<path d="M12 3.400 18.800 6v5.300c0 4.300-2.800 7.700-6.800 9.300-4-1.600-6.800-5-6.800-9.300V6Z"/><path d="m9 11.800 2.200 2.200 4-4.200"/>',
  'chart': r'<path d="M5.500 19v-6.500M12 19V5M18.500 19v-9.500"/>',
  'copy':
      r'<rect x="8.5" y="8.5" width="11" height="11" rx="2"/><path d="M5.5 15.5h-1a1.5 1.5 0 0 1-1.5-1.5V5.5A1.5 1.5 0 0 1 4.5 4h8.5a1.5 1.5 0 0 1 1.5 1.5v1"/>',
  'grid':
      r'<rect x="4" y="4" width="6.5" height="6.5" rx="1.6"/><rect x="13.5" y="4" width="6.5" height="6.5" rx="1.6"/><rect x="4" y="13.5" width="6.5" height="6.5" rx="1.6"/><rect x="13.5" y="13.5" width="6.5" height="6.5" rx="1.6"/>',
  'download': r'<path d="M12 4.2v10.2m0 0-3.8-3.8M12 14.4l3.8-3.8M5 18.8h14"/>',
  'save':
      r'<path d="M12 4.200v10.200m0 0-3.800-3.800M12 14.400l3.800-3.800M5 18.800h14"/>',
};

const Map<String, (String, String)> kLogos = {
  'bazaar': (
    '0 0 24 24',
    r'<linearGradient id="c-bazaar" x2="0" y2="1"><stop offset="0.0" stop-color="#a2dd00"/><stop offset="0.5" stop-color="#5bbf21"/><stop offset="1.0" stop-color="#009b4d"/></linearGradient><path fill="url(#c-bazaar)" d="M7.3 6.95C8.5 4.2 9.5 1.2 12 1.2s3.5 3 4.7 5.75c2.1.3 4 .8 5.7 1.45-.3 4-.9 7.3-2.3 9.9-1.6 2.9-4.6 4.5-8.1 4.5s-6.5-1.6-8.1-4.5c-1.4-2.6-2-5.9-2.3-9.9 1.7-.65 3.6-1.15 5.7-1.45Zm2.1-.15c1.7-.1 3.5-.1 5.2 0C13.8 4.8 13.2 3.1 12 3.1S10.2 4.8 9.4 6.8Z"/>',
  ),
  'myket': (
    '0 0 24 24',
    r'<circle cx="12" cy="12" r="12" fill="#0095eb"/><path fill="none" stroke="#fff" stroke-width="2.1" stroke-linecap="round" d="M5.5 15.4v-4.6a3.23 3.23 0 0 1 6.46 0v3.7M11.96 10.8a3.23 3.23 0 0 1 6.46 0v4.6"/><path fill="#fff" d="M8.5 16.9c2 1.45 5 1.45 7 0-1.1 2.5-5.9 2.5-7 0Z"/>',
  ),
  'google-play': (
    '-1.7 0 32 32',
    r'<path fill="#ea4335" d="M13.54 15.28.12 29.34a3.66 3.66 0 0 0 5.33 2.16l15.1-8.6Z"/><path fill="#fbbc04" d="m27.11 12.89-6.53-3.74-7.35 6.45 7.38 7.28 6.48-3.7a3.54 3.54 0 0 0 1.5-4.79 3.62 3.62 0 0 0-1.5-1.5Z"/><path fill="#4285f4" d="M.12 2.66a3.57 3.57 0 0 0-.12.92v24.84a3.57 3.57 0 0 0 .12.92L14 15.64Z"/><path fill="#34a853" d="m13.64 16 6.94-6.85L5.5.51A3.73 3.73 0 0 0 3.63 0 3.64 3.64 0 0 0 .12 2.65Z"/>',
  ),
  'app-store': (
    '0 0 24 24',
    r'<linearGradient id="c-app-store" x2="0" y2="1"><stop offset="0.0" stop-color="#1ac4fb"/><stop offset="1.0" stop-color="#2072f3"/></linearGradient><rect width="24" height="24" rx="5.6" fill="url(#c-app-store)"/><path fill="none" stroke="#fff" stroke-width="2.14" stroke-linecap="round" d="M13.46 5.19 8.16 14.4M10.62 5.19l1.28 2.22"/><path fill="#fff" d="M13.6 8.3 19.1 17.77a1.07 1.07 0 0 1-1.86 1.07L13.04 11.6c-.5-1.1-.3-2.3.56-3.3ZM4.53 13.74h8.6c1 0 1.7.9 1.25 2.14H4.53a1.07 1.07 0 0 1 0-2.14ZM16.78 13.74h2.77a1.07 1.07 0 0 1 0 2.14h-1.53ZM5.74 16.47c.8-.2 1.6 0 2.18.52l-1.08 1.86a1.07 1.07 0 0 1-1.85-1.07Z"/>',
  ),
  'sibapp': (
    '0 0 24 24',
    r'<rect width="24" height="24" rx="5.6" fill="#0344ff"/><path fill="#fff" fill-rule="evenodd" d="M8.85 7.26h6.18a3 3 0 0 1 3 3v6.14a3 3 0 0 1-3 3H8.85a3 3 0 0 1-3-3v-6.14a3 3 0 0 1 3-3Zm1.1 2.69a1.4 1.4 0 0 0-1.4 1.4v3.99a1.4 1.4 0 0 0 1.4 1.4h3.99a1.4 1.4 0 0 0 1.4-1.4v-3.99a1.4 1.4 0 0 0-1.4-1.4ZM11.5 6.2c0-2.2 1.5-3.6 4.2-3.5 0 2.4-1.6 3.7-4.2 3.5Z"/>',
  ),
  'sibche': (
    '0 0 24 24',
    r'<linearGradient id="c-sibche" x2="0" y2="1"><stop offset="0.0" stop-color="#19abf0"/><stop offset="1.0" stop-color="#1e4ff0"/></linearGradient><rect width="24" height="24" rx="5.6" fill="url(#c-sibche)"/><path fill="#fff" d="M16.58 17.78A6.3 6.3 0 1 0 15.16 19.3l-1.42-2.94a2.95 2.95 0 1 1 1.21-2.51c0 1.6.4 2.7 1.63 3.93ZM11.9 6.65c.6-2.05 2.4-3.35 5-3.05-.6 2.1-2.5 3.4-5 3.05Z"/>',
  ),
  'linkedin': (
    '0 0 24 24',
    r'<rect width="24" height="24" rx="5.6" fill="#0a66c2"/><path fill="#fff" d="M18.76 18.76h-2.84v-4.45c0-1.06-.02-2.43-1.48-2.43s-1.71 1.16-1.71 2.35v4.53H9.88V9.6h2.73v1.25h.04a3 3 0 0 1 2.7-1.48c2.88 0 3.41 1.9 3.41 4.36ZM6.67 8.35a1.65 1.65 0 1 1 0-3.3 1.65 1.65 0 0 1 0 3.3Zm1.43 10.41H5.24V9.6H8.1Z"/>',
  ),
  'github': (
    '0 0 24 24',
    r'<path fill="currentColor" d="M12 .297c-6.63 0-12 5.373-12 12 0 5.303 3.438 9.8 8.205 11.385.6.113.82-.258.82-.577 0-.285-.01-1.04-.015-2.04-3.338.724-4.042-1.61-4.042-1.61C4.422 18.07 3.633 17.7 3.633 17.7c-1.087-.744.084-.729.084-.729 1.205.084 1.838 1.236 1.838 1.236 1.07 1.835 2.809 1.305 3.495.998.108-.776.417-1.305.76-1.605-2.665-.3-5.466-1.332-5.466-5.93 0-1.31.465-2.38 1.235-3.22-.135-.303-.54-1.523.105-3.176 0 0 1.005-.322 3.3 1.23.96-.267 1.98-.399 3-.405 1.02.006 2.04.138 3 .405 2.28-1.552 3.285-1.23 3.285-1.23.645 1.653.24 2.873.12 3.176.765.84 1.23 1.91 1.23 3.22 0 4.61-2.805 5.625-5.475 5.92.42.36.81 1.096.81 2.22 0 1.606-.015 2.896-.015 3.286 0 .315.21.69.825.57C20.565 22.092 24 17.592 24 12.297c0-6.627-5.373-12-12-12"/>',
  ),
  'pub': (
    '0 0 24 24',
    r'<rect width="24" height="24" rx="5.6" fill="#0175c2"/><path fill="#fff" transform="translate(4 4) scale(.6667)" d="M4.105 4.105S9.158 1.58 11.684.316a3.079 3.079 0 0 1 1.481-.315c.766.047 1.677.788 1.677.788L24 9.948v9.789h-4.263V24H9.789l-9-9C.303 14.5 0 13.795 0 13.105c0-.319.18-.818.316-1.105l3.789-7.895Zm.679.679v11.787c.002.543.021 1.024.498 1.508L10.204 23h8.533v-4.263L4.784 4.784Zm12.055-.678c-.899-.896-1.809-1.78-2.74-2.643-.302-.267-.567-.468-1.07-.462-.37.014-.87.195-.87.195L6.341 4.105l10.498.001Z"/>',
  ),
  'telegram': (
    '0 0 24 24',
    r'<linearGradient id="c-telegram" x2="0" y2="1"><stop offset="0.0" stop-color="#37bbfe"/><stop offset="1.0" stop-color="#007dbb"/></linearGradient><rect width="24" height="24" rx="5.6" fill="url(#c-telegram)"/><path fill="#fff" d="M16.9 7.2c.1 0 .32.03.47.14.1.09.15.2.17.33.02.09.04.3.02.47-.18 1.9-.96 6.5-1.36 8.63-.17.9-.5 1.2-.82 1.23-.7.06-1.23-.46-1.9-.9-1.06-.7-1.65-1.13-2.68-1.8-1.19-.79-.42-1.22.26-1.92.18-.18 3.24-2.97 3.3-3.22.01-.04.02-.16-.05-.22-.07-.06-.18-.04-.25-.02-.11.02-1.8 1.14-5.07 3.34-.48.33-.91.49-1.3.48-.43-.01-1.25-.24-1.86-.44-.75-.24-1.35-.37-1.3-.79.03-.22.33-.44.9-.66 3.5-1.53 5.83-2.53 7-3.02 3.33-1.38 4.02-1.62 4.47-1.63Z"/>',
  ),
  'phone': (
    '0 0 24 24',
    r'<linearGradient id="c-phone" x2="0" y2="1"><stop offset="0.0" stop-color="#5fdd72"/><stop offset="1.0" stop-color="#23b83c"/></linearGradient><rect width="24" height="24" rx="5.6" fill="url(#c-phone)"/><path fill="#fff" d="M7.7 5.2h1.9c.4 0 .75.25.9.6l.95 2.35c.15.4.05.85-.3 1.1l-1.2.95a9.7 9.7 0 0 0 3.85 3.85l.95-1.2c.25-.35.7-.45 1.1-.3l2.35.95c.35.15.6.5.6.9v1.9c0 1.25-1 2.2-2.2 2.1C10.5 18 6 13.5 5.6 7.4 5.5 6.2 6.45 5.2 7.7 5.2Z"/>',
  ),
  'mail': (
    '0 0 24 24',
    r'<linearGradient id="c-mail" x2="0" y2="1"><stop offset="0.0" stop-color="#1fb6ff"/><stop offset="1.0" stop-color="#1b6ff5"/></linearGradient><rect width="24" height="24" rx="5.6" fill="url(#c-mail)"/><path fill="#fff" d="M4.7 7.3c.3-.2.7-.3 1.1-.3h12.4c.4 0 .8.1 1.1.3l-6.35 5.5c-.55.45-1.35.45-1.9 0ZM4 8.4l4.7 4.05L4 16.5V8.4Zm16 0v8.1l-4.7-4.05ZM9.7 13.3l.4.35c1.1.95 2.7.95 3.8 0l.4-.35 4.8 4.2c-.25.15-.55.2-.9.2H5.8c-.35 0-.65-.05-.9-.2Z"/>',
  ),
  'pdf': (
    '0 0 24 24',
    r'<linearGradient id="c-pdf" x2="0" y2="1"><stop offset="0.0" stop-color="#ff5a4f"/><stop offset="1.0" stop-color="#e02a21"/></linearGradient><rect width="24" height="24" rx="5.6" fill="url(#c-pdf)"/><path fill="#fff" d="M8.3 4.5h4.7v3.6c0 .8.6 1.4 1.4 1.4H18v8.4c0 .9-.7 1.6-1.6 1.6H8.3c-.9 0-1.6-.7-1.6-1.6V6.1c0-.9.7-1.6 1.6-1.6Zm6 .3 3.4 3.4h-3.1a.3.3 0 0 1-.3-.3Z"/><path stroke="#e8382f" stroke-width="1.3" stroke-linecap="round" d="M9.4 12.7h5.9M9.4 15.7h3.9"/>',
  ),
  'store': (
    '0 0 24 24',
    r'<linearGradient id="c-store" x2="0" y2="1"><stop offset="0.0" stop-color="#8e8e93"/><stop offset="1.0" stop-color="#636366"/></linearGradient><rect width="24" height="24" rx="5.6" fill="url(#c-store)"/><path fill="#fff" d="M7 9.2h10l-.6 7.6c-.05.7-.6 1.2-1.3 1.2H8.9c-.7 0-1.25-.5-1.3-1.2Z"/><path fill="none" stroke="#fff" stroke-width="1.5" stroke-linecap="round" d="M9.5 9V8a2.5 2.5 0 0 1 5 0v1"/>',
  ),
};

// ------------------------------------------------------------------ path data

final _token = RegExp(r'[A-Za-z]|[-+]?(?:\d*\.\d+|\d+\.?)(?:[eE][-+]?\d+)?');

/// A minimal reader of SVG path data: M L H V C S Q A Z, absolute and relative.
Path parsePath(String d) {
  final path = Path();
  final t = _token.allMatches(d).map((m) => m[0]!).toList();
  var i = 0;
  var cmd = 'M';
  var at = Offset.zero, start = Offset.zero;
  Offset? control;
  bool more() => i < t.length && !RegExp(r'^[A-Za-z]$').hasMatch(t[i]);
  double num_() => double.parse(t[i++]);
  // The two flags of an arc may be written without a space.
  bool flag() {
    final s = t[i];
    if (s.length > 1 && (s[0] == '0' || s[0] == '1') && s[1] != '.') {
      t[i] = s.substring(1);
      return s[0] == '1';
    }
    i++;
    return s == '1';
  }

  while (i < t.length) {
    if (!more()) cmd = t[i++];
    final rel = cmd == cmd.toLowerCase();
    Offset point() {
      final p = Offset(num_(), num_());
      return rel ? at + p : p;
    }

    switch (cmd.toUpperCase()) {
      case 'M':
        at = start = point();
        path.moveTo(at.dx, at.dy);
        cmd = rel ? 'l' : 'L';
        control = null;
      case 'L':
        at = point();
        path.lineTo(at.dx, at.dy);
        control = null;
      case 'H':
        final x = num_();
        at = Offset(rel ? at.dx + x : x, at.dy);
        path.lineTo(at.dx, at.dy);
        control = null;
      case 'V':
        final y = num_();
        at = Offset(at.dx, rel ? at.dy + y : y);
        path.lineTo(at.dx, at.dy);
        control = null;
      case 'C':
        final a = point(), b = point(), end = point();
        path.cubicTo(a.dx, a.dy, b.dx, b.dy, end.dx, end.dy);
        control = b;
        at = end;
      case 'S':
        final a = control == null ? at : at * 2 - control;
        final b = point(), end = point();
        path.cubicTo(a.dx, a.dy, b.dx, b.dy, end.dx, end.dy);
        control = b;
        at = end;
      case 'Q':
        final a = point(), end = point();
        path.quadraticBezierTo(a.dx, a.dy, end.dx, end.dy);
        at = end;
        control = null;
      case 'A':
        final rx = num_(), ry = num_(), turn = num_();
        final large = flag(), sweep = flag();
        at = point();
        path.arcToPoint(
          at,
          radius: Radius.elliptical(rx, ry),
          rotation: turn,
          largeArc: large,
          clockwise: sweep,
        );
        control = null;
      case 'Z':
        path.close();
        at = start;
        control = null;
      default:
        i++;
    }
  }
  return path;
}

// -------------------------------------------------------------------- drawing

class _Shape {
  _Shape(this.path, this.attrs);
  final Path path;
  final Map<String, String> attrs;
}

class _Art {
  _Art(String svg) {
    final element = RegExp(r'<(\w+)([^>]*?)/?>');
    final attr = RegExp(r'([\w-]+)="([^"]*)"');
    String? gradient;
    for (final m in element.allMatches(svg)) {
      final a = {for (final x in attr.allMatches(m[2]!)) x[1]!: x[2]!};
      double v(String k) => double.tryParse(a[k] ?? '') ?? 0;
      Path? path;
      switch (m[1]) {
        case 'linearGradient':
          gradient = a['id'];
          gradients[gradient!] = (
            Alignment.topLeft,
            Alignment(v('x2') * 2 - 1, v('y2') * 2 - 1),
            <Color>[],
            <double>[],
          );
        case 'stop':
          gradients[gradient]!.$3.add(_color(a['stop-color']!)!);
          gradients[gradient]!.$4.add(v('offset'));
        case 'path':
          path = parsePath(a['d']!);
          if (a['fill-rule'] == 'evenodd') path.fillType = PathFillType.evenOdd;
        case 'circle':
          path = Path()
            ..addOval(
              Rect.fromCircle(center: Offset(v('cx'), v('cy')), radius: v('r')),
            );
        case 'rect':
          path = Path()
            ..addRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTWH(v('x'), v('y'), v('width'), v('height')),
                Radius.circular(v('rx')),
              ),
            );
      }
      if (path == null) continue;
      final move = RegExp(
        r'translate\(([\d.]+) ([\d.]+)\) scale\(([\d.]+)\)',
      ).firstMatch(a['transform'] ?? '');
      if (move != null) {
        final k = double.parse(move[3]!);
        final dx = double.parse(move[1]!), dy = double.parse(move[2]!);
        path = path.transform(
          Matrix4.translationValues(
            dx,
            dy,
            0,
          ).multiplied(Matrix4.diagonal3Values(k, k, 1)).storage,
        );
      }
      shapes.add(_Shape(path, a));
    }
  }

  final List<_Shape> shapes = [];
  final Map<String, (Alignment, Alignment, List<Color>, List<double>)>
  gradients = {};

  static final _cache = <String, _Art>{};
  static _Art of(String svg) => _cache.putIfAbsent(svg, () => _Art(svg));

  static Color? _color(String s) {
    if (!s.startsWith('#')) return null;
    var h = s.substring(1);
    if (h.length == 3) h = h.split('').map((c) => '$c$c').join();
    return Color(0xFF000000 | int.parse(h, radix: 16));
  }
}

class _SvgPainter extends CustomPainter {
  _SvgPainter(
    this.art,
    this.box,
    this.color,
    this.line,
    this.stroke,
    this.shadow,
  );

  final _Art art;
  final Rect box;
  final Color color;

  /// True for a line drawing, false for a mark with its own fills.
  final bool line;
  final double stroke;
  final bool shadow;

  @override
  void paint(Canvas canvas, Size size) {
    final k = math.min(size.width / box.width, size.height / box.height);
    canvas.translate(
      (size.width - box.width * k) / 2,
      (size.height - box.height * k) / 2,
    );
    canvas.scale(k);
    canvas.translate(-box.left, -box.top);
    for (final s in art.shapes) {
      if (line) {
        final paint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = color;
        if (shadow) {
          canvas.drawPath(
            s.path,
            Paint.from(paint)
              ..color = const Color(0x8C000000)
              ..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.9 / k),
          );
        }
        if (s.attrs['fill'] == 'currentColor') {
          canvas.drawPath(s.path, Paint()..color = color);
        }
        canvas.drawPath(s.path, paint);
        continue;
      }
      final fill = s.attrs['fill'] ?? (s.attrs['stroke'] == null ? '' : 'none');
      if (fill != 'none') {
        final paint = Paint()..color = _Art._color(fill) ?? color;
        final ref = RegExp(r'url\(#(.*)\)').firstMatch(fill);
        if (ref != null) {
          final g = art.gradients[ref[1]]!;
          paint
            ..color = const Color(0xFF000000)
            ..shader = LinearGradient(
              begin: g.$1,
              end: g.$2 == Alignment.bottomLeft ? Alignment.bottomLeft : g.$2,
              colors: g.$3,
              stops: g.$4,
            ).createShader(s.path.getBounds());
        }
        canvas.drawPath(s.path, paint);
      }
      final edge = _Art._color(s.attrs['stroke'] ?? '');
      if (edge != null) {
        canvas.drawPath(
          s.path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = double.tryParse(s.attrs['stroke-width'] ?? '') ?? 1
            ..strokeCap = StrokeCap.round
            ..color = edge,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_SvgPainter old) =>
      old.art != art || old.color != color || old.shadow != shadow;
}

/// A line icon in the colour of the text next to it, like `icon.x` of the site.
class SiteIcon extends StatelessWidget {
  const SiteIcon(
    this.name, {
    super.key,
    required this.size,
    this.color,
    this.tone,
    this.stroke = 2,
    this.opacity = 1,
    this.shadow = true,
  });

  final String name;
  final double size;
  final Color? color;
  final Tone? tone;
  final double stroke, opacity;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style;
    final base = color ?? tone?.line ?? style.color ?? kInk;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _SvgPainter(
          _Art.of(kIcons[name]!),
          const Rect.fromLTWH(0, 0, 24, 24),
          base.withValues(alpha: base.a * opacity),
          true,
          stroke,
          shadow && (style.shadows?.isNotEmpty ?? true),
        ),
      ),
    );
  }
}

/// The real mark of a store or a site, in its own colours.
class SiteLogo extends StatelessWidget {
  const SiteLogo(this.name, {super.key, required this.size});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (box, svg) = kLogos[name] ?? kLogos['store']!;
    final v = box.split(' ').map(double.parse).toList();
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _SvgPainter(
          _Art.of(svg),
          Rect.fromLTWH(v[0], v[1], v[2], v[3]),
          DefaultTextStyle.of(context).style.color ?? kInk,
          false,
          0,
          false,
        ),
      ),
    );
  }
}

final _marks = <String, RegExp>{
  'bazaar': RegExp(r'(^|[^b])bazaa?r|بازار'),
  'myket': RegExp(r'myket|مایکت'),
  'google-play': RegExp(r'google\s*play|play\s*store|play\.google|گوگل\s*پلی'),
  'app-store': RegExp(r'app\s*store(?!\.itips)|apps\.apple|testflight'),
  'sibapp': RegExp(r'sib\s*app|سیب\s*اپ'),
  'sibche': RegExp(r'sibche|سیبچه'),
  'linkedin': RegExp(r'linkedin'),
  'github': RegExp(r'github(?!\.io)'),
  'pub': RegExp(r'pub\.dev'),
  'telegram': RegExp(r'//t\.me/|\btelegram\b'),
  'phone': RegExp(r'\btel:|\bphone\b'),
  'mail': RegExp(r'mailto:|\be-?mail\b'),
  'pdf': RegExp(r'r[eé]sum[eé]|\bcv\b|\.pdf'),
};

/// The mark that belongs to a name or an address, or ''.
String logoOf(String a, [String b = '']) {
  final text = '$a $b'.toLowerCase();
  for (final e in _marks.entries) {
    if (e.value.hasMatch(text)) return e.key;
  }
  return '';
}

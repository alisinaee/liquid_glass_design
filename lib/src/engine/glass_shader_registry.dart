import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

/// Immutable cache for the compiled Liquid Glass [ui.FragmentProgram].
///
/// Loads `packages/liquid_glass_design/shaders/liquid_glass.frag` at most once and vends
/// independent [ui.FragmentShader] instances for each surface pass so sibling
/// surfaces never clobber one another's uniforms.
abstract final class GlassShaderRegistry {
  /// Canonical package-prefixed asset path for the fragment shader.
  static const String shaderAssetPath =
      'packages/liquid_glass_design/shaders/liquid_glass.frag';

  static const String _localFallbackAssetPath = 'shaders/liquid_glass.frag';

  static ui.FragmentProgram? _program;
  static Future<ui.FragmentProgram?>? _pendingLoad;
  static bool _failed = false;

  /// The cached [ui.FragmentProgram], or `null` if not yet loaded or
  /// unsupported on the current runtime.
  static ui.FragmentProgram? get program => _program;

  /// Whether the fragment shader program is loaded and ready to vend shaders.
  static bool get isLoaded => _program != null;

  /// Whether a previous load attempt failed cleanly.
  static bool get hasFailed => _failed;

  /// Loads and caches the Liquid Glass [ui.FragmentProgram].
  ///
  /// Returns `null` gracefully if shaders are unsupported or loading fails.
  static Future<ui.FragmentProgram?> load() {
    if (_program != null) {
      return SynchronousFuture<ui.FragmentProgram?>(_program);
    }
    if (_failed) {
      return SynchronousFuture<ui.FragmentProgram?>(null);
    }
    return _pendingLoad ??= _loadInternal();
  }

  static Future<ui.FragmentProgram?> _loadInternal() async {
    try {
      final ui.FragmentProgram loaded =
          await ui.FragmentProgram.fromAsset(shaderAssetPath);
      _program = loaded;
      return loaded;
    } catch (_) {
      try {
        final ui.FragmentProgram loaded =
            await ui.FragmentProgram.fromAsset(_localFallbackAssetPath);
        _program = loaded;
        return loaded;
      } catch (_) {
        _failed = true;
        return null;
      }
    } finally {
      _pendingLoad = null;
    }
  }

  /// Creates a fresh [ui.FragmentShader] instance from the cached program, or
  /// returns `null` when unavailable.
  ///
  /// Callers own the returned instance and must dispose it when no longer
  /// referenced by an active layer.
  static ui.FragmentShader? createShader() => _program?.fragmentShader();

  /// Clears cached state. Intended for unit and widget tests.
  @visibleForTesting
  static void resetForTesting() {
    _program = null;
    _pendingLoad = null;
    _failed = false;
  }
}

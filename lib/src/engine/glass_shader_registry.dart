import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

/// Immutable cache for the compiled Liquid Glass [ui.FragmentProgram].
///
/// Loads `packages/liquid_glass_design/shaders/liquid_glass_design_surface.frag` at most once and vends
/// independent [ui.FragmentShader] instances for each surface pass so sibling
/// surfaces never clobber one another's uniforms.
abstract final class GlassShaderRegistry {
  /// Canonical package-prefixed asset path for the fragment shader.
  static const String shaderAssetPath =
      'packages/liquid_glass_design/shaders/liquid_glass_design_surface.frag';

  static const String _tiltAssetPath =
      'packages/liquid_glass_design/shaders/liquid_glass_design_tilt.frag';

  static const String _shadowAssetPath =
      'packages/liquid_glass_design/shaders/liquid_glass_design_shadow.frag';

  static const String _mergedAssetPath =
      'packages/liquid_glass_design/shaders/liquid_glass_design_merged.frag';

  static const String _mergedShadowAssetPath =
      'packages/liquid_glass_design/shaders/liquid_glass_design_merged_shadow.frag';

  static const String _glowAssetPath =
      'packages/liquid_glass_design/shaders/liquid_glass_design_glow.frag';

  static const String _mergedGlowAssetPath =
      'packages/liquid_glass_design/shaders/liquid_glass_design_merged_glow.frag';

  static ui.FragmentProgram? _glowProgram;
  static ui.FragmentProgram? _mergedGlowProgram;
  static ui.FragmentProgram? _mergedProgram;
  static ui.FragmentProgram? _mergedShadowProgram;
  static ui.FragmentProgram? _program;
  static ui.FragmentProgram? _shadowProgram;
  static ui.FragmentProgram? _tiltProgram;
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
  /// Await it before `runApp` and the first frame already has real glass instead of a blur.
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
      _shadowProgram = await _fromAsset(_shadowAssetPath);
      _tiltProgram = await _fromAsset(_tiltAssetPath);
      _mergedProgram = await _fromAsset(_mergedAssetPath);
      _mergedShadowProgram = await _fromAsset(_mergedShadowAssetPath);
      _glowProgram = await _fromAsset(_glowAssetPath);
      _mergedGlowProgram = await _fromAsset(_mergedGlowAssetPath);
      return _program = await _fromAsset(shaderAssetPath);
    } catch (_) {
      _failed = true;
      return null;
    } finally {
      _pendingLoad = null;
    }
  }

  // The package's own tests and example find their shaders without the package prefix.
  static Future<ui.FragmentProgram> _fromAsset(String path) async {
    try {
      return await ui.FragmentProgram.fromAsset(path);
    } catch (_) {
      return ui.FragmentProgram.fromAsset(path.split('/').skip(2).join('/'));
    }
  }

  /// A new shader for glass that is turned in space, or `null` when unavailable.
  static ui.FragmentShader? createTiltShader() => _tiltProgram?.fragmentShader();

  /// A new shader for glass that is merged by `GlassMerge`, or `null` when unavailable.
  static ui.FragmentShader? createMergedShader() => _mergedProgram?.fragmentShader();

  /// A new shader for the shadow of merged glass, or `null` when unavailable.
  static ui.FragmentShader? createMergedShadowShader() => _mergedShadowProgram?.fragmentShader();

  /// A new shader for the light that lamps throw on glass, or `null` when unavailable.
  static ui.FragmentShader? createGlowShader() => _glowProgram?.fragmentShader();

  /// The same for glass that is merged by `GlassMerge`.
  static ui.FragmentShader? createMergedGlowShader() => _mergedGlowProgram?.fragmentShader();

  /// A new shader for what the glass throws on things behind it, or `null` when unavailable.
  static ui.FragmentShader? createShadowShader() => _shadowProgram?.fragmentShader();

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
    _shadowProgram = null;
    _tiltProgram = null;
    _mergedProgram = null;
    _mergedShadowProgram = null;
    _glowProgram = null;
    _mergedGlowProgram = null;
    _pendingLoad = null;
    _failed = false;
  }
}

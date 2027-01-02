/// Adaptive Liquid Glass rendering engine and Apple HIG design system
/// for Flutter.
///
/// Provides [GlassSurface] and [GlassLayerGroup] backed by Impeller SDF
/// refraction shaders, fast `BackdropFilter` fallbacks, and WCAG-compliant
/// high-contrast accessible surfaces, paired with continuous superellipse
/// geometry, analytical damped springs, and Apple HIG design tokens.
library;

export 'src/engine/glass_glow.dart' show GlassGlowScope;
export 'src/engine/glass_layer_group.dart' hide glassGroupOf;
export 'src/engine/glass_light.dart';
export 'src/engine/glass_merge.dart' show GlassMerge;
export 'src/engine/glass_merge_model.dart' show GlassTransition;
export 'src/engine/glass_optical_spec.dart';
export 'src/engine/glass_renderer_tier.dart';
export 'src/engine/glass_scene.dart' show GlassScene;
export 'src/engine/glass_shader_registry.dart';
export 'src/engine/glass_surface.dart';
export 'src/engine/glass_tilt.dart';
export 'src/geometry/glass_shape.dart' hide GlassSquare;
export 'src/geometry/superellipse.dart';
export 'src/motion/glass_spring.dart';
export 'src/tokens/apple_colors.dart';
export 'src/tokens/apple_motion.dart';
export 'src/tokens/apple_spacing.dart';
export 'src/tokens/apple_theme.dart';
export 'src/tokens/apple_typography.dart';
export 'src/widgets/glass_alert.dart';
export 'src/widgets/glass_background_extension.dart';
export 'src/widgets/glass_badge.dart';
export 'src/widgets/glass_button.dart';
export 'src/widgets/glass_card.dart';
export 'src/widgets/glass_chip.dart';
export 'src/widgets/glass_color_picker.dart';
export 'src/widgets/glass_content_unavailable.dart';
export 'src/widgets/glass_date_picker.dart';
export 'src/widgets/glass_depth.dart';
export 'src/widgets/glass_disclosure_group.dart';
export 'src/widgets/glass_effect.dart';
export 'src/widgets/glass_gauge.dart';
export 'src/widgets/glass_glow_light.dart';
export 'src/widgets/glass_inspector.dart';
export 'src/widgets/glass_list.dart';
export 'src/widgets/glass_menu_button.dart';
export 'src/widgets/glass_navigation_bar.dart';
export 'src/widgets/glass_neon.dart';
export 'src/widgets/glass_overlays.dart' hide glassMenuItemClosing;
export 'src/widgets/glass_page_control.dart';
export 'src/widgets/glass_picker.dart';
export 'src/widgets/glass_pressable.dart';
export 'src/widgets/glass_progress.dart';
export 'src/widgets/glass_scroll_edge.dart';
export 'src/widgets/glass_search_bar.dart';
export 'src/widgets/glass_secure_field.dart';
export 'src/widgets/glass_segmented_control.dart';
export 'src/widgets/glass_sheet_detents.dart' show GlassSheetDetent;
export 'src/widgets/glass_slider.dart';
export 'src/widgets/glass_stepper.dart';
export 'src/widgets/glass_swipe_actions.dart';
export 'src/widgets/glass_switch.dart';
export 'src/widgets/glass_tab_bar.dart';
export 'src/widgets/glass_text_editor.dart';
export 'src/widgets/glass_text_field.dart';
export 'src/widgets/glass_toast.dart';
export 'src/widgets/glass_toolbar.dart';

import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import 'app_colors.dart';

/// The kit's colour slots filled with [AppColors], plus the colours only this app has.
///
/// Read it as `context.palette`; a kit widget reads the same instance through `context.sdTheme`.
final class AppPalette extends SDTheme {
  const AppPalette({
    required super.background,
    required super.surface,
    required super.ink,
    required super.muted,
    required super.faint,
    required super.hint,
    required super.line,
    required super.track,
    required super.segment,
    required super.segmentOn,
    required super.chip,
    required super.primary,
    required super.onPrimary,
    required super.accentSoft,
    required super.success,
    required super.successSoft,
    required super.warning,
    required super.danger,
    required super.glassLight,
    required this.profit,
    required this.loss,
    required this.info,
    required this.chartGrid,
  }) : super(fontFamily: typeface);

  /// Bundled in `assets/fonts`, so money reads the same with no signal.
  static const String typeface = 'Inter';

  /// Money, kept apart from the status colours: a refund is not an error.
  final Color profit;
  final Color loss;

  final Color info;
  final Color chartGrid;

  static const AppPalette light = AppPalette(
    background: AppColors.background,
    surface: AppColors.surface,
    ink: AppColors.textPrimary,
    muted: AppColors.textSecondary,
    faint: AppColors.textTertiary,
    hint: AppColors.textPlaceholder,
    line: AppColors.border,
    track: AppColors.border,
    segment: AppColors.surfaceSunken,
    segmentOn: AppColors.surface,
    chip: AppColors.surfaceSunken,
    primary: AppColors.brand,
    onPrimary: AppColors.onBrand,
    accentSoft: AppColors.brandContainer,
    success: AppColors.success,
    successSoft: AppColors.successContainer,
    warning: AppColors.warning,
    danger: AppColors.danger,
    glassLight: AppColors.surface,
    profit: AppColors.profit,
    loss: AppColors.loss,
    info: AppColors.info,
    chartGrid: AppColors.chartGrid,
  );

  static const AppPalette dark = AppPalette(
    background: AppColors.backgroundDark,
    surface: AppColors.surfaceDark,
    ink: AppColors.textPrimaryDark,
    muted: AppColors.textSecondaryDark,
    faint: AppColors.textTertiaryDark,
    hint: AppColors.textPlaceholderDark,
    line: AppColors.borderDark,
    track: AppColors.borderDark,
    segment: AppColors.surfaceElevatedDark,
    segmentOn: AppColors.borderDark,
    chip: AppColors.surfaceElevatedDark,
    primary: AppColors.brandDark,
    onPrimary: AppColors.onBrandDark,
    accentSoft: AppColors.brandContainerDark,
    success: AppColors.successDark,
    successSoft: AppColors.successContainerDark,
    warning: AppColors.warningDark,
    danger: AppColors.dangerDark,
    glassLight: AppColors.surface,
    profit: AppColors.profitDark,
    loss: AppColors.lossDark,
    info: AppColors.infoDark,
    chartGrid: AppColors.chartGridDark,
  );

  @override
  AppPalette copyWith() => this;

  /// Stays an [AppPalette] through a theme change, or `context.palette` fails halfway.
  @override
  AppPalette lerp(covariant SDTheme? other, double t) {
    if (other is! AppPalette) return this;

    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      faint: Color.lerp(faint, other.faint, t)!,
      hint: Color.lerp(hint, other.hint, t)!,
      line: Color.lerp(line, other.line, t)!,
      track: Color.lerp(track, other.track, t)!,
      segment: Color.lerp(segment, other.segment, t)!,
      segmentOn: Color.lerp(segmentOn, other.segmentOn, t)!,
      chip: Color.lerp(chip, other.chip, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      glassLight: Color.lerp(glassLight, other.glassLight, t)!,
      profit: Color.lerp(profit, other.profit, t)!,
      loss: Color.lerp(loss, other.loss, t)!,
      info: Color.lerp(info, other.info, t)!,
      chartGrid: Color.lerp(chartGrid, other.chartGrid, t)!,
    );
  }
}

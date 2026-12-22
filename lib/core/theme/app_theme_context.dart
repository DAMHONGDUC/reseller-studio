import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import 'app_palette.dart';

/// The app's short names for its colours, type scale and window size.
extension AppThemeContext on BuildContext {
  AppPalette get palette => sdTheme as AppPalette;

  TextTheme get textTheme => Theme.of(this).textTheme;

  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  SDBreakpoint get breakpoint =>
      SDBreakpointConstant.of(MediaQuery.sizeOf(this).width);
}

/// The steps a style takes on top of the scale, so no screen names a weight or a figure feature.
extension AppTextStyle on TextStyle {
  TextStyle get semiBold => copyWith(fontWeight: SDTextStyle.semibold);

  /// Columns of money line up digit under digit.
  TextStyle get tabular => copyWith(fontFeatures: SDTextStyle.tabular);

  TextStyle get struck => copyWith(decoration: TextDecoration.lineThrough);

  TextStyle muted(BuildContext context) =>
      copyWith(color: context.palette.muted);

  TextStyle faint(BuildContext context) =>
      copyWith(color: context.palette.faint);

  /// Text standing in for a value that is not there.
  TextStyle placeholder(BuildContext context) =>
      copyWith(color: context.palette.hint);
}

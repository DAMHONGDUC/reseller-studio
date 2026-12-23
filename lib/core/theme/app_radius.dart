import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

/// Corners of what the app draws itself, matching the kit's own cards, fields and pills.
final class AppRadius {
  static double get card => SDSpacingConstant.r24;

  static BorderRadius get cardAll => BorderRadius.circular(card);
  static BorderRadius get inputAll =>
      BorderRadius.circular(SDSpacingConstant.r12);
  static BorderRadius get thumbnailAll => inputAll;
  static BorderRadius get chipAll =>
      BorderRadius.circular(SDSpacingConstant.r8);
  static BorderRadius get fullAll =>
      BorderRadius.circular(SDSpacingConstant.r999);
}

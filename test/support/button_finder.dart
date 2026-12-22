import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

/// Finds the round button read out as [label]: it draws an icon only, so no text is there to match.
final class ButtonFinder {
  static Finder round(String label) => find.byWidgetPredicate(
    (Widget widget) => widget is SDRoundButton && widget.label == label,
  );
}

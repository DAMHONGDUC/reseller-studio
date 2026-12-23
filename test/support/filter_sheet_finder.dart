import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reseller_studio/core/widgets/app_filter_sheet_actions.dart';
import 'package:reseller_studio/core/widgets/app_filter_strip.dart';
import 'package:system_design/system_design.dart';

/// Finds the buttons in a filter sheet's footer, and the chips on the strip
/// that open one.
///
/// The strip behind the sheet has a Reset of its own, so `find.text('Reset')`
/// alone matches two.
final class FilterSheetFinder {
  /// The strip's chip labelled [label] — never the sheet's chip of the same
  /// name.
  static Finder stripChip(String label) => find.descendant(
    of: find.byType(AppFilterStrip),
    matching: find.widgetWithText(SDChoiceChip, label),
  );

  /// Whether the strip's chip labelled [label] is drawn selected.
  static bool stripChipSelected(WidgetTester tester, String label) =>
      tester.widget<SDChoiceChip>(stripChip(label)).selected;

  /// Scrolls the strip to [label]'s chip and taps it — the chips run past a
  /// phone's width.
  static Future<void> tapStripChip(WidgetTester tester, String label) async {
    await tester.ensureVisible(stripChip(label));
    await tester.pumpAndSettle();
    await tester.tap(stripChip(label));
    await tester.pumpAndSettle();
  }

  static Finder reset() => find.descendant(
    of: find.byType(AppFilterSheetActions),
    matching: find.text('Reset'),
  );

  /// Whether the footer's Reset can be pressed.
  static bool resetEnabled(WidgetTester tester) =>
      tester
          .widget<SDButton>(
            find.ancestor(of: reset(), matching: find.byType(SDButton)),
          )
          .onPressed !=
      null;

  /// A chip whose label carries its count, "Draft 3".
  static Finder countedChip(String label) => find.byWidgetPredicate(
    (Widget widget) =>
        widget is SDChoiceChip &&
        RegExp('^$label \\d+\$').hasMatch(widget.label),
  );

  /// An option in a sheet by its name, whether or not its count follows.
  static Finder option(String label) =>
      find.textContaining(RegExp('^$label( \\d+)?\$'));
}

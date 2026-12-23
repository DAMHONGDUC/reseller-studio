import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

/// Finds the shell's navigation the way a seller meets it: by what can be tapped and what is read out.
///
/// A closed panel stays in the tree with no width, so a match on its widgets
/// alone would still count its tabs.
final class NavFinder {
  /// Closes an open panel, or opens a closed one: only one of the two takes a tap.
  static Finder get toggle => find
      .byWidgetPredicate(
        (Widget widget) =>
            widget is SDRoundButton &&
            <String>[
              'Expand navigation',
              'Collapse navigation',
            ].contains(widget.label),
      )
      .hitTestable();

  static bool _isTab(Widget widget) =>
      widget is Semantics &&
      widget.properties.button == true &&
      widget.properties.selected != null;

  /// Every tab of [chrome] on screen, in order.
  static Finder tabs(Type chrome) => find
      .descendant(
        of: find.byType(chrome),
        matching: find.byWidgetPredicate(_isTab),
      )
      .hitTestable();

  static Finder tab(Type chrome, String label) => find.descendant(
    of: find.byType(chrome),
    matching: find.byWidgetPredicate(
      (Widget widget) =>
          _isTab(widget) && (widget as Semantics).properties.label == label,
    ),
  );

  static List<String> labels(WidgetTester tester, Type chrome) => tester
      .widgetList<Semantics>(tabs(chrome))
      .map((Semantics tab) => tab.properties.label!)
      .toList();

  /// Which tabs of [chrome] are marked as the current one.
  static List<bool> marks(WidgetTester tester, Type chrome) => tester
      .widgetList<Semantics>(tabs(chrome))
      .map((Semantics tab) => tab.properties.selected!)
      .toList();

  /// What the panel leaves to the screens.
  static Rect content(WidgetTester tester) =>
      tester.getRect(find.byType(SDNavPanelScope));

  /// The panel's share of the window: all that is before the content.
  static double panelWidth(WidgetTester tester) => content(tester).left;
}

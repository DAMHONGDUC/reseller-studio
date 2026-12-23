import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reseller_studio/core/theme/app_theme_context.dart';
import 'package:reseller_studio/core/widgets/app_bottom_navigation.dart';
import 'package:system_design/system_design.dart';

import '../../support/nav_finder.dart';
import '../../support/pump_app.dart';

/// The five destinations under test.
final class _NavDestinations {
  static const List<SDGlassTab> all = <SDGlassTab>[
    SDGlassTab(icon: Icons.home, label: 'Home'),
    SDGlassTab(icon: Icons.inventory_2, label: 'Inventory'),
    SDGlassTab(icon: Icons.receipt_long, label: 'Orders'),
    SDGlassTab(icon: Icons.bar_chart, label: 'Analytics'),
    SDGlassTab(icon: Icons.menu, label: 'More'),
  ];
}

/// Holds selection so a test follows the same tap path a seller does.
class _NavBarHost extends StatefulWidget {
  const _NavBarHost({required this.initialIndex, required this.body});

  final int initialIndex;
  final Widget body;

  @override
  State<_NavBarHost> createState() => _NavBarHostState();
}

class _NavBarHostState extends State<_NavBarHost> {
  late int _index = widget.initialIndex;

  @override
  Widget build(BuildContext context) {
    return AppBottomNavigation(
      body: widget.body,
      tabs: _NavDestinations.all,
      selected: _index,
      onSelect: (int index) => setState(() => _index = index),
    );
  }
}

/// The bar is glyph-only: five equal segments, one icon each, and a fixed-width
/// tinted thumb sliding under the selected one. Labels remain semantics only.
void main() {
  Future<void> pumpBar(WidgetTester tester, int selected) => pumpScreen(
    tester,
    _NavBarHost(
      initialIndex: selected,
      body: const SizedBox.expand(key: Key('tab-body')),
    ),
  );

  Finder glyph(int index) => find.byIcon(_NavDestinations.all[index].icon);

  Future<void> tapTab(WidgetTester tester, int index) async {
    await tester.tap(glyph(index));
    await tester.pumpAndSettle();
  }

  Rect segment(WidgetTester tester, int index) =>
      tester.getRect(NavFinder.tabs(SDGlassTabBar).at(index));

  List<bool> marks(WidgetTester tester) =>
      NavFinder.marks(tester, SDGlassTabBar);

  /// The lens over the selected segment.
  final Finder lens = find.descendant(
    of: find.byType(SDGlassTabBar),
    matching: find.byType(AnimatedPositioned),
  );

  Rect capsule(WidgetTester tester) => tester.getRect(
    find.descendant(of: lens, matching: find.byType(DecoratedBox)),
  );

  testWidgets('exactly one destination is marked', (WidgetTester tester) async {
    await pumpBar(tester, 2);

    expect(marks(tester).where((bool mark) => mark), hasLength(1));
    expect(marks(tester)[2], isTrue);
  });

  testWidgets('the mark moves with the selection', (WidgetTester tester) async {
    await pumpBar(tester, 0);

    await tapTab(tester, _NavDestinations.all.length - 1);

    expect(marks(tester).first, isFalse);
    expect(marks(tester).last, isTrue);
  });

  testWidgets('swiping the body selects the adjacent tab', (
    WidgetTester tester,
  ) async {
    await pumpBar(tester, 2);

    await tester.drag(
      find.byKey(AppBottomNavigation.swipeSurfaceKey),
      Offset(-AppBottomNavigation.swipeDistance * 2, 0),
    );
    await tester.pumpAndSettle();

    expect(marks(tester)[2], isFalse);
    expect(marks(tester)[3], isTrue);
  });

  testWidgets('swiping beyond the first tab does nothing', (
    WidgetTester tester,
  ) async {
    await pumpBar(tester, 0);

    await tester.drag(
      find.byKey(AppBottomNavigation.swipeSurfaceKey),
      Offset(AppBottomNavigation.swipeDistance * 2, 0),
    );
    await tester.pumpAndSettle();

    expect(marks(tester).first, isTrue);
  });

  testWidgets('a horizontal child keeps its own swipe gesture', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      _NavBarHost(
        initialIndex: 2,
        body: ListView(
          key: const Key('horizontal-list'),
          scrollDirection: Axis.horizontal,
          children: <Widget>[SizedBox(width: SDSpacingConstant.w160 * 5)],
        ),
      ),
    );

    await tester.drag(
      find.byKey(const Key('horizontal-list')),
      Offset(-AppBottomNavigation.swipeDistance * 2, 0),
    );
    await tester.pumpAndSettle();

    expect(marks(tester)[2], isTrue);
  });

  testWidgets('the switcher fits a small phone and landscape', (
    WidgetTester tester,
  ) async {
    await pumpBar(tester, 2);

    for (final Size physicalSize in <Size>[
      const Size(1125, 2436),
      const Size(2436, 1125),
    ]) {
      tester.view.physicalSize = physicalSize;
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        segment(tester, 0).height,
        greaterThanOrEqualTo(SDSpacingConstant.h44),
      );
      expect(
        segment(tester, 4).right,
        lessThanOrEqualTo(physicalSize.width / tester.view.devicePixelRatio),
      );
    }
  });

  testWidgets('all five segments have the same width', (
    WidgetTester tester,
  ) async {
    await pumpBar(tester, 2);

    final double first = segment(tester, 0).width;

    for (int i = 1; i < _NavDestinations.all.length; i++) {
      expect(segment(tester, i).width, closeTo(first, 0.01));
    }
  });

  testWidgets('the pill is compact, inset, and keeps full touch targets', (
    WidgetTester tester,
  ) async {
    await pumpBar(tester, 2);

    final Rect first = segment(tester, 0);
    final Rect last = segment(tester, _NavDestinations.all.length - 1);
    final double screenWidth =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;

    expect(first.height, closeTo(SDDimension.navHeight, 0.01));
    expect(first.height, greaterThanOrEqualTo(SDSpacingConstant.h48));
    expect(first.left, closeTo(SDSpacingConstant.w16, 0.01));
    expect(screenWidth - last.right, closeTo(SDSpacingConstant.w16, 0.01));
  });

  testWidgets('labels are not painted', (WidgetTester tester) async {
    await pumpBar(tester, 0);

    for (final SDGlassTab destination in _NavDestinations.all) {
      expect(find.text(destination.label), findsNothing);
    }
  });

  testWidgets('every destination still has a semantic label', (
    WidgetTester tester,
  ) async {
    await pumpBar(tester, 0);

    final Iterable<Semantics> segments = tester.widgetList<Semantics>(
      find.descendant(
        of: find.byType(SDGlassTabBar),
        matching: find.byType(Semantics),
      ),
    );

    for (final SDGlassTab destination in _NavDestinations.all) {
      expect(
        segments.where(
          (Semantics item) => item.properties.label == destination.label,
        ),
        isNotEmpty,
        reason: '${destination.label} is not announced',
      );
    }
  });

  testWidgets('the capsule is fixed to one selected segment', (
    WidgetTester tester,
  ) async {
    await pumpBar(tester, 3);

    final Rect segmentRect = segment(tester, 3);
    final Rect capsuleRect = capsule(tester);

    expect(capsuleRect.center.dx, closeTo(segmentRect.center.dx, 0.01));
    expect(
      capsuleRect.width,
      closeTo(segmentRect.width - SDSpacingConstant.w4 * 2, 0.01),
    );
  });

  testWidgets('the fixed-width capsule travels rather than jumping', (
    WidgetTester tester,
  ) async {
    await pumpBar(tester, 0);

    final Rect before = capsule(tester);

    await tester.tap(glyph(_NavDestinations.all.length - 1));
    await tester.pump();
    await tester.pump(SDMotion.base ~/ 2);

    final Rect midFlight = capsule(tester);

    await tester.pumpAndSettle();

    expect(midFlight.center.dx, greaterThan(before.center.dx));
    expect(midFlight.center.dx, lessThan(capsule(tester).center.dx));
    expect(midFlight.width, moreOrLessEquals(before.width));
    expect(midFlight.height, moreOrLessEquals(before.height));
  });

  testWidgets('one visible tinted thumb marks the current segment', (
    WidgetTester tester,
  ) async {
    await pumpBar(tester, 0);

    final DecoratedBox thumb = tester.widget<DecoratedBox>(
      find.descendant(of: lens, matching: find.byType(DecoratedBox)),
    );
    final BuildContext context = tester.element(find.byType(SDGlassTabBar));

    expect(
      (thumb.decoration as BoxDecoration).color,
      context.palette.glassLens,
    );
    expect(
      tester
          .widget<SDIcon>(
            find.descendant(
              of: NavFinder.tab(SDGlassTabBar, 'Home'),
              matching: find.byType(SDIcon),
            ),
          )
          .color,
      context.palette.primary,
    );
  });
}

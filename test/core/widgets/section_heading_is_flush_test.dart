import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reseller_studio/core/theme/app_padding.dart';
import 'package:reseller_studio/core/widgets/app_editable_section.dart';
import 'package:reseller_studio/core/widgets/app_section.dart';
import 'package:reseller_studio/core/widgets/app_section_header.dart';
import 'package:system_design/system_design.dart';

import '../../support/pump_app.dart';

/// **A section heading sits on its card's left edge, and a fixed gap holds it
/// off that card** — owner's rule (`docs/rules/DESIGN_SYSTEM.md`).
///
/// The kit sets every heading one step in from its card, for the card's round
/// corner. That step is the same whichever list the section is placed in.
void main() {
  double inset() => SDSpacingConstant.w4;

  testWidgets('an editable section heads its card at the same left edge', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      AppEditableSection(
        title: 'Pricing',
        isEditing: false,
        onEdit: () {},
        onCancel: () {},
        onSave: () {},
        child: SDCard(child: Text('Cost', style: TextStyle())),
      ),
    );

    final double heading = tester.getTopLeft(find.text('Pricing')).dx;
    final double card = tester.getTopLeft(find.byType(SDCard)).dx;

    expect(heading, closeTo(card + inset(), 0.001));
  });

  testWidgets('in a list that holds the gutter, heading and card share it', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      ListView(
        padding: EdgeInsets.symmetric(horizontal: AppPadding.horizontal),
        children: <Widget>[
          const AppSectionHeader(title: 'Usage'),
          SDCard(child: const Text('Items', style: TextStyle())),
        ],
      ),
    );

    final Rect heading = tester.getRect(find.byType(AppSectionHeader));
    final Rect card = tester.getRect(find.byType(SDCard));

    expect(
      tester.getTopLeft(find.text('Usage')).dx,
      closeTo(card.left + inset(), 0.001),
    );
    expect(
      card.top - tester.getBottomLeft(find.text('Usage')).dy,
      closeTo(AppPadding.sectionHeader().bottom, 0.001),
    );
    expect(heading.bottom, card.top);
  });

  testWidgets('AppSection heads its card on the same edge, a token apart', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      const AppSection(
        title: 'Overview',
        child: Text('Revenue', style: TextStyle()),
      ),
    );

    final Rect card = tester.getRect(find.byType(SDCard));

    expect(
      tester.getTopLeft(find.text('Overview')).dx,
      closeTo(card.left + inset(), 0.001),
    );
    expect(
      card.top - tester.getBottomLeft(find.text('Overview')).dy,
      closeTo(AppPadding.sectionHeader().bottom, 0.001),
    );
  });
}

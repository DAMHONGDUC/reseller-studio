import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reseller_studio/features/receipts/presentation/screens/receipts_screen/receipts_screen.dart';
import 'package:reseller_studio/features/reports/presentation/screens/reports_screen/reports_screen.dart';
import 'package:system_design/system_design.dart';

import '../../support/pump_app.dart';

void main() {
  testWidgets('Reports keeps each stat-card row equal height', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const ReportsScreen());

    final List<Size> sizes = tester
        .widgetList<SDStatTile>(find.byType(SDStatTile))
        .map((SDStatTile tile) => tester.getSize(find.byWidget(tile)))
        .toList();

    expect(sizes, hasLength(4));
    expect(sizes[0].height, sizes[1].height);
    expect(sizes[2].height, sizes[3].height);
  });

  testWidgets('Receipts keeps its stat cards equal height', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const ReceiptsScreen());

    final List<Size> sizes = tester
        .widgetList<SDStatTile>(find.byType(SDStatTile))
        .map((SDStatTile tile) => tester.getSize(find.byWidget(tile)))
        .toList();

    expect(sizes, hasLength(2));
    expect(sizes[0].height, sizes[1].height);
  });
}

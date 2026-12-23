import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reseller_studio/core/widgets/item_card.dart';
import 'package:reseller_studio/features/inventory/domain/entities/item.dart';
import 'package:reseller_studio/features/inventory/domain/enums/item_status.dart';
import 'package:reseller_studio/features/inventory/presentation/screens/item_detail_screen/item_detail_screen.dart';
import 'package:reseller_studio/features/pricing/domain/services/profit_calculator.dart';
import 'package:system_design/system_design.dart';

import '../../support/pump_app.dart';

/// **One value, one colour, wherever it is drawn** — owner's rule. The row and
/// the detail screen show the same item; a status that changed shade between
/// them would be the seller learning the palette twice.
void main() {
  testWidgets('In stock is the same colour in Inventory and Item Detail', (
    WidgetTester tester,
  ) async {
    final Item item = Item(
      id: 'listed',
      title: 'Listed item',
      quantity: 1,
      status: ItemStatus.inStock,
      createdAt: testNow,
      listedAt: testNow,
    );

    late Color expected;

    await pumpScreen(
      tester,
      Builder(
        builder: (BuildContext context) {
          expected = ItemStatus.inStock.color(context);

          return ItemCard(
            item: item,
            now: testNow,
            staleThreshold: StaleInventoryPolicy.defaultThreshold,
          );
        },
      ),
    );

    final Color? inventoryColor = tester
        .widget<SDTagPill>(find.widgetWithText(SDTagPill, 'In stock'))
        .color;

    await pumpScreen(tester, const ItemDetailScreen(itemId: 'itm-11'));

    // The summary block and the Status section both carry it; they agree.
    final Iterable<Color?> detailColors = tester
        .widgetList<SDTagPill>(find.widgetWithText(SDTagPill, 'In stock'))
        .map((SDTagPill badge) => badge.color);
    final Color? detailColor = detailColors.first;

    expect(detailColors.toSet(), hasLength(1));

    expect(inventoryColor, expected);
    expect(detailColor, expected);
  });
}

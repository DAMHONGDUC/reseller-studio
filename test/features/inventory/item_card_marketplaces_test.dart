import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reseller_studio/core/money/money.dart';
import 'package:reseller_studio/core/theme/app_theme_context.dart';
import 'package:reseller_studio/core/widgets/item_card.dart';
import 'package:reseller_studio/features/inventory/domain/entities/item.dart';
import 'package:reseller_studio/features/inventory/domain/enums/item_status.dart';
import 'package:reseller_studio/features/listings/domain/entities/listing.dart';
import 'package:reseller_studio/features/listings/domain/enums/listing_status.dart';
import 'package:reseller_studio/features/pricing/domain/services/profit_calculator.dart';
import 'package:system_design/system_design.dart';

import '../../support/pump_app.dart';

void main() {
  final Item item = Item(
    id: 'itm-1',
    title: 'Vintage jacket',
    quantity: 1,
    status: ItemStatus.inStock,
    createdAt: testNow.subtract(const Duration(days: 100)),
    listedAt: testNow.subtract(const Duration(days: 100)),
    condition: ItemCondition.good,
  );

  Listing listingOn(
    String marketplaceId,
    int minorUnits, {
    String suffix = '',
  }) => Listing(
    id: 'lst-$marketplaceId$suffix',
    itemId: item.id,
    marketplaceId: marketplaceId,
    marketplaceName: marketplaceId,
    title: item.title,
    price: Money(minorUnits, 'USD'),
    status: ListingStatus.active,
    createdAt: testNow,
  );

  final Finder badges = find.byType(SDTagPill);

  testWidgets('the card counts distinct marketplaces and prices none of them', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      ItemCard(
        item: item,
        now: testNow,
        staleThreshold: StaleInventoryPolicy.defaultThreshold,
        listings: <Listing>[
          listingOn('ebay', 4500),
          listingOn('ebay', 4200, suffix: '-duplicate'),
          listingOn('depop', 4000),
          listingOn('poshmark', 5000),
        ],
      ),
    );

    final Finder statusTag = find.widgetWithText(SDTagPill, 'In stock');
    final Finder marketTag = find.widgetWithText(SDTagPill, '3 markets');
    final Finder allTags = find.byType(SDTagPill);

    expect(marketTag, findsOneWidget);
    expect(allTags, findsNWidgets(4));
    expect(
      List<double>.generate(
        4,
        (int index) => tester.getSize(allTags.at(index)).height,
      ).toSet(),
      hasLength(1),
    );
    expect(tester.getSize(statusTag).height, tester.getSize(marketTag).height);
    expect(
      find.descendant(
        of: allTags,
        matching: find.byIcon(Icons.radio_button_checked_rounded),
      ),
      findsNothing,
    );
    expect(
      tester.widget<SDTagPill>(marketTag).color,
      tester.element(marketTag).palette.muted,
    );
    // The card reports; it never offers the form's picker.
    expect(find.byType(SDChoiceChip), findsNothing);
    expect(find.text('<1d'), findsNothing);
    expect(find.text('eBay'), findsNothing);
    expect(find.text('Depop'), findsNothing);
    expect(find.text('Poshmark'), findsNothing);
    // No price at all: a listing's belongs to the cross-list screen, and the
    // item's own asking price left the row with it.
    expect(find.text(r'$45.00'), findsNothing);
    expect(find.text(r'$40.00'), findsNothing);
    expect(find.text(r'$50.00'), findsNothing);
  });

  testWidgets('every tag shares one wrap, the market count last', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      ItemCard(
        item: item,
        now: testNow,
        staleThreshold: StaleInventoryPolicy.defaultThreshold,
        listings: <Listing>[listingOn('ebay', 4500)],
      ),
    );

    final Finder wrap = find.descendant(
      of: find.byType(ItemCard),
      matching: find.byType(Wrap),
    );

    // One wrap, not a column of two: the line reserved for the count was the
    // largest thing on the card holding no fact of its own.
    expect(wrap, findsOneWidget);

    final List<String> labels = tester
        .widgetList<SDTagPill>(find.descendant(of: wrap, matching: badges))
        .map((SDTagPill badge) => badge.label)
        .toList();

    // The reading order carries the split the layout no longer does: what the
    // item is first, where it stands last.
    expect(labels, <String>['In stock', 'Stale', 'Good', '1 market']);
  });

  testWidgets('an item nobody has listed says so, in red', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      ItemCard(
        item: item,
        now: testNow,
        staleThreshold: StaleInventoryPolicy.defaultThreshold,
      ),
    );

    final Finder unlisted = find.widgetWithText(SDTagPill, 'Not listed');

    expect(unlisted, findsOneWidget);
    expect(find.textContaining('market'), findsNothing);
    expect(
      tester.widget<SDTagPill>(unlisted).color,
      tester.element(unlisted).palette.danger,
    );
  });

  testWidgets('an item that has left inventory is not called unlisted', (
    WidgetTester tester,
  ) async {
    // Sold and archived are finished, not late: a red tag asking for a
    // listing would be pointing at work nobody has to do.
    await pumpScreen(
      tester,
      ItemCard(
        item: item.copyWith(status: ItemStatus.sold),
        now: testNow,
        staleThreshold: StaleInventoryPolicy.defaultThreshold,
      ),
    );

    expect(find.text('Not listed'), findsNothing);
    expect(find.textContaining('market'), findsNothing);
  });
}

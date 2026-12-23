import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reseller_studio/core/money/money.dart';
import 'package:reseller_studio/core/providers/repository_providers.dart';
import 'package:reseller_studio/core/router/app_routes.dart';
import 'package:reseller_studio/core/widgets/app_section_header.dart';
import 'package:reseller_studio/core/widgets/money_field.dart';
import 'package:reseller_studio/features/inventory/domain/entities/item.dart';
import 'package:reseller_studio/features/inventory/domain/repositories/item_repository.dart';
import 'package:reseller_studio/features/inventory/presentation/controllers/item_detail_edit_controller.dart';
import 'package:reseller_studio/features/inventory/presentation/screens/item_detail_screen/item_detail_screen.dart';
import 'package:reseller_studio/features/inventory/presentation/widgets/item_actions_sheet.dart';
import 'package:system_design/system_design.dart';

import '../../support/button_finder.dart';
import '../../support/pump_app.dart';

/// **The detail screen edits in place, one section at a time** —
/// `docs/rules/SCREENS.md`. The three ways this erodes are all pinned here:
/// a second Edit opening while a draft is live, a save reaching a field its
/// section does not own, and the old edit screen creeping back into the
/// actions sheet.
void main() {
  Future<ProviderContainer> pumpDetail(WidgetTester tester) async {
    await pumpScreen(tester, const ItemDetailScreen(itemId: 'itm-11'));

    return ProviderScope.containerOf(
      tester.element(find.byType(ItemDetailScreen)),
    );
  }

  Future<Item> read(ProviderContainer container) async {
    final ItemRepository repository = container.read(itemRepositoryProvider);

    return (await repository.watchItem('itm-11').first)!;
  }

  testWidgets('every section that holds fields offers its own Edit', (
    WidgetTester tester,
  ) async {
    await pumpDetail(tester);

    // Every section is open, so only the first few fit above the pinned
    // Mark as sold bar; the rest are built as the list reaches them.
    expect(find.text('Edit'), findsWidgets);

    await tester.scrollUntilVisible(
      find.text('Listings'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    // Listings offers its Edit even on no marketplace: it is the only way
    // onto a first one, so an item listed nowhere still has a way out.
    expect(
      find.descendant(
        of: find.widgetWithText(AppSectionHeader, 'Listings'),
        matching: find.text('Edit'),
      ),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.text('Notes'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Notes'), findsOneWidget);
  });

  testWidgets('Pricing edits the expected price alongside cost and floor', (
    WidgetTester tester,
  ) async {
    // Owner's rule: the item carries one price of its own, and it is never
    // required (hard rule 2).
    final ProviderContainer container = await pumpDetail(tester);

    await revealText(tester, 'Pricing');
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(AppSectionHeader, 'Pricing'),
        matching: find.text('Edit'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(MoneyField, 'Expected price'),
      '90.00',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect((await read(container)).expectedPrice, const Money(9000, 'USD'));
  });

  testWidgets('Listings sits directly under Price', (
    WidgetTester tester,
  ) async {
    // Owner's rule: the money on this screen reads in one run.
    await pumpDetail(tester);

    // Listings is below the fold since the pinned bar took the bottom edge,
    // so both are measured in the list's own coordinates: on-screen y plus
    // how far the list had scrolled when each was read.
    final ScrollableState list = tester.state(find.byType(Scrollable).last);

    await revealText(tester, 'Pricing');

    final double pricingTop =
        tester.getTopLeft(find.text('Pricing')).dy + list.position.pixels;

    await revealText(tester, 'Listings');

    final double listingsTop =
        tester.getTopLeft(find.text('Listings')).dy + list.position.pixels;

    expect(pricingTop, lessThan(listingsTop));

    // Provenance is further down still, measured the same way.
    await revealText(tester, 'Provenance');

    expect(
      listingsTop,
      lessThan(
        tester.getTopLeft(find.text('Provenance')).dy + list.position.pixels,
      ),
    );
  });

  testWidgets('Listings sends Edit to Marketplaces management', (
    WidgetTester tester,
  ) async {
    // Owner's rule: the prices live on the screen that can also add a
    // marketplace, so this section links there rather than opening boxes.
    final GoRouter router = await pumpRoutedScreen(
      tester,
      const ItemDetailScreen(itemId: 'itm-4'),
    );

    await tester.scrollUntilVisible(
      find.text('Listings'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    // Found through its own header rather than by counting Edits: what is
    // built depends on how far the list has scrolled.
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(AppSectionHeader, 'Listings'),
        matching: find.text('Edit'),
      ),
    );
    await tester.pumpAndSettle();

    expect(router.state.uri.toString(), AppRoutes.crossList('itm-4'));
    // The section itself never opens: no field of its own is on screen.
    expect(find.byType(MoneyField), findsNothing);
  });

  testWidgets('opening one section closes the door on the others', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await pumpDetail(tester);

    await tester.tap(find.text('Edit').first);
    await tester.pumpAndSettle();

    expect(
      container.read(itemDetailEditControllerProvider).editing,
      ItemDetailSection.overview,
    );
    // The open section swapped Edit for Cancel and Save; every other Edit is
    // still drawn but no longer takes a tap.
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    // The open section pushed the others down; scroll to the next Edit.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(
      tester
          .widgetList<SDButton>(find.widgetWithText(SDButton, 'Edit'))
          .where((SDButton button) => button.onPressed == null)
          .isNotEmpty,
      isTrue,
    );
  });

  testWidgets('a section writes its own fields and leaves the rest alone', (
    WidgetTester tester,
  ) async {
    final ProviderContainer container = await pumpDetail(tester);
    final Item before = await read(container);

    await tester.tap(find.text('Edit').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, before.title),
      'Corrected title',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final Item after = await read(container);

    expect(after.title, 'Corrected title');
    // The overview owns the title, the count and the grade — and nothing else.
    expect(after.purchasePrice, before.purchasePrice);
    expect(after.minimumPrice, before.minimumPrice);
    expect(after.status, before.status);
    expect(after.sourceId, before.sourceId);
    // Saving closes the section, which is what puts every other Edit back.
    expect(container.read(itemDetailEditControllerProvider).editing, isNull);
  });

  testWidgets('the actions sheet no longer pushes an edit screen', (
    WidgetTester tester,
  ) async {
    await pumpDetail(tester);
    await tester.tap(ButtonFinder.round('Actions'));
    await tester.pumpAndSettle();

    expect(find.byType(ItemActionsSheet), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ItemActionsSheet),
        matching: find.text('Edit'),
      ),
      findsNothing,
    );
  });
}

part of 'inventory_screen.dart';

/// The bar that appears once rows are ticked.
///
/// **Bulk is a first-class requirement** (hard rule 16, plan §7): reprice,
/// move and archive are things a seller does to forty rows at once, and a
/// screen that could only edit one at a time is why people keep using
/// spreadsheets.
///
/// It replaces the FAB rather than stacking above it — two floating controls
/// competing for the same corner is how the wrong one gets tapped.
class _BulkActionBar extends ConsumerWidget {
  const _BulkActionBar();

  Future<void> _archive(BuildContext context, WidgetRef ref) async {
    final List<Item> items = ref.read(selectedItemsProvider);

    await AppDialog.show(
      context,
      AppDialog(
        title: context.l10n.bulkArchiveConfirmTitle(items.length),
        message: context.l10n.bulkArchiveConfirmBody,
        icon: AppIconConstant.archive,
        actions: <AppDialogAction>[
          AppDialogAction(
            label: context.l10n.itemActionArchive,
            isPrimary: true,
            onPressed: () async {
              try {
                await ref
                    .read(itemActionsControllerProvider.notifier)
                    .archive(items);

                if (!context.mounted) return;

                ref.read(inventorySelectionProvider.notifier).clear();
              } catch (error) {
                // Already logged by the controller.
                if (!context.mounted) return;

                SDNotice(
                  message: FailurePresenter.message(context, error),
                  kind: SDNoticeKind.error,
                ).show(context);
              }
            },
          ),
          AppDialogAction(label: context.l10n.actionCancel, onPressed: () {}),
        ],
      ),
    );
  }

  /// Clears the selection on success, so the bar leaves with the work it did.
  Future<void> _list(BuildContext context, WidgetRef ref) async {
    final bool? listed = await BulkListSheet.show(
      context,
      ref.read(selectedItemsProvider),
    );

    if (listed != true || !context.mounted) return;

    ref.read(inventorySelectionProvider.notifier).clear();
  }

  /// File the selection under a buying trip.
  ///
  /// Bulk because a trip arrives as a box of forty, and filing them one at a
  /// time on each item form is the work this screen exists to remove
  /// (hard rule 16).
  Future<void> _assignPurchase(BuildContext context, WidgetRef ref) async {
    final List<Purchase> purchases =
        ref.read(purchasesProvider).value ?? const <Purchase>[];
    final List<Item> items = ref.read(selectedItemsProvider);
    final Map<String, String> sources = ref.read(sourceNamesProvider);

    if (purchases.isEmpty) {
      SDNotice(
        message: context.l10n.itemAddPurchaseFirst,
        kind: SDNoticeKind.info,
      ).show(context);

      return;
    }

    final String? picked = await OptionPickerSheet.show<String>(
      context,
      title: context.l10n.bulkAssignPurchaseTitle(items.length),
      options: purchases
          .map(
            (Purchase purchase) => PickerOption<String>(
              value: purchase.id,
              label: DateTimeUtils.mediumDate(
                purchase.purchaseDate,
                locale: context.localeTag,
              ),
              caption: sources[purchase.sourceId],
            ),
          )
          .toList(),
    );

    if (picked == null || !context.mounted) return;

    try {
      await ref
          .read(itemActionsControllerProvider.notifier)
          .assignPurchase(
            items,
            purchases.firstWhere((Purchase row) => row.id == picked),
          );

      if (!context.mounted) return;

      ref.read(inventorySelectionProvider.notifier).clear();
    } catch (error) {
      // Already logged by the controller.
      if (!context.mounted) return;

      SDNotice(
        message: FailurePresenter.message(context, error),
        kind: SDNoticeKind.error,
      ).show(context);
    }
  }

  Future<void> _move(BuildContext context, WidgetRef ref) async {
    final List<StorageLocation> locations =
        ref.read(locationsProvider).value ?? const <StorageLocation>[];
    final Map<String, String> paths = ref.read(locationPathsProvider);
    final List<Item> items = ref.read(selectedItemsProvider);

    if (locations.isEmpty) {
      SDNotice(
        message: context.l10n.itemAddLocationFirst,
        kind: SDNoticeKind.info,
      ).show(context);

      return;
    }

    final String? picked = await OptionPickerSheet.show<String>(
      context,
      title: context.l10n.bulkMoveTitle(items.length),
      options: locations
          .map(
            (StorageLocation location) => PickerOption<String>(
              value: location.id,
              label: paths[location.id] ?? location.name,
            ),
          )
          .toList(),
    );

    if (picked == null || !context.mounted) return;

    try {
      await ref
          .read(itemActionsControllerProvider.notifier)
          .move(items, picked);

      if (!context.mounted) return;

      ref.read(inventorySelectionProvider.notifier).clear();
    } catch (error) {
      // Already logged by the controller.
      if (!context.mounted) return;

      SDNotice(
        message: FailurePresenter.message(context, error),
        kind: SDNoticeKind.error,
      ).show(context);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int count = ref.watch(inventorySelectionProvider).length;

    return Padding(
      padding: EdgeInsets.only(
        left: AppPadding.horizontal,
        right: AppPadding.horizontal,
        bottom: AppPadding.floatingBarInset(context),
      ),
      child: SDCard(
        padding: AppPadding.card,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    context.l10n.inventorySelectedCount(count),
                    style: context.textTheme.bodyMedium!.semiBold.copyWith(
                      color: context.palette.ink,
                    ),
                  ),
                ),
                SDButton(
                  label: context.l10n.commonClear,
                  variant: SDButtonVariant.secondary,
                  size: SDButtonSize.small,
                  onPressed: () =>
                      ref.read(inventorySelectionProvider.notifier).clear(),
                ),
              ],
            ),
            SizedBox(height: SDSpacingConstant.h8),
            // Its own full-width row above the three: listing is the verb a
            // whole session is made of, and reprice, move and archive are the
            // maintenance around it. Four small buttons in one row would have
            // made the main action the narrowest thing on the bar.
            SizedBox(
              width: double.infinity,
              child: SDButton(
                label: context.l10n.itemActionList,
                size: SDButtonSize.small,
                onPressed: () => _list(context, ref),
              ),
            ),
            SizedBox(height: SDSpacingConstant.h8),
            Row(
              children: <Widget>[
                Expanded(
                  child: SDButton(
                    label: context.l10n.itemActionReprice,
                    variant: SDButtonVariant.secondary,
                    size: SDButtonSize.small,
                    onPressed: () => RepriceSheet.show(
                      context,
                      ref,
                      ref.read(selectedItemsProvider),
                    ),
                  ),
                ),
                SizedBox(width: SDSpacingConstant.w8),
                Expanded(
                  child: SDButton(
                    label: context.l10n.itemActionMove,
                    variant: SDButtonVariant.secondary,
                    size: SDButtonSize.small,
                    onPressed: () => _move(context, ref),
                  ),
                ),
                SizedBox(width: SDSpacingConstant.w8),
                Expanded(
                  child: SDButton(
                    label: context.l10n.itemActionArchive,
                    variant: SDButtonVariant.secondary,
                    size: SDButtonSize.small,
                    onPressed: () => _archive(context, ref),
                  ),
                ),
              ],
            ),
            SizedBox(height: SDSpacingConstant.h8),
            // Its own row rather than a fourth in the one above: the comment
            // there holds — four small buttons in a row makes every one of
            // them the narrowest thing on the bar.
            SizedBox(
              width: double.infinity,
              child: SDButton(
                label: context.l10n.bulkAssignPurchase,
                variant: SDButtonVariant.secondary,
                size: SDButtonSize.small,
                onPressed: () => _assignPurchase(context, ref),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

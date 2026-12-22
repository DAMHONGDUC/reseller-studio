part of 'shipping_queue_screen.dart';

/// The bar that appears once parcels are ticked.
///
/// **One post-office run, one carrier, one tap** (hard rule 16). Shipping
/// twelve parcels through the per-order sheet is twelve sheets, and eleven of
/// them ask the same question — so this asks the carrier once and ships the
/// run. Tracking numbers belong to single parcels and stay on the order.
class _ShipBulkBar extends ConsumerWidget {
  const _ShipBulkBar();

  /// Asks for the carrier, then ships everything ticked.
  ///
  /// A business with no carriers on file is never asked: the field is
  /// optional at the transition (plan §29), and a picker with nothing in it
  /// is a dead end between the seller and their queue.
  Future<void> _ship(BuildContext context, WidgetRef ref) async {
    final List<Order> orders = ref.read(selectedShippingOrdersProvider);
    final List<Carrier> carriers = ref.read(activeCarriersProvider);
    String? carrier;

    if (orders.isEmpty) return;

    if (carriers.isNotEmpty) {
      carrier = await OptionPickerSheet.show<String>(
        context,
        title: context.l10n.shippingBulkCarrierTitle(orders.length),
        options: carriers
            .map(
              (Carrier item) =>
                  PickerOption<String>(value: item.name, label: item.name),
            )
            .toList(),
      );

      // Dismissing the picker cancels the run rather than shipping it
      // unlabelled: the seller opened it to answer, not to skip.
      if (carrier == null || !context.mounted) return;
    }

    try {
      await ref
          .read(orderActionsControllerProvider.notifier)
          .markManyShipped(orders, carrier: carrier);

      if (!context.mounted) return;

      ref.read(shippingSelectionProvider.notifier).clear();
      SDNotice(message: context.l10n.shippingBulkDone(orders.length))
          .show(context);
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
    final int count = ref.watch(shippingSelectionProvider).length;
    final bool isBusy = ref.watch(orderActionsControllerProvider);

    return Padding(
      padding: EdgeInsets.only(
        left: AppPadding.horizontal,
        right: AppPadding.horizontal,
        bottom: AppPadding.bottom(context),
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
                    context.l10n.shippingSelectedCount(count),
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
                      ref.read(shippingSelectionProvider.notifier).clear(),
                ),
              ],
            ),
            SizedBox(height: SDSpacingConstant.h8),
            SizedBox(
              width: double.infinity,
              child: SDButton(
                label: context.l10n.shippingBulkShip,
                busy: isBusy,
                size: SDButtonSize.small,
                onPressed: isBusy ? null : () => _ship(context, ref),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

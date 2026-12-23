part of 'order_detail_screen.dart';

/// The supplier half of a dropship sale: whether it has been ordered, what
/// it cost, and where the parcel is (`docs/plans/DROPSHIPPING_PLAN.md`).
///
/// **It owns its header and is absent on a sale with no dropship line.**
class _SupplierSection extends ConsumerWidget {
  const _SupplierSection({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Map<String, Item> items = <String, Item>{
      for (final Item item in ref.watch(itemsProvider).value ?? const <Item>[])
        item.id: item,
    };
    final List<OrderLine> dropship = <OrderLine>[
      for (final OrderLine line in order.lines)
        if (items[line.itemId]?.isDropship ?? false) line,
    ];
    final List<SupplierOrder> placed = ref.watch(
      supplierOrdersForOrderProvider(order.id),
    );

    if (dropship.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(top: AppPadding.sectionGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _OrderSectionTitle(title: context.l10n.itemSupplierSection),
          SizedBox(height: SDSpacingConstant.h8),
          for (final OrderLine line in dropship) ...<Widget>[
            _SupplierLineCard(
              order: order,
              line: line,
              supplierOrder: placed
                  .where(
                    (SupplierOrder so) =>
                        so.itemId == line.itemId &&
                        so.status != SupplierOrderStatus.cancelled,
                  )
                  .firstOrNull,
            ),
            SizedBox(height: SDSpacingConstant.h8),
          ],
        ],
      ),
    );
  }
}

/// One dropship line: the way to order it, or the order it already has.
class _SupplierLineCard extends ConsumerWidget {
  const _SupplierLineCard({
    required this.order,
    required this.line,
    required this.supplierOrder,
  });

  final Order order;
  final OrderLine line;
  final SupplierOrder? supplierOrder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SupplierProduct? product = SupplierCost.primaryFor(
      line.itemId,
      ref.watch(activeSupplierProductsProvider),
    );
    final SupplierOrder? current = supplierOrder;

    return SDCard(
      padding: AppPadding.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            line.title,
            style: context.textTheme.bodyMedium!.semiBold.copyWith(
              color: context.palette.ink,
            ),
          ),
          SizedBox(height: SDSpacingConstant.h6),
          if (current == null)
            _NotOrdered(order: order, line: line, product: product)
          else
            _Ordered(
              order: order,
              supplierOrder: current,
              shippingDays: product?.shippingDays,
            ),
        ],
      ),
    );
  }
}

class _NotOrdered extends StatelessWidget {
  const _NotOrdered({
    required this.order,
    required this.line,
    required this.product,
  });

  final Order order;
  final OrderLine line;
  final SupplierProduct? product;

  @override
  Widget build(BuildContext context) {
    final SupplierProduct? supplier = product;
    final String? url = supplier?.url;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          supplier == null
              ? context.l10n.itemSupplierNone
              : context.l10n.supplierOrderNotYet,
          style: context.textTheme.bodySmall!.copyWith(
            color: context.palette.warning,
          ),
        ),
        SizedBox(height: SDSpacingConstant.h12),
        if (url != null) ...<Widget>[
          SDButton(
            label: context.l10n.supplierOrderOpenSupplier,
            icon: AppIconConstant.openInNew,
            variant: SDButtonVariant.secondary,
            size: SDButtonSize.small,
            onPressed: () => LinkUtils.open(url),
          ),
          SizedBox(height: SDSpacingConstant.h8),
        ],
        SDButton(
          label: context.l10n.supplierOrderPlaceTitle,
          size: SDButtonSize.small,
          onPressed: supplier == null
              ? null
              : () => PlaceSupplierOrderSheet.show(
                  context,
                  order: order,
                  line: line,
                  product: supplier,
                ),
        ),
      ],
    );
  }
}

class _Ordered extends ConsumerWidget {
  const _Ordered({
    required this.order,
    required this.supplierOrder,
    required this.shippingDays,
  });

  final Order order;
  final SupplierOrder supplierOrder;
  final int? shippingDays;

  Future<void> _refund(BuildContext context, WidgetRef ref) =>
      PriceEntrySheet.show(
        context,
        title: context.l10n.supplierOrderRefundTitle,
        fieldLabel: context.l10n.supplierOrderRefundLabel,
        submitLabel: context.l10n.actionSave,
        initialPrice: supplierOrder.supplierRefund,
        onSubmit: (Money amount) => ref
            .read(supplierOrderControllerProvider.notifier)
            .recordRefund(supplierOrder, order, amount),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SupplierOrderController controller = ref.read(
      supplierOrderControllerProvider.notifier,
    );
    final DateTime now = ref.watch(clockProvider).now();
    final int? waiting = SupplierOrders.daysAwaitingShipment(
      supplierOrder,
      now,
    );
    final DateTime? arrival = SupplierOrders.estimatedArrival(
      supplierOrder,
      shippingDays,
    );
    final bool late = SupplierOrders.isLate(
      supplierOrder,
      now,
      SupplierOrderConstant.lateAfterDays,
    );
    final TextStyle muted = context.textTheme.bodySmall!.muted(context);
    final List<String> facts = <String>[
      if (supplierOrder.externalSupplierOrderId != null)
        '#${supplierOrder.externalSupplierOrderId}',
      context.money(SupplierOrders.netCost(supplierOrder)),
      if (supplierOrder.trackingNumber != null) supplierOrder.trackingNumber!,
      if (arrival != null)
        context.l10n.supplierOrderArrival(
          DateTimeUtils.mediumDate(arrival, locale: context.localeTag),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          spacing: SDSpacingConstant.w8,
          runSpacing: SDSpacingConstant.h4,
          children: <Widget>[
            SDTagPill(
              label: supplierOrder.status.label(context),
              color: supplierOrder.status.color(context),
            ),
            if (waiting != null)
              SDStatusPill(
                label: context.l10n.supplierOrderWaitingDays(waiting),
                kind: late ? SDStatusKind.danger : SDStatusKind.neutral,
              ),
          ],
        ),
        SizedBox(height: SDSpacingConstant.h6),
        Text(facts.join(' · '), style: muted.tabular),
        SizedBox(height: SDSpacingConstant.h12),
        Wrap(
          spacing: SDSpacingConstant.w8,
          runSpacing: SDSpacingConstant.h8,
          children: <Widget>[
            if (supplierOrder.status == SupplierOrderStatus.placed)
              SDButton(
                label: context.l10n.supplierOrderTrackingTitle,
                size: SDButtonSize.small,
                onPressed: () => SupplierTrackingSheet.show(
                  context,
                  supplierOrder: supplierOrder,
                  order: order,
                ),
              ),
            if (supplierOrder.status == SupplierOrderStatus.shipped)
              SDButton(
                label: context.l10n.supplierOrderMarkDelivered,
                variant: SDButtonVariant.secondary,
                size: SDButtonSize.small,
                onPressed: () => controller.markDelivered(supplierOrder),
              ),
            SDButton(
              label: context.l10n.supplierOrderRefundTitle,
              variant: SDButtonVariant.secondary,
              size: SDButtonSize.small,
              onPressed: () => _refund(context, ref),
            ),
            if (supplierOrder.status == SupplierOrderStatus.placed)
              SDButton(
                label: context.l10n.supplierOrderCancel,
                variant: SDButtonVariant.secondary,
                size: SDButtonSize.small,
                onPressed: () => controller.cancel(supplierOrder, order),
              ),
          ],
        ),
        SizedBox(height: SDSpacingConstant.h12),
        AppFieldLabel(label: context.l10n.supplierOrderInvoice),
        SizedBox(height: SDSpacingConstant.h6),
        ReceiptField(
          url: supplierOrder.invoiceUrl,
          isBusy: ref.watch(supplierOrderControllerProvider),
          onCamera: () =>
              controller.attachInvoice(supplierOrder, fromCamera: true),
          onLibrary: () =>
              controller.attachInvoice(supplierOrder, fromCamera: false),
          onRemove: () => controller.removeInvoice(supplierOrder),
        ),
      ],
    );
  }
}

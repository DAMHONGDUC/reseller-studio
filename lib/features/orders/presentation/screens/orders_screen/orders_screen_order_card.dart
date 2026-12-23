part of 'orders_screen.dart';

class _OrderCard extends ConsumerWidget {
  const _OrderCard({
    required this.order,
    required this.now,
    required this.onTap,
  });

  final Order order;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isOverdue = order.isOverdue(now) ?? false;
    final Money? profit = order.profit().netProfit;
    final Set<OrderStage>? reached = OrderProgress.reached(order);

    return SDCard(
      onTap: onTap,
      padding: AppPadding.card,
      outline: isOverdue ? context.palette.danger : null,
      // The chevron ends the title row rather than taking a column, so the
      // lines below span the card and both side insets match.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  order.lines.isEmpty
                      ? context.l10n.orderFallbackTitle(order.id)
                      : order.lines.first.title,
                  style: context.textTheme.bodyLarge!.semiBold.copyWith(
                    color: context.palette.ink,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: SDSpacingConstant.w8),
              Text(
                context.money(order.salePrice),
                style: context.textTheme.bodyLarge!.semiBold.tabular.copyWith(
                  color: context.palette.ink,
                ),
              ),
              SizedBox(width: SDSpacingConstant.w8),
              const AppRowChevron(),
            ],
          ),
          SizedBox(height: SDSpacingConstant.h8),
          Wrap(
            spacing: SDSpacingConstant.w6,
            runSpacing: SDSpacingConstant.h4,
            children: <Widget>[
              // Compact, the same presentation the Inventory row uses:
              // read-only card metadata sitting beside a title and a
              // price cannot spend a picker's padding.
              SDStatusPill(
                label: OrderStatusLabel.of(context, order.status),
                kind: _statusTone(order.status),
              ),
              AppMarketplaceTag(
                marketplaceId: order.marketplaceId,
                name: order.marketplaceName,
              ),
              if (isOverdue)
                SDStatusPill(
                  label: context.l10n.orderLate,
                  kind: SDStatusKind.danger,
                ),
            ],
          ),
          SizedBox(height: SDSpacingConstant.h8),
          Row(
            children: <Widget>[
              // Expanded, not a bare Text with a Spacer: the buyer name
              // is the one thing on this card with no length limit, so
              // it is what has to give when the row runs out of width.
              Expanded(
                child: Text(
                  order.buyerName ?? '—',
                  style: context.textTheme.bodySmall!.muted(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: SDSpacingConstant.w8),
              Text(
                '${context.l10n.orderProfitPrefix} ',
                style: context.textTheme.bodySmall!.faint(context),
              ),
              // `—` until the payout is in: nothing is approximated
              // any more (hard rule 3).
              Text(
                context.money(profit),
                style: context.textTheme.bodySmall!.semiBold.tabular.copyWith(
                  color: profit == null
                      ? context.palette.faint
                      : profit.isNegative
                      ? context.palette.loss
                      : context.palette.profit,
                ),
              ),
            ],
          ),
          if (reached != null) ...<Widget>[
            SizedBox(height: SDSpacingConstant.h12),
            _OrderProgressTrack(
              reached: reached,
              next: OrderProgress.next(order),
              isOverdue: isOverdue,
            ),
          ],
          // The one move the list can make without opening the order,
          // and the same sheet the detail's pinned button opens.
          if (order.status == OrderStatus.toShip) ...<Widget>[
            SizedBox(height: SDSpacingConstant.h12),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: SDButton(
                icon: AppIconConstant.localShipping,
                label: context.l10n.orderShipIt,
                variant: isOverdue
                    ? SDButtonVariant.primary
                    : SDButtonVariant.secondary,
                size: SDButtonSize.small,
                onPressed: () => ShipOrderSheet.show(context, order),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static SDStatusKind _statusTone(OrderStatus status) => switch (status) {
    OrderStatus.awaitingPayment => SDStatusKind.warning,
    OrderStatus.toShip => SDStatusKind.warning,
    OrderStatus.shipped => SDStatusKind.info,
    OrderStatus.delivered => SDStatusKind.success,
    OrderStatus.returnRequested => SDStatusKind.danger,
    OrderStatus.returned => SDStatusKind.neutral,
    OrderStatus.refunded => SDStatusKind.neutral,
    OrderStatus.cancelled => SDStatusKind.neutral,
  };
}

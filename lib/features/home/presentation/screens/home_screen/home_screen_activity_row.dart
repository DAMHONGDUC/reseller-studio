part of 'home_screen.dart';

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final Money? profit = order.profit().netProfit;

    return Padding(
      padding: AppPadding.row,
      child: Row(
        children: <Widget>[
          SDRoundIcon(
            AppIconConstant.shoppingBag,
            color: context.palette.muted,
          ),
          SizedBox(width: SDSpacingConstant.w12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  order.lines.isEmpty
                      ? 'Order ${order.id}'
                      : order.lines.first.title,
                  style: context.textTheme.bodyMedium!.semiBold.copyWith(
                    color: context.palette.ink,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Row(
                  children: <Widget>[
                    AppMarketplaceDot(marketplaceId: order.marketplaceId),
                    SizedBox(width: SDSpacingConstant.w6),
                    Expanded(
                      child: Text(
                        order.marketplaceName,
                        style: context.textTheme.bodySmall!.muted(context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: SDSpacingConstant.w8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                context.money(order.salePrice),
                style: context.textTheme.bodyMedium!.semiBold.tabular.copyWith(
                  color: context.palette.ink,
                ),
              ),
              // A dash rather than an approximation: the payout is not in
              // yet, so this sale's profit is unknown (hard rule 5).
              Text(
                context.money(profit),
                style: context.textTheme.bodySmall!.tabular.copyWith(
                  color: profit == null
                      ? context.palette.faint
                      : profit.isNegative
                      ? context.palette.loss
                      : context.palette.profit,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

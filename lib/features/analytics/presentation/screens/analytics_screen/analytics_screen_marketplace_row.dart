part of 'analytics_screen.dart';

class _MarketplaceRow extends StatelessWidget {
  const _MarketplaceRow({required this.row, required this.maxRevenue});

  final MarketplacePerformance row;
  final int maxRevenue;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            AppMarketplaceDot(marketplaceId: row.marketplaceId),
            SizedBox(width: SDSpacingConstant.w8),
            Expanded(
              child: Text(
                row.marketplaceName,
                style: context.textTheme.bodyMedium!.semiBold.copyWith(
                  color: context.palette.ink,
                ),
              ),
            ),
            Text(
              context.money(row.revenue),
              style: context.textTheme.bodyMedium!.tabular.copyWith(
                color: context.palette.ink,
              ),
            ),
          ],
        ),
        SizedBox(height: SDSpacingConstant.h6),
        ClipRRect(
          borderRadius: AppRadius.fullAll,
          child: LinearProgressIndicator(
            value: maxRevenue == 0 ? 0 : row.revenue.minor / maxRevenue,
            minHeight: SDSpacingConstant.h8,
            backgroundColor: context.palette.segment,
            valueColor: AlwaysStoppedAnimation<Color>(context.palette.ink),
          ),
        ),
        SizedBox(height: SDSpacingConstant.h6),
        Text(
          context.l10n.analyticsMarketplaceRowDetail(
            context.l10n.analyticsOrderCount(row.orderCount),
            context.money(row.fees),
            context.percent(row.feeRate, decimals: 1),
            context.money(row.profit),
          ),
          style: context.textTheme.bodySmall!.muted(context),
        ),
      ],
    );
  }
}

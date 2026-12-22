part of 'payouts_screen.dart';

/// One marketplace: what it owes, what it has paid, and the orders behind it.
///
/// **The awaiting figure carries its own caveat.** Where the platform has not
/// reported a fee the expected payout leans on `Marketplace.estimatedFeeRate`,
/// and a seller checking a bank statement has to know that before a mismatch
/// reads as a missing deposit rather than a fee estimate.
///
/// Only the unsettled orders are listed. The settled ones are a total, because
/// the question this screen answers is what is still outstanding — the history
/// is on each order's own detail screen.
class _MarketplaceCard extends StatelessWidget {
  const _MarketplaceCard({required this.row});

  final MarketplacePayout row;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppSectionHeader(
          title: row.marketplaceName,
          leading: AppMarketplaceDot(marketplaceId: row.marketplaceId),
          subtitle: row.awaiting.isEmpty
              ? null
              : context.l10n.payoutsAwaitingCount(row.awaiting.length),
          first: true,
        ),
        Row(
          children: <Widget>[
            Expanded(
              child: SDStatTile(
                label: context.l10n.payoutsAwaiting,
                value: context.money(row.awaitingTotal),
                caption: context.l10n.payoutsOrdersAwaiting(
                  row.awaiting.length,
                ),
                icon: AppIconConstant.hourglassTop,
              ),
            ),
            SizedBox(width: SDSpacingConstant.w12),
            Expanded(
              child: SDStatTile(
                label: context.l10n.payoutsSettled,
                value: context.money(row.settledTotal),
                caption: '${row.settled.length}',
                icon: AppIconConstant.accountBalanceWallet,
              ),
            ),
          ],
        ),
        if (row.awaiting.isNotEmpty) ...<Widget>[
          SizedBox(height: SDSpacingConstant.h12),
          AppListCard(
            children: row.awaiting.map((Order order) {
              return AppListRow(
                title: order.lines.isEmpty ? order.id : order.lines.first.title,
                subtitle: context.l10n.payoutsOrderedOn(
                  DateTimeUtils.mediumDate(
                    order.orderedAt,
                    locale: context.localeTag,
                  ),
                ),
                icon: AppIconConstant.receiptLong,
                trailingText: context.money(
                  PayoutReconciliation.expected(order),
                ),
                showChevron: false,
                onTap: () => SettleOrderSheet.show(context, order),
              );
            }).toList(),
          ),
        ],
        SizedBox(height: AppPadding.sectionGap),
      ],
    );
  }
}

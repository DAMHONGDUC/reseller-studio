part of 'item_detail_screen.dart';

class _ListingRow extends StatelessWidget {
  const _ListingRow({required this.listing});

  final Listing listing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppPadding.rowNoGutter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  listing.marketplaceName,
                  style: context.textTheme.bodyMedium!.semiBold.copyWith(
                    color: context.palette.ink,
                  ),
                ),
              ),
              Text(
                context.money(listing.price),
                style: context.textTheme.bodyMedium!.tabular.copyWith(
                  color: context.palette.ink,
                ),
              ),
            ],
          ),
          SizedBox(height: SDSpacingConstant.h6),
          Row(
            children: <Widget>[
              SDStatusPill(
                label: listing.status.name,
                kind: listing.status == ListingStatus.error
                    ? SDStatusKind.danger
                    : listing.status.isLive
                    ? SDStatusKind.success
                    : SDStatusKind.neutral,
              ),
              if (listing.viewCount != null) ...<Widget>[
                SizedBox(width: SDSpacingConstant.w8),
                Text(
                  context.l10n.listingViewCount(listing.viewCount!),
                  style: context.textTheme.bodySmall!.faint(context),
                ),
              ],
            ],
          ),
          // The platform's own rejection message. Surfaced deliberately: it is
          // the seller's action item, not the kind of internal error hard rule 6
          // forbids showing.
          if (listing.lastError != null) ...<Widget>[
            SizedBox(height: SDSpacingConstant.h6),
            Text(
              listing.lastError!,
              style: context.textTheme.bodySmall!.copyWith(
                color: context.palette.danger,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

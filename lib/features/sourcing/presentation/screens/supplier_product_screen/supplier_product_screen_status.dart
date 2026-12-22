part of 'supplier_product_screen.dart';

/// What an order costs, when the figures were last checked, and the next
/// move: list it, or open the item it already stocks.
class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.product,
    required this.isBusy,
    required this.onListIt,
    required this.onOpenItem,
    required this.onChecked,
    required this.onSample,
  });

  final SupplierProduct product;
  final bool isBusy;
  final VoidCallback onListIt;
  final VoidCallback onOpenItem;
  final VoidCallback onChecked;
  final VoidCallback onSample;

  @override
  Widget build(BuildContext context) {
    final DateTime? checked = product.lastCheckedAt;
    final TextStyle figure = context.textTheme.titleMedium!.tabular.copyWith(
      color: context.palette.ink,
    );

    return AppSection(
      title: context.l10n.supplierProductLandedCost,
      first: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(context.money(SupplierCost.landed(product)), style: figure),
          SizedBox(height: SDSpacingConstant.h4),
          Text(
            checked == null
                ? context.l10n.supplierProductNeverChecked
                : context.l10n.supplierProductCheckedOn(
                    DateTimeUtils.mediumDate(
                      checked,
                      locale: context.localeTag,
                    ),
                  ),
            style: context.textTheme.bodySmall!.muted(context),
          ),
          SizedBox(height: SDSpacingConstant.h12),
          if (product.itemId == null)
            SDButton(
              label: context.l10n.supplierProductListIt,
              size: SDButtonSize.small,
              onPressed: isBusy ? null : onListIt,
            )
          else
            SDButton(
              label: context.l10n.supplierProductOpenItem,
              variant: SDButtonVariant.secondary,
              size: SDButtonSize.small,
              onPressed: onOpenItem,
            ),
          SizedBox(height: SDSpacingConstant.h8),
          SDButton(
            label: context.l10n.supplierProductMarkChecked,
            variant: SDButtonVariant.secondary,
            size: SDButtonSize.small,
            onPressed: isBusy ? null : onChecked,
          ),
          SizedBox(height: SDSpacingConstant.h8),
          SDButton(
            label: context.l10n.supplierProductOrderSample,
            variant: SDButtonVariant.secondary,
            size: SDButtonSize.small,
            onPressed: isBusy ? null : onSample,
          ),
        ],
      ),
    );
  }
}

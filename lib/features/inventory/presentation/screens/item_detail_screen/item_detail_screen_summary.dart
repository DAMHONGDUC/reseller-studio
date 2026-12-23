part of 'item_detail_screen.dart';

/// The top of Item detail: what the item is and the three figures a seller
/// opens it for, before any section (`docs/plans/UI_POLISH_PLAN.md`).
///
/// Quiet on purpose — no hero, no tint: the screen keeps its one loud
/// element for whatever needs attention.
class _SummaryBlock extends StatelessWidget {
  const _SummaryBlock({required this.item, super.key});

  final Item item;

  @override
  Widget build(BuildContext context) {
    final String? photo = item.photoUrls.isEmpty ? null : item.photoUrls.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Hero(
              tag: ItemCard.photoHeroTag(item.id),
              child: AppPhoto(
                url: photo,
                size: ItemCardMetricConstant.thumbnail,
              ),
            ),
            SizedBox(width: SDSpacingConstant.w12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleMedium!.semiBold.copyWith(
                      color: context.palette.ink,
                    ),
                  ),
                  SizedBox(height: SDSpacingConstant.h4),
                  Wrap(
                    spacing: SDSpacingConstant.w6,
                    runSpacing: SDSpacingConstant.h4,
                    children: <Widget>[
                      SDTagPill(
                        label: item.status.label(context),
                        color: item.status.color(context),
                      ),
                      if (item.isDropship)
                        SDTagPill(
                          label: item.fulfilment.label(context),
                          color: item.fulfilment.color(context),
                        ),
                      if (item.condition != null)
                        SDTagPill(
                          label: item.condition!.label(context),
                          color: item.condition!.color(context),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: SDSpacingConstant.h12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _Figure(
              label: context.l10n.itemCost,
              value: context.money(item.purchasePrice),
              align: CrossAxisAlignment.start,
            ),
            _Figure(
              label: context.l10n.itemExpectedPrice,
              value: context.money(item.expectedPrice),
              align: CrossAxisAlignment.center,
            ),
            _Figure(
              label: context.l10n.commonQuantity,
              value: '${item.quantityOnHand}',
              align: CrossAxisAlignment.end,
            ),
          ],
        ),
      ],
    );
  }
}

/// One figure in the summary: a label over its value.
///
/// The row spreads them edge to edge, so each lines up with its own edge.
class _Figure extends StatelessWidget {
  const _Figure({
    required this.label,
    required this.value,
    required this.align,
  });

  final String label;
  final String value;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) {
    return Flexible(
      child: Column(
        crossAxisAlignment: align,
        children: <Widget>[
          Text(label, style: context.textTheme.bodySmall!.muted(context)),
          SizedBox(height: SDSpacingConstant.h2),
          AnimatedSwitcher(
            duration: SDMotion.of(context, SDMotion.fast),
            child: Text(
              value,
              key: ValueKey<String>(value),
              style: context.textTheme.titleMedium!.tabular.copyWith(
                color: context.palette.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

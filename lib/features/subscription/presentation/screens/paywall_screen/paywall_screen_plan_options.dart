part of 'paywall_screen.dart';

/// The billing periods side by side. The button that buys the selected one is
/// pinned below the scroll — `_PaywallPurchaseAction`.
class _PaywallPlanOptions extends ConsumerWidget {
  const _PaywallPlanOptions({required this.offerings});

  final List<PlanOffering> offerings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final BillingPeriod period = ref.watch(paywallSelectionProvider);
    final PlanOffering? selected = PlanOfferingCatalogue.selected(
      offerings,
      period,
    );

    // The cards carry different content — one of them wears the badge — and
    // two option cards of different heights read as a layout bug.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int index = 0; index < offerings.length; index++) ...<Widget>[
            if (index > 0) SizedBox(width: SDSpacingConstant.w12),
            Expanded(
              child: _PaywallPlanOption(
                offering: offerings[index],
                isSelected: offerings[index].period == selected?.period,
                isBestValue: PlanOfferingCatalogue.isBestValue(
                  offerings[index],
                  offerings,
                ),
                onSelected: () => ref
                    .read(paywallSelectionProvider.notifier)
                    .select(offerings[index].period),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One billing period, as a card the seller picks.
///
/// **Selection is a border, a filled mark and — on the recommended one — a
/// badge.** Colour is never the only signal, so the chosen card also swaps its
/// radio for a check.
class _PaywallPlanOption extends StatelessWidget {
  const _PaywallPlanOption({
    required this.offering,
    required this.isSelected,
    required this.isBestValue,
    required this.onSelected,
  });

  final PlanOffering offering;
  final bool isSelected;
  final bool isBestValue;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final PlanIntroOffer? intro = offering.introOffer;
    final String? trial = intro != null && intro.isFree
        ? context.l10n.paywallTrialTag(intro.duration(context))
        : null;

    return SDCard(
      padding: EdgeInsets.all(SDSpacingConstant.w12),
      onTap: onSelected,
      semanticLabel:
          '${SubscriptionLabels.periodName(offering.period)}, '
          '${offering.formattedPrice} ${SubscriptionLabels.period(offering.period)}'
          '${trial == null ? '' : ', $trial'}',
      outline: isSelected ? context.palette.primary : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  SubscriptionLabels.periodName(offering.period),
                  style: context.textTheme.labelLarge!.semiBold.copyWith(
                    color: context.palette.ink,
                  ),
                ),
              ),
              SDIcon(
                isSelected
                    ? AppIconConstant.checkCircle
                    : AppIconConstant.radioButtonUnchecked,
                size: SDIconSize.small,
                color: isSelected
                    ? context.palette.primary
                    : context.palette.faint,
              ),
            ],
          ),
          SizedBox(height: SDSpacingConstant.h8),
          Text(
            offering.formattedPrice,
            style: context.textTheme.titleMedium!.semiBold.copyWith(
              color: context.palette.ink,
            ),
          ),
          Text(
            SubscriptionLabels.period(offering.period),
            style: context.textTheme.bodySmall!.copyWith(
              color: context.palette.muted,
            ),
          ),
          if (trial != null)
            Text(
              trial,
              style: context.textTheme.bodySmall!.semiBold.copyWith(
                color: context.palette.primary,
              ),
            ),
          if (isBestValue) ...<Widget>[
            SizedBox(height: SDSpacingConstant.h8),
            const SDStatusPill(
              label: SubscriptionLabels.bestValue,
              kind: SDStatusKind.success,
            ),
          ],
        ],
      ),
    );
  }
}

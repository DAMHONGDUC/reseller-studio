part of 'offers_screen.dart';

/// One offer, with the three answers on it.
///
/// **The discount is spelled out.** "$22 (35% below asking)" is a decision;
/// "$22" is arithmetic the seller has to do while a clock runs, and that is
/// how offers get ignored until they lapse.
class _OfferCard extends ConsumerWidget {
  const _OfferCard({required this.offer});

  final Offer offer;

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
    String done,
  ) async {
    try {
      await action();

      if (!context.mounted) return;

      SDNotice(message: done).show(context);
    } catch (error) {
      // Already logged by the controller.
      if (!context.mounted) return;

      SDNotice(
        message: FailurePresenter.message(context, error),
        kind: SDNoticeKind.error,
      ).show(context);
    }
  }

  Future<void> _confirmAccept(BuildContext context, WidgetRef ref) async {
    final PlanBlock block = ref.read(addOrderBlockProvider);

    if (block != PlanBlock.none) {
      await PlanBlockSheet.show(
        context,
        block: block,
        plan: ref.read(currentPlanProvider),
      );

      return;
    }

    await AppDialog.show(
      context,
      AppDialog(
        title: context.l10n.offerAcceptTitle(context.money(offer.amount)),
        message: context.l10n.offerAcceptBody,
        actions: <AppDialogAction>[
          AppDialogAction(
            label: context.l10n.offerAccept,
            isPrimary: true,
            onPressed: () => _run(
              context,
              () => ref
                  .read(offerActionsControllerProvider.notifier)
                  .accept(offer),
              context.l10n.offerAccepted,
            ),
          ),
          AppDialogAction(label: context.l10n.actionCancel, onPressed: () {}),
        ],
      ),
    );
  }

  /// How long is left, in the words a seller reacts to.
  static String? _deadline(BuildContext context, Offer offer, DateTime now) {
    final DateTime? expires = offer.expiresAt;

    if (expires == null || !offer.needsAction) return null;

    final Duration left = expires.difference(now);

    if (left.isNegative) return context.l10n.offerFilterExpired;
    if (left.inHours < 1) return context.l10n.offerUnderAnHourLeft;
    if (left.inHours < 24) return context.l10n.offerHoursLeft(left.inHours);

    return context.l10n.offerDaysLeft(left.inDays);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DateTime now = ref.watch(clockProvider).now();
    final bool isBusy = ref.watch(offerActionsControllerProvider);
    final bool canAct = offer.needsAction && !offer.hasExpired(now);
    final String? deadline = _deadline(context, offer, now);

    // What the offer is measured against is that marketplace's own listing:
    // the item carries no price of its own, and an offer made on Depop says
    // nothing about what eBay is asking.
    final Money? listed =
        (ref.watch(listingsProvider).value ?? const <Listing>[])
            .where(
              (Listing row) =>
                  row.itemId == offer.itemId &&
                  row.marketplaceId == offer.marketplaceId,
            )
            .firstOrNull
            ?.price;

    final double? discount = offer.discountFrom(listed);

    // What accepting would actually leave. The card used to answer "how far
    // below asking" and stop there, which is the arithmetic and not the
    // decision.
    final Item? item = ref.watch(itemProvider(offer.itemId)).value;
    final OfferEvaluation evaluation = OfferEvaluation.of(
      offer,
      feeRate: ref.watch(planningFeeRateProvider),
      cost: item?.purchasePrice,
      minimumPrice: item?.minimumPrice,
    );

    return SDCard(
      onTap: () => context.push(AppRoutes.item(offer.itemId)),
      padding: AppPadding.card,
      outline: canAct && (offer.expiresAt?.difference(now).inHours ?? 99) < 24
          ? context.palette.warning
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        offer.itemTitle,
                        style: context.textTheme.bodyLarge!.semiBold.copyWith(
                          color: context.palette.ink,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: SDSpacingConstant.w8),
                    Text(
                      context.money(offer.amount),
                      style: context.textTheme.titleMedium!.semiBold.tabular
                          .copyWith(color: context.palette.ink),
                    ),
                  ],
                ),
                SizedBox(height: SDSpacingConstant.h6),
                Text(
                  <String>[
                    offer.marketplaceName,
                    if (listed != null)
                      context.l10n.offerAsking(context.money(listed)),
                    if (discount != null)
                      context.l10n.offerBelowAsking(context.percent(discount)),
                    if (offer.buyerName != null) offer.buyerName!,
                  ].join(' · '),
                  style: context.textTheme.bodySmall!.faint(context),
                ),
                SizedBox(height: SDSpacingConstant.h6),
                Text(
                  evaluation.isBelowFloor
                      ? context.l10n.offerBelowFloor(
                          context.money(evaluation.floor),
                        )
                      : context.l10n.offerLeaves(
                          context.money(evaluation.profit),
                        ),
                  style: context.textTheme.bodySmall!.semiBold.copyWith(
                    // Red only when it is actually a loss or under the
                    // seller's own line. An unknown cost is not a warning —
                    // a red line on every uncosted item is one nobody reads.
                    color: evaluation.isLoss || evaluation.isBelowFloor
                        ? context.palette.loss
                        : context.palette.muted,
                  ),
                ),
                if (offer.message != null) ...<Widget>[
                  SizedBox(height: SDSpacingConstant.h6),
                  Text(
                    context.l10n.offerMessageQuote(offer.message!),
                    style: context.textTheme.bodySmall!.muted(context),
                  ),
                ],
                SizedBox(height: SDSpacingConstant.h8),
                Wrap(
                  spacing: SDSpacingConstant.w6,
                  runSpacing: SDSpacingConstant.h4,
                  children: <Widget>[
                    if (deadline != null)
                      SDStatusPill(label: deadline, kind: SDStatusKind.warning),
                    if (offer.counterAmount != null)
                      SDStatusPill(
                        label: context.l10n.offerCountered(
                          context.money(offer.counterAmount),
                        ),
                        kind: SDStatusKind.neutral,
                      ),
                    if (offer.respondedAt != null)
                      SDStatusPill(
                        label: DateTimeUtils.shortDate(
                          offer.respondedAt!,
                          locale: context.localeTag,
                        ),
                        kind: SDStatusKind.neutral,
                      ),
                  ],
                ),
                if (canAct) ...<Widget>[
                  SizedBox(height: SDSpacingConstant.h12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: SDButton(
                          label: context.l10n.offerAccept,
                          busy: isBusy,
                          size: SDButtonSize.small,
                          onPressed: () => _confirmAccept(context, ref),
                        ),
                      ),
                      SizedBox(width: SDSpacingConstant.w8),
                      Expanded(
                        child: SDButton(
                          label: context.l10n.offerCounter,
                          variant: SDButtonVariant.secondary,
                          size: SDButtonSize.small,
                          onPressed: () => _CounterSheet.show(context, offer),
                        ),
                      ),
                      SizedBox(width: SDSpacingConstant.w8),
                      Expanded(
                        child: SDButton(
                          label: context.l10n.offerDecline,
                          variant: SDButtonVariant.secondary,
                          size: SDButtonSize.small,
                          onPressed: () => _run(
                            context,
                            () => ref
                                .read(offerActionsControllerProvider.notifier)
                                .decline(offer),
                            context.l10n.offerDeclined,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: SDSpacingConstant.w8),
          const AppRowChevron(),
        ],
      ),
    );
  }
}

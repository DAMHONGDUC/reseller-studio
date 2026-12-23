import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/constants/app_icon_constant.dart';
import '../../../../../core/error/failure_presenter.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/money/money.dart';
import '../../../../../core/router/app_routes.dart';
import '../../../../../core/theme/app_padding.dart';
import '../../../../../core/theme/app_theme_context.dart';
import '../../../../../core/utils/date_time_utils.dart';
import '../../../../../core/widgets/app_dialog.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../../core/widgets/app_list_row.dart';
import '../../../../inventory/domain/entities/item.dart';
import '../../../domain/entities/purchase.dart';
import '../../../providers.dart';
import '../../controllers/sourcing_controller.dart';

/// One buying trip, and everything bought on it (plan §11).
///
/// **The gap between the receipt total and the sum of the item costs is shown,
/// not hidden.** A $40 box lot yielding eleven items is apportioned by
/// judgement, and the two figures legitimately disagree — a screen that
/// silently reconciled them would be rewriting what the seller actually paid.
class PurchaseDetailScreen extends ConsumerWidget {
  const PurchaseDetailScreen({required this.purchaseId, super.key});

  final String purchaseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Purchase> purchases =
        ref.watch(purchasesProvider).value ?? const <Purchase>[];
    final Purchase? purchase = purchases
        .where((Purchase row) => row.id == purchaseId)
        .firstOrNull;

    if (purchase == null) {
      return SDScaffold(
        header: AppHeader(title: context.l10n.workflowPurchase),
        body: SDEmptyState(
          icon: AppIconConstant.searchOff,
          title: context.l10n.sourcingPurchaseNotFound,
          kind: SDEmptyKind.page,
          body: context.l10n.commonMayHaveBeenDeleted,
        ),
      );
    }

    final List<Item> items =
        ref.watch(itemsForPurchaseProvider(purchaseId)).value ?? const <Item>[];

    final Money? apportioned = items
        .map((Item item) => item.purchasePrice)
        .totalOfKnown();

    return SDScaffold(
      header: AppHeader(
        title: DateTimeUtils.mediumDate(
          purchase.purchaseDate,
          locale: context.localeTag,
        ),
        subtitle: ref.watch(sourceNamesProvider)[purchase.sourceId],
      ),
      body: ListView(
        padding: AppPadding.screen(context),
        children: <Widget>[
          SizedBox(height: AppPadding.topGap),
          Row(
            children: <Widget>[
              Expanded(
                child: SDStatTile(
                  label: context.l10n.sourcingReceiptTotal,
                  value: context.money(purchase.totalCost),
                  icon: AppIconConstant.receipt,
                ),
              ),
              SizedBox(width: SDSpacingConstant.w8),
              Expanded(
                child: SDStatTile(
                  label: context.l10n.sourcingApportioned,
                  value: context.money(apportioned),
                  caption: '${items.length} items',
                  icon: AppIconConstant.function,
                ),
              ),
            ],
          ),
          if (purchase.totalCost != null && apportioned != null) ...<Widget>[
            SizedBox(height: SDSpacingConstant.h12),
            _ApportionmentNote(gap: purchase.totalCost! - apportioned),
          ],
          if (purchase.totalCost != null && items.isNotEmpty) ...<Widget>[
            SizedBox(height: SDSpacingConstant.h12),
            _ApportionButton(total: purchase.totalCost!, items: items),
          ],
          if (purchase.notes != null) ...<Widget>[
            SizedBox(height: AppPadding.sectionGap),
            SDCard(
              padding: AppPadding.card,
              child: Text(
                purchase.notes!,
                style: context.textTheme.bodyMedium!.muted(context),
              ),
            ),
          ],
          SizedBox(height: AppPadding.sectionGap),
          Text(
            context.l10n.commonItems,
            style: context.textTheme.titleSmall!.semiBold.copyWith(
              color: context.palette.ink,
            ),
          ),
          SizedBox(height: SDSpacingConstant.h8),
          if (items.isEmpty)
            SDCard(
              padding: AppPadding.card,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    context.l10n.sourcingNothingIsLinkedToThisPurchase,
                    style: context.textTheme.bodyMedium!.muted(context),
                  ),
                  SizedBox(height: SDSpacingConstant.h12),
                  // The way in, at the moment the seller is looking at the
                  // receipt: the intake flow is what files items under it, and
                  // it was reachable only from a sixteen-row list on Home.
                  SDButton(
                    label: context.l10n.sourcingTakeItemsIn,
                    variant: SDButtonVariant.secondary,
                    onPressed: () => context.push(AppRoutes.intake),
                  ),
                ],
              ),
            )
          else
            AppListCard(
              children: items.map((Item item) {
                return AppListRow(
                  title: item.title,
                  subtitle: item.status.name,
                  trailingText: context.money(item.purchasePrice),
                  onTap: () => context.push(AppRoutes.item(item.id)),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

/// Writes each linked item its share of the receipt.
///
/// **The one place a cost is apportioned rather than measured**, and it says
/// so: the receipt stays the fact, and this is the seller deciding which item
/// carried how much of it. A box lot of twelve is otherwise twelve trips to
/// twelve item forms, which is why nobody did it.
class _ApportionButton extends ConsumerWidget {
  const _ApportionButton({required this.total, required this.items});

  final Money total;
  final List<Item> items;

  Future<void> _apportion(BuildContext context, WidgetRef ref) async {
    // **Asked first when it would overwrite a cost somebody typed.** The
    // spread is a judgement, and a seller who costed three items by hand is
    // the one person who knows the split is already right.
    final int costed = items
        .where((Item item) => item.purchasePrice != null)
        .length;

    if (costed > 0) {
      bool confirmed = false;

      await AppDialog.show(
        context,
        AppDialog(
          title: context.l10n.sourcingApportionConfirmTitle,
          message: context.l10n.sourcingApportionConfirmBody(costed),
          icon: AppIconConstant.function,
          actions: <AppDialogAction>[
            AppDialogAction(
              label: context.l10n.sourcingApportionAction,
              isPrimary: true,
              onPressed: () => confirmed = true,
            ),
            AppDialogAction(label: context.l10n.actionCancel, onPressed: () {}),
          ],
        ),
      );

      if (!confirmed || !context.mounted) return;
    }

    try {
      await ref
          .read(sourcingControllerProvider.notifier)
          .apportion(items, total);

      if (!context.mounted) return;

      SDNotice(message: context.l10n.sourcingApportionDone(items.length))
          .show(context);
    } catch (error) {
      // Already logged by the controller.
      if (!context.mounted) return;

      SDNotice(
        message: FailurePresenter.message(context, error),
        kind: SDNoticeKind.error,
      ).show(context);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isBusy = ref.watch(sourcingControllerProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SDButton(
          label: context.l10n.sourcingApportionAction,
          busy: isBusy,
          variant: SDButtonVariant.secondary,
          onPressed: isBusy ? null : () => _apportion(context, ref),
        ),
        SizedBox(height: SDSpacingConstant.h6),
        Text(
          context.l10n.sourcingApportionHelp,
          style: context.textTheme.bodySmall!.faint(context),
        ),
      ],
    );
  }
}

/// Says out loud whether the item costs add up to the receipt.
class _ApportionmentNote extends StatelessWidget {
  const _ApportionmentNote({required this.gap});

  /// Receipt total minus what has been apportioned. Positive means there is
  /// cost still to spread across items.
  final Money gap;

  @override
  Widget build(BuildContext context) {
    if (gap.isZero) {
      return SDCard(
        padding: AppPadding.card,
        child: Text(
          context.l10n.sourcingEveryPennyOfThisReceiptIs,
          style: context.textTheme.bodySmall!.copyWith(
            color: context.palette.success,
          ),
        ),
      );
    }

    final bool isUnder = gap.isPositive;

    return SDCard(
      padding: AppPadding.card,
      child: Text(
        isUnder
            ? context.l10n.sourcingReceiptUnassigned(context.money(gap))
            : context.l10n.sourcingReceiptOverAssigned(context.money(-gap)),
        style: context.textTheme.bodySmall!.copyWith(
          color: context.palette.warning,
        ),
      ),
    );
  }
}

import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/constants/app_icon_constant.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/router/app_routes.dart';
import '../../../../../core/theme/app_padding.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_theme_context.dart';
import '../../../../../core/utils/date_time_utils.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../../core/widgets/app_photo.dart';
import '../../../../../core/widgets/app_row_chevron.dart';
import '../../../../../core/widgets/app_sheet.dart';
import '../../../../../core/widgets/app_stat_tile_row.dart';
import '../../../providers.dart';

part 'receipts_screen_preview.dart';

/// Receipts (plan §18) — every piece of paperwork, in one place.
///
/// **There is no separate receipts collection.** A receipt is a file attached
/// to a purchase or an expense, and both already carry one; a second source of
/// truth would be two places that can disagree about whether a purchase has
/// its paperwork. See `receipts/providers.dart`.
///
/// The count that matters is at the top and it is the **missing** one. "You
/// have 14 receipts" is trivia; "9 records have none" is the thing a seller
/// wants to know the week before a tax deadline.
class ReceiptsScreen extends ConsumerWidget {
  const ReceiptsScreen({super.key});

  /// How large a thumbnail is in the grid. Big enough to recognise a shop's
  /// paper by its shape, which is how anyone actually finds one.
  static double get tileSize => SDSpacingConstant.r64 * 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<ReceiptEntry> receipts = ref.watch(receiptsProvider);
    final int missing = ref.watch(missingReceiptCountProvider);

    return SDScaffold(
      header: AppHeader(title: context.l10n.moreReceipts),
      body: ListView(
        padding: AppPadding.screen(context),
        children: <Widget>[
          SizedBox(height: AppPadding.topGap),
          AppStatTileRow(
            left: SDStatTile(
              label: context.l10n.receiptAttached,
              value: '${receipts.length}',
              icon: AppIconConstant.description,
            ),
            right: SDStatTile(
              label: context.l10n.receiptsMissing,
              value: '$missing',
              caption: 'Purchases and expenses with no document',
              tone: missing > 0 ? context.palette.loss : null,
              icon: AppIconConstant.warning,
            ),
          ),
          SizedBox(height: AppPadding.sectionGap),
          if (receipts.isEmpty)
            SDEmptyState(
              icon: AppIconConstant.description,
              title: context.l10n.receiptsNoReceiptsYet,
              kind: SDEmptyKind.page,
              body: context.l10n.receiptsPhotographAReceiptWhenYouRecord,
            )
          else
            for (final ReceiptEntry receipt in receipts) ...<Widget>[
              _ReceiptRow(receipt: receipt),
              SizedBox(height: AppPadding.listItemGap),
            ],
        ],
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({required this.receipt});

  final ReceiptEntry receipt;

  @override
  Widget build(BuildContext context) {
    return SDCard(
      onTap: () => _ReceiptPreview.show(context, receipt),
      padding: AppPadding.card,
      child: Row(
        children: <Widget>[
          AppPhoto(url: receipt.url, size: SDSpacingConstant.r64),
          SizedBox(width: SDSpacingConstant.w12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  receipt.title,
                  style: context.textTheme.bodyMedium!.semiBold.copyWith(
                    color: context.palette.ink,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: SDSpacingConstant.h2),
                Text(
                  context.l10n.receiptSubtitle(
                    switch (receipt.kind) {
                      ReceiptKind.purchase => context.l10n.receiptKindPurchase,
                      ReceiptKind.expense => context.l10n.receiptKindExpense,
                      ReceiptKind.supplierOrder =>
                        context.l10n.receiptKindSupplierOrder,
                    },
                    DateTimeUtils.mediumDate(
                      receipt.date,
                      locale: context.localeTag,
                    ),
                  ),
                  style: context.textTheme.bodySmall!.faint(context),
                ),
              ],
            ),
          ),
          Text(
            context.money(receipt.amount),
            style: context.textTheme.bodyMedium!.tabular.copyWith(
              color: context.palette.ink,
            ),
          ),
          SizedBox(width: SDSpacingConstant.w8),
          const AppRowChevron(),
        ],
      ),
    );
  }
}

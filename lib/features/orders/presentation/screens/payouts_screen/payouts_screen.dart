import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/constants/app_icon_constant.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/router/app_routes.dart';
import '../../../../../core/theme/app_padding.dart';
import '../../../../../core/theme/app_theme_context.dart';
import '../../../../../core/utils/date_time_utils.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../../core/widgets/app_list_row.dart';
import '../../../../../core/widgets/app_marketplace_tag.dart';
import '../../../../../core/widgets/app_pinned_action.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../domain/entities/order.dart';
import '../../../domain/services/payout_reconciliation.dart';
import '../../../providers.dart';
import '../../widgets/settlement_sheet.dart';

part 'payouts_screen_marketplace_card.dart';

/// Payouts — what each marketplace owes, against what it has paid (plan §8).
///
/// **`Order.payout` was writable and nothing read it in aggregate.** A blank
/// payout on one order's detail screen is invisible; forty of them is a
/// deposit that never arrived, and this is the screen where that shows up.
///
/// Grouped by marketplace because that is how the money arrives — one deposit
/// per platform, covering many orders — so reconciling a bank statement means
/// comparing one figure here against one line there.
class PayoutsScreen extends ConsumerWidget {
  const PayoutsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<MarketplacePayout> rows = ref.watch(marketplacePayoutsProvider);
    final int awaiting = ref.watch(ordersAwaitingPayoutProvider);
    final bool settledUp = awaiting == 0;

    if (rows.isEmpty) {
      return SDScaffold(
        header: AppHeader(title: context.l10n.payoutsTitle),
        body: SDEmptyState(
          icon: AppIconConstant.accountBalance,
          title: context.l10n.payoutsNoSalesYet,
          kind: SDEmptyKind.page,
          body: context.l10n.payoutsNoSalesYetNote,
        ),
      );
    }

    return SDScaffold(
      header: AppHeader(title: context.l10n.payoutsTitle),
      body: Column(
        children: <Widget>[
          Expanded(
            child: ListView(
              padding: AppPadding.screen(context),
              children: <Widget>[
                SizedBox(height: AppPadding.topGap),
                // Said once at the top rather than repeated on every card: the
                // useful fact is that nothing is outstanding anywhere.
                if (settledUp) ...<Widget>[
                  SDStatTile(
                    label: context.l10n.payoutsNothingOutstanding,
                    value: context.l10n.payoutsNothingOutstandingNote,
                    icon: AppIconConstant.checkCircle,
                    tone: context.palette.profit,
                  ),
                  SizedBox(height: AppPadding.sectionGap),
                ],
                for (final MarketplacePayout row in rows)
                  _MarketplaceCard(row: row),
                SizedBox(height: AppPadding.bottomGap),
              ],
            ),
          ),
          // **The screen's whole point once nothing is estimated.** Every one
          // of these orders is a profit figure the app cannot show, so the
          // action is the queue itself rather than a per-row sheet
          // (hard rule 16).
          if (!settledUp)
            AppPinnedAction(
              label: context.l10n.payoutsRecordAll(awaiting),
              icon: AppIconConstant.payments,
              onPressed: () => context.push(AppRoutes.recordPayouts),
            ),
        ],
      ),
    );
  }
}

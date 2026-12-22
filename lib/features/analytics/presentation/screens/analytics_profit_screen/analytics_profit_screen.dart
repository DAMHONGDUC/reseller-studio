import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/money/money.dart';
import '../../../../../core/theme/app_padding.dart';
import '../../../../../core/theme/app_theme_context.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../expenses/domain/entities/expense.dart';
import '../../../../expenses/providers.dart';
import '../../../domain/entities/analytics_summary.dart';
import '../../../providers.dart';
import '../../widgets/metric_card.dart';

/// Profit (plan §9) — the statement, in full.
///
/// ```text
/// Revenue
/// - COGS
/// - Platform fees
/// - Shipping
/// - Other expenses
/// ----------------
/// Net Profit
/// ```
///
/// **Nothing here is stored** (hard rule 3). Correcting a fee on one order
/// corrects every line at once, and a report run next year over the same data
/// produces the same number.
///
/// When any sold item has no recorded cost the bottom line is `—`, not a
/// number built on the ones that do. Treating a missing cost as zero would
/// report the whole sale price as profit — the single most misleading thing
/// this app could say.
class AnalyticsProfitScreen extends ConsumerWidget {
  const AnalyticsProfitScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AnalyticsSummary summary = ref.watch(analyticsSummaryProvider);
    final List<Expense> expenses =
        ref.watch(expensesProvider).value ?? const <Expense>[];

    // Only expenses not already attributed to an order — a shipping label
    // charged to an order is inside that order's shipping cost, and counting
    // it twice understates profit.
    final Money? overheads = expenses
        .where((Expense expense) => expense.orderId == null)
        .map((Expense expense) => expense.amount)
        .totalOrNull();

    final Money? profit = summary.netProfit;

    return SDScaffold(
      header: AppHeader(title: context.l10n.orderProfitPrefix),
      body: ListView(
        padding: AppPadding.screen(context),
        children: <Widget>[
          SizedBox(height: AppPadding.topGap),
          MetricCard(
            title: context.l10n.analyticsTheStatement,
            rows: <Widget>[
              MetricRow(
                label: context.l10n.commonRevenue,
                value: context.money(summary.revenue),
              ),
              MetricRow(
                label: context.l10n.analyticsCostOfGoodsSold,
                value: context.money(summary.costOfGoodsSold),
              ),
              MetricRow(
                label: context.l10n.orderOtherExpenses,
                value: context.money(overheads),
                caption: 'Overheads not charged to an order',
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: SDSpacingConstant.h8),
                child: const SDDivider(),
              ),
              MetricRow(
                label: context.l10n.commonNetProfit,
                value: context.money(profit),
                isEmphasis: true,
                // An em dash is not a figure, so it is never tinted as good
                // or bad news.
                valueColor: profit == null
                    ? null
                    : profit.isNegative
                    ? context.palette.loss
                    : context.palette.profit,
              ),
              MetricRow(
                label: context.l10n.commonMargin,
                value: context.percent(summary.margin, decimals: 1),
                caption: 'How much of each unit taken you kept',
              ),
            ],
          ),
          if (!summary.isProfitComplete) ...<Widget>[
            SizedBox(height: SDSpacingConstant.h16),
            SDCard(
              padding: AppPadding.card,
              child: Text(
                context.l10n.analyticsSomeSoldItemsHaveNoRecorded,
                style: context.textTheme.bodySmall!.copyWith(
                  color: context.palette.warning,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

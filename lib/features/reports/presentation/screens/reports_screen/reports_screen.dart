import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/constants/app_icon_constant.dart';
import '../../../../../core/error/failure_presenter.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/money/money.dart';
import '../../../../../core/theme/app_padding.dart';
import '../../../../../core/theme/app_theme_context.dart';
import '../../../../../core/time/app_clock.dart';
import '../../../../../core/utils/date_time_utils.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../../core/widgets/app_list_row.dart';
import '../../../../../core/widgets/app_section.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../../../core/widgets/app_stat_tile_row.dart';
import '../../../../analytics/domain/entities/analytics_summary.dart';
import '../../../../analytics/providers.dart';
import '../../../../subscription/domain/enums/plan_feature.dart';
import '../../../../subscription/domain/services/plan_gate.dart';
import '../../../../subscription/presentation/widgets/plan_block_sheet.dart';
import '../../../../subscription/providers.dart';
import '../../../../tax/providers.dart';
import '../../controllers/report_controller.dart';

/// Reports — the numbers, and a way to get them out (plan §19).
///
/// **Export is the feature.** A reseller's year-end goes to an accountant or
/// into a spreadsheet, and the app's job is to hand over rows they can sum
/// rather than to become the accounting software.
///
/// The summary above the exports is this month against the whole record, so
/// the seller can see whether the file they are about to send looks right
/// before they send it.
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  Future<void> _export(
    BuildContext context,
    WidgetRef ref,
    ReportKind kind,
  ) async {
    // **Every export is paid** — owner's rule. Reading the figures on screen
    // stays free; handing them to a spreadsheet or an accountant is the
    // capability, and it is one capability rather than one per button.
    if (!ref.read(hasFeatureProvider(PlanFeature.export))) {
      await PlanBlockSheet.show(
        context,
        block: PlanBlock.featureLocked,
        plan: ref.read(currentPlanProvider),
      );

      return;
    }

    try {
      await ref.read(reportControllerProvider.notifier).export(kind);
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
    final AnalyticsSummary summary = ref.watch(analyticsSummaryProvider);
    final bool isBusy = ref.watch(reportControllerProvider);
    final DateTime now = ref.watch(clockProvider).now();
    // The same mark on every row, because the gate is the same one: reading
    // the figures is free, taking them out of the app is the capability.
    final Widget? locked = ref.watch(hasFeatureProvider(PlanFeature.export))
        ? null
        : const SDIcon(AppIconConstant.lock);

    return SDScaffold(
      header: AppHeader(title: context.l10n.moreReports),
      body: ListView(
        padding: AppPadding.screen(context),
        children: <Widget>[
          SizedBox(height: AppPadding.topGap),
          AppSectionHeader(
            title: context.l10n.reportsEverythingToDate,
            subtitle: context.l10n.reportsAsOf(
              DateTimeUtils.mediumDate(now, locale: context.localeTag),
            ),
            first: true,
          ),
          AppStatTileRow(
            left: SDStatTile(
              label: context.l10n.commonRevenue,
              value: context.money(summary.revenue, compact: true),
              icon: AppIconConstant.trendingUp,
            ),
            right: SDStatTile(
              label: context.l10n.commonNetProfit,
              value: context.money(summary.netProfit, compact: true),
              tone: _profitTone(context, summary.netProfit),
              caption: summary.isProfitComplete ? null : 'Some costs missing',
              icon: AppIconConstant.savings,
            ),
          ),
          SizedBox(height: SDSpacingConstant.h8),
          AppStatTileRow(
            left: SDStatTile(
              label: context.l10n.commonOrders,
              value: '${summary.orderCount}',
              icon: AppIconConstant.receiptLong,
            ),
            right: SDStatTile(
              label: context.l10n.analyticsInventoryValue,
              value: context.money(summary.inventoryValue, compact: true),
              icon: AppIconConstant.inventory,
            ),
          ),
          SizedBox(height: AppPadding.sectionGap),
          AppSection.rows(
            title: context.l10n.reportsExport,
            subtitle: context.l10n.reportsCsvReadyForASpreadsheetOr,
            first: true,
            children: <Widget>[
              AppListRow(
                title: context.l10n.analyticsSales,
                subtitle: context.l10n.reportsOneRowPerItemSoldWith,
                icon: AppIconConstant.pointOfSale,
                trailing: locked,
                onTap: isBusy
                    ? null
                    : () => _export(context, ref, ReportKind.sales),
              ),
              AppListRow(
                title: context.l10n.workflowInventory,
                subtitle: context.l10n.reportsEverythingYouHoldWithCostAnd,
                icon: AppIconConstant.inventory,
                trailing: locked,
                onTap: isBusy
                    ? null
                    : () => _export(context, ref, ReportKind.inventory),
              ),
              AppListRow(
                title: context.l10n.commonExpenses,
                subtitle: context.l10n.reportsEveryCostByCategoryAndDate,
                icon: AppIconConstant.receipt,
                trailing: locked,
                onTap: isBusy
                    ? null
                    : () => _export(context, ref, ReportKind.expenses),
              ),
              // The one export scoped to a period: a return is filed for one
              // year, so it follows the year picked on the Tax screen rather
              // than exporting everything.
              //
              // **And the one behind the same gate as the tax pack.** It is
              // the pack's own summary, so leaving it open here sold Premium
              // a capability a Free seller could take one screen over.
              AppListRow(
                title: context.l10n.reportsTaxSummary,
                subtitle: context.l10n.reportsTaxSummaryNote(
                  ref.watch(selectedTaxYearProvider).label,
                ),
                icon: AppIconConstant.receiptLong,
                trailing: locked,
                onTap: isBusy
                    ? null
                    : () => _export(context, ref, ReportKind.tax),
              ),
            ],
          ),
          SizedBox(height: SDSpacingConstant.h16),
          Text(
            context.l10n.reportsAmountsExportAsPlainNumbersSo,
            style: context.textTheme.bodySmall!.faint(context),
          ),
        ],
      ),
    );
  }

  /// An em dash is not a figure, so it is never tinted as good or bad news.
  static Color? _profitTone(BuildContext context, Money? profit) {
    if (profit == null) return null;

    return profit.isNegative ? context.palette.loss : context.palette.profit;
  }
}

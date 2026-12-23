import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/analytics/app_analytics.dart';
import '../../../../core/constants/app_icon_constant.dart';
import '../../../../core/constants/log_tag_constant.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_theme_context.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../domain/enums/seller_plan.dart';
import '../../domain/services/plan_gate.dart';
import '../subscription_labels.dart';

/// What a seller sees the moment a plan limit stops them.
///
/// **It names the ceiling and offers the way past it, in that order.** A
/// blocked action that says only "upgrade" makes the seller work out what
/// they did wrong; naming the limit is what turns a refusal into a decision.
///
/// A sheet rather than a screen: the seller was in the middle of something,
/// and a full-screen paywall over a half-typed form loses their place.
class PlanBlockSheet extends ConsumerWidget {
  const PlanBlockSheet._({required this.block, required this.plan});

  final PlanBlock block;
  final SellerPlan plan;

  /// Shows the sheet, or does nothing when [block] is [PlanBlock.none].
  ///
  /// Returning early on `none` is what lets every call site be written as
  /// "check, then show" without an `if` around it.
  static Future<void> show(
    BuildContext context, {
    required PlanBlock block,
    required SellerPlan plan,
  }) {
    if (block == PlanBlock.none) return Future<void>.value();

    SDLogger.action(
      LogTagConstant.subscription,
      'Paywall shown',
      <String, String>{
        'reason': SubscriptionLabels.blockKey(block),
        'fromPlan': plan.name,
      },
    );
    AppAnalytics.instance.paywallShown(
      reason: SubscriptionLabels.blockKey(block),
      fromPlan: plan.name,
    );

    return showSDSheet<void>(
      context,
      sheet: PlanBlockSheet._(block: block, plan: plan),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SellerPlan? target = PlanGate.upgradeFor(block, from: plan);

    return AppSheet(
      title: context.l10n.subscriptionUpgradeToContinue,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            SubscriptionLabels.blockReason(block, plan),
            style: context.textTheme.bodyMedium!.copyWith(
              color: context.palette.muted,
            ),
          ),
          if (target != null) ...<Widget>[
            SizedBox(height: SDSpacingConstant.h16),
            // Indexed so the gap sits above each line but the first: a bottom
            // padding on every row would give the last one a gap under it
            // that nothing asked for (`docs/rules/DESIGN_SYSTEM.md`).
            for (final (int index, String line)
                in SubscriptionLabels.allowances(target).indexed) ...<Widget>[
              if (index > 0) SizedBox(height: SDSpacingConstant.h4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SDIcon(
                    AppIconConstant.check,
                    size: SDIconSize.small,
                    color: context.palette.success,
                  ),
                  SizedBox(width: SDSpacingConstant.w8),
                  Expanded(
                    child: Text(
                      line,
                      style: context.textTheme.bodyMedium!.copyWith(
                        color: context.palette.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
          SizedBox(height: SDSpacingConstant.h20),
          SDButton(
            label: target == null
                ? 'See plans'
                : 'See ${SubscriptionLabels.name(target)}',
            onPressed: () {
              // Pop first: leaving the sheet up behind a pushed screen means
              // the seller comes back to a sheet they already dealt with.
              Navigator.of(context).pop();
              context.push(AppRoutes.paywall);
            },
          ),
          SizedBox(height: SDSpacingConstant.h8),
          SDButton(
            label: context.l10n.subscriptionNotNow,
            variant: SDButtonVariant.secondary,
            size: SDButtonSize.small,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

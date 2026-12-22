import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../features/analytics/domain/entities/analytics_summary.dart';
import '../constants/app_icon_constant.dart';
import '../extensions/context_extensions.dart';
import '../theme/app_colors.dart';
import '../theme/app_padding.dart';
import '../theme/app_theme_context.dart';

/// Net profit as the one filled hero on a screen.
///
/// **Shared by Home and Analytics** so the two screens cannot disagree about
/// what the headline figure is or how a partial one is flagged.
///
/// - the ramp follows the sign of the number, never looks: a red hero is the
///   app saying something is wrong
/// - a partial figure says so in the caption and with a badge (hard rule 5's
///   spirit: a number that is not the whole truth must not pass for it)
class AppProfitHero extends StatelessWidget {
  const AppProfitHero({required this.summary, this.onTap, super.key});

  final AnalyticsSummary summary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.isDark;
    final bool isLoss = summary.netProfit?.isNegative ?? false;

    return _HeroStat(
      label: context.l10n.commonNetProfit,
      value: summary.netProfit == null
          ? null
          : context.money(summary.netProfit),
      gradient: isLoss
          ? AppColors.lossRamp(isDark: isDark)
          : AppColors.profitRamp(isDark: isDark),
      foreground: Colors.white,
      icon: AppIconConstant.trendingUp,
      caption: summary.isProfitComplete
          ? '${context.l10n.analyticsMarginValue(context.percent(summary.margin))}'
                ' · ${context.l10n.analyticsOrderCount(summary.orderCount)}'
          : context.l10n.analyticsProfitPartial,
      trailing: summary.isProfitComplete
          ? null
          // On the card's own colour, for the pill's wash is too thin over the gradient.
          : DecoratedBox(
              decoration: ShapeDecoration(
                color: context.palette.surface,
                shape: const StadiumBorder(),
              ),
              child: SDStatusPill(
                label: context.l10n.commonPartial,
                kind: SDStatusKind.warning,
              ),
            ),
      onTap: onTap,
    );
  }
}

/// The one card on a screen with a gradient: past one, it stops saying "this is the figure that matters".
class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.label,
    required this.value,
    required this.gradient,
    required this.foreground,
    required this.icon,
    required this.caption,
    this.trailing,
    this.onTap,
  });

  /// Label and caption step back from the figure without a second colour.
  static const double supportingOpacity = 0.85;

  final String label;

  /// Null draws a dash: a figure not known yet is never a zero.
  final String? value;
  final Gradient gradient;
  final Color foreground;
  final IconData icon;
  final String caption;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color supporting = foreground.withValues(alpha: supportingOpacity);
    final TextStyle small = context.textTheme.bodySmall!.copyWith(
      color: supporting,
    );

    return MergeSemantics(
      child: SDCard(
        onTap: onTap,
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(gradient: gradient),
          padding: AppPadding.card,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  SDIcon(icon, size: SDIconSize.small, color: supporting),
                  SizedBox(width: SDSpacingConstant.w6),
                  Expanded(
                    child: Text(
                      label,
                      style: small,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ?trailing,
                ],
              ),
              SizedBox(height: SDSpacingConstant.h4),
              // A long figure shrinks: cut digits would read as another amount.
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  value ?? SDStatTile.empty,
                  maxLines: 1,
                  style: context.textTheme.headlineMedium!.copyWith(
                    color: foreground,
                  ),
                ),
              ),
              SizedBox(height: SDSpacingConstant.h4),
              Text(
                caption,
                style: small,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

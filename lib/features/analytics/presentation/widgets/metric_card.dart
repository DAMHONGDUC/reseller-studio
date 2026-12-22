import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/theme/app_padding.dart';
import '../../../../core/theme/app_theme_context.dart';
import '../../../../core/widgets/app_row_chevron.dart';

/// One figure in an analytics breakdown: a label, and a number on the right.
///
/// **Every value here is already a string**, formatted by the screen through
/// `context.money` or `context.percent` — which is where hard rule 5 lives, so
/// a figure the data cannot support arrives as `—` and this widget never has
/// to decide what to do about a null.
///
/// Tabular figures, because a column of money that shuffles sideways as it
/// updates is the one thing this app must not do.
class MetricRow extends StatelessWidget {
  const MetricRow({
    required this.label,
    required this.value,
    this.caption,
    this.valueColor,
    this.isEmphasis = false,
    super.key,
  });

  final String label;
  final String value;

  /// A second line under the label, for a figure that needs its definition
  /// said out loud — "sold as a share of everything ever held".
  final String? caption;

  final Color? valueColor;

  /// The bottom line of a statement: heavier, and worth finding at a glance.
  final bool isEmphasis;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: SDSpacingConstant.h6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: isEmphasis
                      ? context.textTheme.bodyMedium!.semiBold.copyWith(
                          color: context.palette.ink,
                        )
                      : context.textTheme.bodyMedium!.muted(context),
                ),
                if (caption != null)
                  Text(
                    caption!,
                    style: context.textTheme.bodySmall!.faint(context),
                  ),
              ],
            ),
          ),
          SizedBox(width: SDSpacingConstant.w12),
          Text(
            value,
            style:
                (isEmphasis
                        ? context.textTheme.titleMedium!.semiBold
                        : context.textTheme.bodyMedium!.semiBold)
                    .tabular
                    .copyWith(color: valueColor ?? context.palette.ink),
          ),
        ],
      ),
    );
  }
}

/// A titled card of [MetricRow]s.
class MetricCard extends StatelessWidget {
  const MetricCard({
    required this.title,
    required this.rows,
    this.leading,
    this.onTap,
    super.key,
  });

  final String title;
  final List<Widget> rows;

  /// A mark in front of the title — the colour of the marketplace this card
  /// is about. A widget, so this class never learns what the mark means.
  final Widget? leading;

  /// Where this breakdown leads.
  ///
  /// **Null on a card that only reports.** A chevron on a card that goes
  /// nowhere is an affordance leading nowhere, so the mark and the tap arrive
  /// together or not at all.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            if (leading != null) ...<Widget>[
              leading!,
              SizedBox(width: SDSpacingConstant.w8),
            ],
            Expanded(
              child: Text(
                title,
                style: context.textTheme.titleSmall!.semiBold.copyWith(
                  color: context.palette.ink,
                ),
              ),
            ),
            if (onTap != null) const AppRowChevron(),
          ],
        ),
        SizedBox(height: SDSpacingConstant.h8),
        SDCard(
          onTap: onTap,
          padding: AppPadding.card,
          child: Column(children: rows),
        ),
      ],
    );
  }
}

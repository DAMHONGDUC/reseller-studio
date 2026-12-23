part of 'paywall_screen.dart';

/// What Premium gives, in two columns under its tagline.
///
/// **Two columns, not nine rows.** The allowances and the features together
/// are nine lines, and stacked they were most of the sheet's height — the
/// seller is scanning what they get, not reading it.
class _PaywallBenefits extends StatelessWidget {
  const _PaywallBenefits();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          SubscriptionLabels.tagline(SellerPlan.premium),
          style: context.textTheme.bodyMedium!.copyWith(
            color: context.palette.muted,
          ),
        ),
        SizedBox(height: SDSpacingConstant.h12),
        // A well, not a raised card: this is the thing being bought, read and
        // never tapped, so the option cards below it own the sheet's one raised
        // depth.
        SDCard(
          padding: EdgeInsets.all(SDSpacingConstant.w12),
          color: context.palette.segment,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double columnWidth =
                  (constraints.maxWidth - SDSpacingConstant.w12) / 2;

              return Wrap(
                spacing: SDSpacingConstant.w12,
                runSpacing: SDSpacingConstant.h8,
                children: <Widget>[
                  for (final String line in SubscriptionLabels.allowances(
                    SellerPlan.premium,
                  ))
                    SizedBox(
                      width: columnWidth,
                      child: _PaywallBenefitLine(label: line),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PaywallBenefitLine extends StatelessWidget {
  const _PaywallBenefitLine({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SDIcon(
          AppIconConstant.check,
          size: SDIconSize.small,
          color: context.palette.success,
        ),
        SizedBox(width: SDSpacingConstant.w6),
        Expanded(
          child: Text(
            label,
            style: context.textTheme.bodySmall!.copyWith(
              color: context.palette.ink,
            ),
          ),
        ),
      ],
    );
  }
}

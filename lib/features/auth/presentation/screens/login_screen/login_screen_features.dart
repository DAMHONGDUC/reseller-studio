part of 'login_screen.dart';

/// What the app does, as three rows.
///
/// The same three the intro flow gives full pages to — one list, two screens
/// (`AppFeatureConstant`). Compact here because they sit above the buttons
/// rather than being the whole screen.
class _LoginFeatures extends StatelessWidget {
  const _LoginFeatures();

  @override
  Widget build(BuildContext context) {
    final List<AppFeature> features = AppFeatureConstant.of(context);

    return Column(
      children: <Widget>[
        for (final AppFeature feature in features) ...<Widget>[
          _LoginFeatureRow(feature: feature),
          if (feature != features.last)
            SizedBox(height: AppPadding.listItemGap),
        ],
      ],
    );
  }
}

/// One feature: a tinted glyph, a claim, and the sentence that backs it.
///
/// **No card.** Three cards stacked would be three boxes competing with the
/// two buttons underneath, and the buttons are what this screen is for — one
/// loud element per screen (`docs/rules/DESIGN_SYSTEM.md`).
class _LoginFeatureRow extends StatelessWidget {
  const _LoginFeatureRow({required this.feature});

  final AppFeature feature;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SDRoundIcon(feature.icon, color: context.palette.primary),
        SizedBox(width: SDSpacingConstant.w12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                feature.title,
                style: context.textTheme.bodyMedium!.semiBold.copyWith(
                  color: context.palette.ink,
                ),
              ),
              SizedBox(height: SDSpacingConstant.h2),
              Text(
                feature.body,
                style: context.textTheme.bodySmall!.muted(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

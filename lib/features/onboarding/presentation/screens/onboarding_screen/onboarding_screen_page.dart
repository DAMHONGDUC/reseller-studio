part of 'onboarding_screen.dart';

/// One intro page: a glyph, a headline, a sentence.
///
/// Centred and driven entirely by its [AppFeature], so adding a fourth page is
/// a list entry and two ARB keys rather than another layout to keep in step
/// with these three. The login screen renders the same three compactly.
class _OnboardingPageView extends StatelessWidget {
  const _OnboardingPageView({required this.page});

  final AppFeature page;

  @override
  Widget build(BuildContext context) {
    final Color accent = context.palette.primary;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppPadding.horizontal),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            width: SDSpacingConstant.r88,
            height: SDSpacingConstant.r88,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              // The same wash `SDRoundIcon` puts behind a row glyph, read
              // from it rather than retyped, so the two never drift.
              color: accent.withValues(alpha: SDTheme.washOpacity),
              shape: BoxShape.circle,
            ),
            child: SDIcon(page.icon, size: SDIconSize.hero, color: accent),
          ),
          SizedBox(height: SDSpacingConstant.h32),
          Text(
            page.title,
            textAlign: TextAlign.center,
            style: context.textTheme.headlineSmall!.semiBold.copyWith(
              color: context.palette.ink,
            ),
          ),
          SizedBox(height: SDSpacingConstant.h12),
          Text(
            page.body,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium!.muted(context),
          ),
        ],
      ),
    );
  }
}

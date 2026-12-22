part of 'login_screen.dart';

/// The mark, the name and the line that says what the app is for.
///
/// The glyph wears the same tinted circle the intro flow gives each of its
/// pages, so arriving here from onboarding reads as the same product rather
/// than a second one.
///
/// **Left-aligned, not centred.** The three feature rows below it are
/// left-aligned because they are a list, and a centred block sitting on top of
/// a left-aligned one is the most common way a screen looks assembled rather
/// than designed.
class _LoginHeader extends StatelessWidget {
  const _LoginHeader();

  @override
  Widget build(BuildContext context) {
    final Color accent = context.palette.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: SDSpacingConstant.r64,
          height: SDSpacingConstant.r64,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            // The wash `SDRoundIcon` puts behind a glyph, read from it rather
            // than retyped so the two never drift.
            color: accent.withValues(alpha: SDTheme.washOpacity),
            shape: BoxShape.circle,
          ),
          child: SDIcon(
            AppIconConstant.storefront,
            size: SDIconSize.hero,
            color: accent,
          ),
        ),
        SizedBox(height: SDSpacingConstant.h20),
        Text(
          context.l10n.appTitle,
          style: context.textTheme.headlineMedium!.semiBold.copyWith(
            color: context.palette.ink,
          ),
        ),
        SizedBox(height: SDSpacingConstant.h8),
        Text(
          context.l10n.authTagline,
          style: context.textTheme.bodyMedium!.muted(context),
        ),
      ],
    );
  }
}

part of 'onboarding_screen.dart';

/// Which page of how many, as dots.
///
/// The active dot stretches rather than only changing colour — **colour is
/// never the only signal** (`docs/rules/DESIGN_SYSTEM.md`), and a row of dots
/// distinguished by hue alone is unreadable to a colour-blind seller.
///
/// The dots carry no meaning to a screen reader on their own, so the row
/// announces its position as one label instead.
class _OnboardingDots extends StatelessWidget {
  const _OnboardingDots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final double dot = SDSpacingConstant.r8;

    return Semantics(
      label: context.l10n.onboardingPageSemantics(index + 1, count),
      child: ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            for (int i = 0; i < count; i++)
              AnimatedContainer(
                duration: SDMotion.base,
                curve: SDMotion.enter,
                margin: EdgeInsets.symmetric(horizontal: SDSpacingConstant.w4),
                height: dot,
                width: i == index ? SDSpacingConstant.w24 : dot,
                decoration: BoxDecoration(
                  color: i == index
                      ? context.palette.primary
                      : context.palette.line,
                  borderRadius: BorderRadius.circular(SDSpacingConstant.r999),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

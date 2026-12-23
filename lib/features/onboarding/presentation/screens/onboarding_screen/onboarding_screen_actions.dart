part of 'onboarding_screen.dart';

/// Skip, in the corner every app puts it.
///
/// It **fades rather than unmounts** on the last page, where the primary
/// button already says the same thing. Removing it would shorten the column
/// and shift the whole page up on the final swipe, which is exactly the kind
/// of jump that makes a screen feel unfinished.
class _SkipRow extends StatelessWidget {
  const _SkipRow({required this.visible, required this.onSkip});

  final bool visible;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: EdgeInsets.only(
          top: AppPadding.topGap,
          right: AppPadding.horizontal,
        ),
        child: AnimatedOpacity(
          duration: SDMotion.fast,
          curve: SDMotion.enter,
          opacity: visible ? 1 : 0,
          child: IgnorePointer(
            ignoring: !visible,
            // Staying in the tree is what stops the layout jumping, but an
            // invisible button is still read aloud — VoiceOver would offer a
            // Skip that does nothing on the last page.
            child: ExcludeSemantics(
              excluding: !visible,
              child: SDButton(
                label: context.l10n.onboardingSkip,
                variant: SDButtonVariant.secondary,
                size: SDButtonSize.small,
                onPressed: onSkip,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The advance action, holding the bottom edge — the pinned-action rule in
/// `docs/rules/SCREENS.md`.
///
/// One button that changes its word rather than two that swap places: the
/// target stays exactly where the thumb already is across all three pages.
class _PinnedNextAction extends StatelessWidget {
  const _PinnedNextAction({required this.isLast, required this.onPressed});

  final bool isLast;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppPadding.horizontal,
        AppPadding.pinnedActionsGap,
        AppPadding.horizontal,
        AppPadding.bottom(context),
      ),
      child: SizedBox(
        width: double.infinity,
        child: SDButton(
          label: isLast
              ? context.l10n.onboardingStart
              : context.l10n.onboardingNext,
          onPressed: onPressed,
        ),
      ),
    );
  }
}

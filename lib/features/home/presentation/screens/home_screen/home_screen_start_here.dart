part of 'home_screen.dart';

/// What Needs Attention says to a business that has never held anything.
///
/// **It replaces `_AllClear`, it does not sit beside it.** "All clear" is a
/// report on work that exists; on a new account there is no work, and the
/// report was reading as reassurance the seller had not earned. One card
/// answers the section, so the two cannot both be on screen claiming
/// different things.
///
/// It disappears the moment the first item or order lands — see
/// `workspaceActivityProvider`. Nothing to dismiss, nothing to remember.
class _StartHere extends StatelessWidget {
  const _StartHere();

  @override
  Widget build(BuildContext context) {
    return SDCard(
      padding: AppPadding.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              SDRoundIcon(
                AppIconConstant.rocketLaunch,
                color: context.palette.primary,
              ),
              SizedBox(width: SDSpacingConstant.w12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      context.l10n.homeStartHereTitle,
                      style: context.textTheme.titleSmall!.semiBold.copyWith(
                        color: context.palette.ink,
                      ),
                    ),
                    Text(
                      context.l10n.homeStartHereBody,
                      style: context.textTheme.bodySmall!.muted(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: SDSpacingConstant.h12),
          SizedBox(
            width: double.infinity,
            child: SDButton(
              label: context.l10n.quickAddTitle,
              icon: AppIconConstant.bolt,
              // Pushed, like every other Home hand-off: the screen that owns the
              // record owns the form (see this feature's CLAUDE.md).
              onPressed: () => context.push(AppRoutes.quickAdd),
            ),
          ),
        ],
      ),
    );
  }
}

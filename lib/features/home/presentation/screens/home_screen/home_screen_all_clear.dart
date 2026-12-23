part of 'home_screen.dart';

class _AllClear extends StatelessWidget {
  const _AllClear();

  @override
  Widget build(BuildContext context) {
    return SDCard(
      padding: AppPadding.card,
      child: Row(
        children: <Widget>[
          SDRoundIcon(
            AppIconConstant.checkCircle,
            color: context.palette.success,
          ),
          SizedBox(width: SDSpacingConstant.w12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  context.l10n.homeAllClear,
                  style: context.textTheme.titleSmall!.semiBold.copyWith(
                    color: context.palette.ink,
                  ),
                ),
                Text(
                  context.l10n.homeNothingNeedsYourAttentionRightNow,
                  style: context.textTheme.bodySmall!.muted(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

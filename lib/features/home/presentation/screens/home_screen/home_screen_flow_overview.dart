part of 'home_screen.dart';

/// A full-width explanation entry, directly below the one-glance shortcuts.
class _HomeFlowOverview extends StatelessWidget {
  const _HomeFlowOverview();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: AppPadding.horizontal,
        top: AppPadding.sectionGap,
        right: AppPadding.horizontal,
      ),
      child: SDCard(
        onTap: () => FlowOverviewSheet.show(context),
        padding: AppPadding.card,
        child: Row(
          children: <Widget>[
            SDRoundIcon(
              AppIconConstant.accountTree,
              color: context.palette.primary,
            ),
            SizedBox(width: SDSpacingConstant.w12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    context.l10n.homeFlowOverview,
                    style: context.textTheme.titleSmall!.semiBold.copyWith(
                      color: context.palette.ink,
                    ),
                  ),
                  SizedBox(height: SDSpacingConstant.h4),
                  Text(
                    context.l10n.flowOverviewIntro,
                    style: context.textTheme.bodySmall!.muted(context),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            SizedBox(width: SDSpacingConstant.w8),
            const AppRowChevron(),
          ],
        ),
      ),
    );
  }
}

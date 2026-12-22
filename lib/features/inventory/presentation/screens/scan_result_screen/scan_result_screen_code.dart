part of 'scan_result_screen.dart';

/// The code as the camera read it, and what it turned out to be — so a
/// misread is visible before the seller acts on it.
class _ScannedCode extends StatelessWidget {
  const _ScannedCode({required this.match});

  final ScanMatch match;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color tint, String verdict) = switch (match) {
      ScanMatchItem() => (
        AppIconConstant.inventory,
        context.palette.success,
        context.l10n.scanResultFoundItem,
      ),
      ScanMatchLocation() => (
        AppIconConstant.shelves,
        context.palette.info,
        context.l10n.scanResultFoundLocation,
      ),
      ScanMatchNone() => (
        AppIconConstant.barcodeScanner,
        context.palette.warning,
        context.l10n.scannerNoMatchTitle,
      ),
    };

    return SDCard(
      padding: AppPadding.row,
      child: Row(
        children: <Widget>[
          SDRoundIcon(icon, color: tint),
          SizedBox(width: SDSpacingConstant.w12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  context.l10n.scanResultCodeLabel,
                  style: context.textTheme.labelMedium!.muted(context),
                ),
                SizedBox(height: SDSpacingConstant.h2),
                Text(
                  match.code,
                  style: context.textTheme.titleMedium!.semiBold.tabular
                      .copyWith(color: context.palette.ink),
                ),
                SizedBox(height: SDSpacingConstant.h2),
                Text(
                  verdict,
                  style: context.textTheme.bodySmall!.copyWith(color: tint),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

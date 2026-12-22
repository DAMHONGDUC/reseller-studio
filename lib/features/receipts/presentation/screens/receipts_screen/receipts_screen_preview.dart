part of 'receipts_screen.dart';

/// The document, large enough to read.
///
/// **Zoomable**, because the whole point of keeping a receipt is being able to
/// read its small print a year later — a fixed-size image of a paper receipt
/// is a picture of some numbers, not a record.
class _ReceiptPreview extends StatelessWidget {
  const _ReceiptPreview({required this.receipt});

  final ReceiptEntry receipt;

  /// How far in the seller can pinch. Four is enough to read a line item on a
  /// photographed till roll without the image falling apart.
  static const double maxZoom = 4;

  static Future<void> show(BuildContext context, ReceiptEntry receipt) =>
      showSDSheet<void>(context, sheet: _ReceiptPreview(receipt: receipt));

  @override
  Widget build(BuildContext context) {
    return AppSheet(
      title: receipt.title,
      action: SDButton(
        label: switch (receipt.kind) {
          ReceiptKind.purchase => 'Open the purchase',
          ReceiptKind.expense => 'Open expenses',
          ReceiptKind.supplierOrder => context.l10n.receiptOpenSale,
        },
        variant: SDButtonVariant.secondary,
        onPressed: () {
          Navigator.of(context).pop();

          // An expense has no detail screen of its own — the list is where
          // it is edited — so the two kinds land in different places.
          context.push(switch (receipt.kind) {
            ReceiptKind.purchase => AppRoutes.purchase(receipt.recordId),
            ReceiptKind.expense => AppRoutes.expenses,
            ReceiptKind.supplierOrder => AppRoutes.order(receipt.recordId),
          });
        },
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: SDSpacingConstant.h200 * 2),
            child: InteractiveViewer(
              maxScale: maxZoom,
              child: AppPhoto(
                url: receipt.url,
                size: SDSpacingConstant.h200 * 2,
                borderRadius: AppRadius.cardAll,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

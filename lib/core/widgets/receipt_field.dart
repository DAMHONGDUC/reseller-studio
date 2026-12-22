import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../constants/app_icon_constant.dart';
import '../extensions/context_extensions.dart';
import '../theme/app_theme_context.dart';
import 'app_photo.dart';
import 'app_row_icon_button.dart';

/// The receipt slot on a purchase or expense form.
///
/// Camera first, library second: the paper is usually in the seller's hand,
/// and the photo they want does not exist yet.
///
/// In `core/widgets/` because two features draw it and the second copy is the
/// trigger. It knows nothing about uploading — the caller's controller does
/// that and hands back a URL, which keeps this a layout.
class ReceiptField extends StatelessWidget {
  const ReceiptField({
    required this.url,
    required this.isBusy,
    required this.onCamera,
    required this.onLibrary,
    required this.onRemove,
    super.key,
  });

  /// Null when nothing is attached yet.
  final String? url;

  final bool isBusy;
  final VoidCallback onCamera;
  final VoidCallback onLibrary;
  final VoidCallback onRemove;

  static double get thumbnailSize => SDSpacingConstant.r64;

  @override
  Widget build(BuildContext context) {
    final String? attached = url;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          context.l10n.receiptLabel,
          style: context.textTheme.labelMedium!.muted(context),
        ),
        SizedBox(height: SDSpacingConstant.h6),
        if (attached != null)
          Row(
            children: <Widget>[
              AppPhoto(url: attached, size: thumbnailSize),
              SizedBox(width: SDSpacingConstant.w12),
              Expanded(
                child: Text(
                  context.l10n.receiptAttached,
                  style: context.textTheme.bodyMedium!.copyWith(
                    color: context.palette.ink,
                  ),
                ),
              ),
              AppRowIconButton(
                icon: AppIconConstant.close,
                tooltip: context.l10n.receiptRemoveTooltip,
                tint: context.palette.danger,
                onPressed: onRemove,
              ),
            ],
          )
        else
          Row(
            children: <Widget>[
              Expanded(
                child: SDButton(
                  label: context.l10n.actionPhotograph,
                  icon: AppIconConstant.photoCamera,
                  busy: isBusy,
                  variant: SDButtonVariant.secondary,
                  size: SDButtonSize.small,
                  onPressed: isBusy ? null : onCamera,
                ),
              ),
              SizedBox(width: SDSpacingConstant.w8),
              Expanded(
                child: SDButton(
                  label: context.l10n.actionChoose,
                  icon: AppIconConstant.photoLibrary,
                  busy: isBusy,
                  variant: SDButtonVariant.secondary,
                  size: SDButtonSize.small,
                  onPressed: isBusy ? null : onLibrary,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

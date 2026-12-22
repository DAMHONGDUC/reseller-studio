import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/constants/app_icon_constant.dart';
import '../../../../core/constants/log_tag_constant.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_theme_context.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../inventory/domain/entities/item.dart';
import '../../../inventory/domain/services/item_transition.dart';
import '../../../inventory/item_block_presenter.dart';

/// Why this item cannot be sold, and where to go and fix it.
///
/// **The row is not disabled** — owner's rule (`lib/features/orders/CLAUDE.md`).
/// A greyed card tells a seller they did something wrong and nothing else; the
/// tap is what turns the refusal into an explanation.
///
/// **A sheet rather than a snackbar**, unlike the actions sheet's refusal: a
/// snackbar over a list being scanned is gone before it has been read, and
/// this one has somewhere to send the seller.
class CannotSellSheet extends StatelessWidget {
  const CannotSellSheet._({required this.item, required this.blocks});

  final Item item;

  /// Every reason at once, not the first — the same list the actions sheet
  /// turns into a message.
  final List<ItemTransitionBlock> blocks;

  static Future<void> show(
    BuildContext context, {
    required Item item,
    required List<ItemTransitionBlock> blocks,
  }) {
    SDLogger.action(LogTagConstant.order, 'Sale blocked', <String, Object>{
      'itemId': item.id,
      'status': item.status.name,
      'quantity': item.quantity,
      'blocks': blocks.map((ItemTransitionBlock b) => b.name).join(','),
    });

    return showSDSheet<void>(
      context,
      sheet: CannotSellSheet._(item: item, blocks: blocks),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppSheet(
      title: context.l10n.recordSaleBlockedTitle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final (int index, ItemTransitionBlock block)
              in blocks.indexed) ...<Widget>[
            if (index > 0) SizedBox(height: SDSpacingConstant.h8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SDIcon(
                  AppIconConstant.warning,
                  size: SDIconSize.small,
                  color: context.palette.warning,
                ),
                SizedBox(width: SDSpacingConstant.w8),
                Expanded(
                  child: Text(
                    ItemBlockPresenter.message(context, block),
                    style: context.textTheme.bodyMedium!.copyWith(
                      color: context.palette.ink,
                    ),
                  ),
                ),
              ],
            ),
          ],
          SizedBox(height: SDSpacingConstant.h8),
          Text(
            context.l10n.recordSaleBlockedHint,
            style: context.textTheme.bodySmall!.copyWith(
              color: context.palette.muted,
            ),
          ),
          SizedBox(height: SDSpacingConstant.h20),
          SDButton(
            label: context.l10n.recordSaleOpenItem,
            onPressed: () {
              // Pop first: leaving the sheet up behind a pushed screen means the
              // seller comes back to one they already dealt with.
              Navigator.of(context).pop();
              context.push(AppRoutes.item(item.id));
            },
          ),
          SizedBox(height: SDSpacingConstant.h8),
          SDButton(
            label: context.l10n.commonClose,
            variant: SDButtonVariant.secondary,
            size: SDButtonSize.small,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

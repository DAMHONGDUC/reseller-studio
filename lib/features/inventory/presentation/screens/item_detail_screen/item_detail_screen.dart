import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/constants/app_icon_constant.dart';
import '../../../../../core/constants/item_card_metric_constant.dart';
import '../../../../../core/error/failure_presenter.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/router/app_routes.dart';
import '../../../../../core/theme/app_padding.dart';
import '../../../../../core/theme/app_theme_context.dart';
import '../../../../../core/utils/date_time_utils.dart';
import '../../../../../core/widgets/app_detail_action_button.dart';
import '../../../../../core/widgets/app_editable_section.dart';
import '../../../../../core/widgets/app_editing_app_bar.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../../core/widgets/app_photo.dart';
import '../../../../../core/widgets/app_pinned_action.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../../../core/widgets/item_card.dart';
import '../../../../../core/widgets/item_warning_lines.dart';
import '../../../../../core/widgets/money_field.dart';
import '../../../../../core/widgets/option_picker_sheet.dart';
import '../../../../listings/domain/entities/listing.dart';
import '../../../../listings/domain/entities/listing_price_change.dart';
import '../../../../listings/domain/enums/listing_status.dart';
import '../../../../listings/domain/enums/price_change_reason.dart';
import '../../../../listings/providers.dart';
import '../../../../sourcing/domain/entities/supplier_product.dart';
import '../../../../sourcing/domain/services/supplier_cost.dart';
import '../../../../sourcing/presentation/controllers/supplier_product_controller.dart';
import '../../../../sourcing/providers.dart';
import '../../../../workspace/providers.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/enums/item_fulfilment.dart';
import '../../../domain/enums/item_status.dart';
import '../../../domain/enums/item_warning.dart';
import '../../../domain/services/item_consistency.dart';
import '../../../domain/services/item_transition.dart';
import '../../../item_block_presenter.dart';
import '../../../item_detail_constant.dart';
import '../../../providers.dart';
import '../../controllers/item_actions_controller.dart';
import '../../controllers/item_detail_edit_controller.dart';
import '../../item_detail_section_label.dart';
import '../../widgets/item_actions_sheet.dart';
import '../../widgets/item_field.dart';
import '../../widgets/item_quick_actions.dart';
import '../../widgets/title_builder_sheet.dart';

part 'item_detail_screen_app_bar.dart';
part 'item_detail_screen_detail_row.dart';
part 'item_detail_screen_item_body.dart';
part 'item_detail_screen_listing_row.dart';
part 'item_detail_screen_listings.dart';
part 'item_detail_screen_photos.dart';
part 'item_detail_screen_price_history.dart';
part 'item_detail_screen_pinned_actions.dart';
part 'item_detail_screen_provenance.dart';
part 'item_detail_screen_summary.dart';
part 'item_detail_screen_suppliers.dart';

/// Item detail (plan §7).
///
/// Watches the item rather than taking it as an argument, so an edit made on
/// another device — or by a teammate — appears here without a reload, and so
/// a deep link into this screen works with only an id.
///
/// **Every action lives behind one button.** Seven verbs across the app bar
/// would each get an icon nobody recognises; one sheet names them in words,
/// and the ones that would be refused say which field is missing rather than
/// disappearing.
///
/// **The two a seller came for are also pinned** — Mark as sold and Reprice
/// hold the bottom edge while the item is on hand (`_PinnedActions`).
class ItemDetailScreen extends ConsumerStatefulWidget {
  const ItemDetailScreen({required this.itemId, super.key});

  final String itemId;

  @override
  ConsumerState<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends ConsumerState<ItemDetailScreen> {
  /// The summary block, measured to know when it has scrolled away.
  final GlobalKey _summaryKey = GlobalKey();

  /// Whether the item's title has moved into the bar (`_ItemAppBar`).
  bool _titleInBar = false;

  bool _onScroll(ScrollNotification notification) {
    final RenderObject? summary = _summaryKey.currentContext
        ?.findRenderObject();
    final double summaryHeight = summary is RenderBox ? summary.size.height : 0;
    final bool past =
        notification.metrics.pixels > AppPadding.topGap + summaryHeight;

    // Depth 0 only: the photo strip scrolls sideways inside the list.
    if (notification.depth == 0 && past != _titleInBar) {
      setState(() => _titleInBar = past);
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<Item?> item = ref.watch(itemProvider(widget.itemId));
    final Item? value = item.value;
    final ItemDetailSection? editing = ref.watch(
      itemDetailEditControllerProvider.select(
        (ItemDetailEditState state) => state.editing,
      ),
    );
    final bool isSaving = ref.watch(
      itemDetailEditControllerProvider.select(
        (ItemDetailEditState state) => state.isSaving,
      ),
    );
    final ItemDetailEditController edit = ref.read(
      itemDetailEditControllerProvider.notifier,
    );
    final VoidCallback? cancel = isSaving ? null : edit.cancel;

    // Back leaves edit mode first, never the screen (`docs/rules/SCREENS.md`).
    return PopScope(
      canPop: editing == null,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) cancel?.call();
      },
      child: SDScaffold(
        header: editing != null && value != null
            ? AppEditingAppBar(
                section: ItemDetailSectionLabel.of(context, editing),
                recordTitle: value.title,
                onCancel: cancel,
              )
            : _ItemAppBar(item: value, titleInBar: _titleInBar),
        bottom: value != null && value.status.isOnHand
            ? _PinnedActions(item: value)
            : null,
        body: switch (item) {
          AsyncLoading<Item?>() when !item.hasValue => const SDLoading(
            page: true,
          ),
          AsyncError<Item?>() => SDEmptyState(
            icon: AppIconConstant.error,
            title: context.l10n.itemLoadFailed,
            kind: SDEmptyKind.page,
            body: context.l10n.commonCouldNotLoad,
          ),
          // Null rather than an error: the row may have been deleted by a
          // teammate while this screen was open, which is not a failure.
          AsyncData<Item?>(value: null) => SDEmptyState(
            icon: AppIconConstant.searchOff,
            title: context.l10n.itemNotFound,
            kind: SDEmptyKind.page,
            body: context.l10n.commonMayHaveBeenDeleted,
          ),
          _ => NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: _ItemBody(item: item.value!, summaryKey: _summaryKey),
          ),
        },
      ),
    );
  }
}

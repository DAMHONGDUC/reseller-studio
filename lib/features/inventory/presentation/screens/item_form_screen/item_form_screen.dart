import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/constants/app_icon_constant.dart';
import '../../../../../core/error/failure_presenter.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/money/money.dart';
import '../../../../../core/permissions/permission_blocked.dart';
import '../../../../../core/state/form_seed.dart';
import '../../../../../core/theme/app_padding.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_theme_context.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../../core/widgets/app_photo.dart';
import '../../../../../core/widgets/app_pinned_action.dart';
import '../../../../../core/widgets/money_field.dart';
import '../../../../../core/widgets/permission_settings_sheet.dart';
import '../../../../listings/domain/entities/listing.dart';
import '../../../../listings/providers.dart';
import '../../../../subscription/domain/services/plan_gate.dart';
import '../../../../subscription/presentation/widgets/plan_block_sheet.dart';
import '../../../../subscription/providers.dart';
import '../../../../workspace/providers.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/enums/item_status.dart';
import '../../../providers.dart';
import '../../controllers/item_form_controller.dart';
import '../../widgets/item_field.dart';

part 'item_form_screen_marketplace_prices.dart';
part 'item_form_screen_photo_strip.dart';
part 'item_form_screen_sections.dart';

/// Add Item and Edit Item — one screen, because they are the same fields
/// (plan §7).
///
/// **Only the title is required** (hard rule 2). The form is long because a
/// seller filing stock at a desk wants every field in one place; it is not
/// long because any of it is compulsory, and Quick Add exists for the other
/// case.
///
/// The screen owns its text controllers and seeds them once when an edited
/// item arrives. Everything typed is handed to [ItemFormController] at
/// submit — parsing money and building the entity is not a widget's job.
class ItemFormScreen extends ConsumerStatefulWidget {
  const ItemFormScreen({this.itemId, this.initialBarcode, super.key});

  /// Null to create, set to edit.
  final String? itemId;

  /// A code the seller just scanned, filled into the barcode box on create.
  ///
  /// The scan result screen offers to "add an item and keep the code on
  /// it", and this is the half that keeps it. Ignored while editing: that
  /// item already has whatever code it has.
  final String? initialBarcode;

  @override
  ConsumerState<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends ConsumerState<ItemFormScreen>
    with FormSeed<ItemFormScreen> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _quantity = TextEditingController(text: '1');
  final TextEditingController _sku = TextEditingController();
  final TextEditingController _barcode = TextEditingController();
  final TextEditingController _cost = TextEditingController();
  final TextEditingController _expected = TextEditingController();
  final TextEditingController _minimum = TextEditingController();
  final TextEditingController _description = TextEditingController();
  final TextEditingController _notes = TextEditingController();

  /// The seller's own choice about More details; null until they make one.
  bool? _moreChosen;

  /// Title and quantity are the form (hard rule 2 and the quantity rule);
  /// the rest waits behind More details (`docs/plans/UI_POLISH_PLAN.md`). It opens
  /// on its own when something in it is already filled — a remembered
  /// category or bin, a scanned barcode — so a prefill is never hidden.
  bool _showMore(ItemFormState state) =>
      _moreChosen ??
      (widget.itemId != null ||
          state.categoryId != null ||
          state.locationId != null ||
          _barcode.text.isNotEmpty);

  @override
  void initState() {
    super.initState();

    if (widget.itemId == null) {
      // Set here rather than deferred like the provider below: a text
      // controller is not a provider, and the box has to be filled by the
      // first frame or the seller watches it appear.
      _barcode.text = widget.initialBarcode ?? '';

      // The provider outlives one visit to the form, so a create started
      // after an edit would otherwise inherit that item's category.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(itemFormControllerProvider.notifier).startCreate();
      });
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _quantity.dispose();
    _sku.dispose();
    _barcode.dispose();
    _cost.dispose();
    _expected.dispose();
    _minimum.dispose();
    _description.dispose();
    _notes.dispose();
    super.dispose();
  }

  /// Copies the loaded item into the fields. Called through `seedOnce`, which
  /// owns both the once-only guard and the deferral off the build.
  void _seed(Item item) {
    _title.text = item.title;
    _quantity.text = '${item.quantity}';
    _sku.text = item.sku ?? '';
    _barcode.text = item.barcode ?? '';
    _cost.text = item.purchasePrice?.toInputString() ?? '';
    _expected.text = item.expectedPrice?.toInputString() ?? '';
    _minimum.text = item.minimumPrice?.toInputString() ?? '';
    _description.text = item.description ?? '';
    _notes.text = item.notes ?? '';
    ref.read(itemFormControllerProvider.notifier).seed(item);
  }

  Future<void> _submit() async {
    final NavigatorState navigator = Navigator.of(context);
    final PlanBlock block = ref.read(addItemBlockProvider);

    if (widget.itemId == null && block != PlanBlock.none) {
      await PlanBlockSheet.show(
        context,
        block: block,
        plan: ref.read(currentPlanProvider),
      );

      return;
    }

    final int? quantity = int.tryParse(_quantity.text.trim());

    if (_title.text.trim().isEmpty) {
      SDNotice(
        message: context.l10n.quickAddEmptyTitleError,
        kind: SDNoticeKind.error,
      ).show(context);

      return;
    }

    // **Quantity is required on this form** — owner's rule. Quick Add is the
    // one-field path and still asks for a title alone (hard rule 2); a seller
    // who opened the full form is entering stock, and how many there are is
    // the figure every count on the card and in Analytics is built from.
    if (quantity == null || quantity < 0) {
      SDNotice(
        message: context.l10n.itemQuantityRequired,
        kind: SDNoticeKind.error,
      ).show(context);

      return;
    }

    try {
      final String? id = await ref
          .read(itemFormControllerProvider.notifier)
          .submit(
            title: _title.text,
            quantity: _quantity.text,
            sku: _sku.text,
            barcode: _barcode.text,
            purchasePrice: _cost.text,
            expectedPrice: _expected.text,
            minimumPrice: _minimum.text,
            description: _description.text,
            notes: _notes.text,
          );

      if (id == null || !mounted) return;

      // No success message: the screen closes onto the row that just changed,
      // which is the confirmation (owner's rule).
      navigator.pop();
    } catch (error) {
      // Already logged by the controller.
      if (!mounted) return;

      SDNotice(
        message: FailurePresenter.message(context, error),
        kind: SDNoticeKind.error,
      ).show(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ItemFormState state = ref.watch(itemFormControllerProvider);
    final String currency = ref.watch(workspaceCurrencyProvider);
    final String? editingId = widget.itemId;

    if (editingId != null) {
      final Item? existing = ref.watch(itemProvider(editingId)).value;

      if (existing != null) seedOnce(() => _seed(existing));
    }

    return SDScaffold(
      header: AppHeader(
        title: state.isEditing
            ? context.l10n.itemFormEditTitle
            : context.l10n.inventoryAddItem,
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: ListView(
              // No bottom inset: the pinned action owns the bottom edge.
              padding: EdgeInsets.symmetric(horizontal: AppPadding.horizontal),
              children: <Widget>[
                SizedBox(height: AppPadding.topGap),
                const _PhotoStrip(),
                SizedBox(height: AppPadding.sectionGap),
                _FormSection(
                  title: context.l10n.itemFormBasics,
                  children: <Widget>[
                    SDTextField(
                      label: context.l10n.commonTitle,
                      controller: _title,
                      hint: context.l10n.quickAddNameHint,
                      isRequired: true,
                      helper: context.l10n.itemFormOnlyRequired,
                      textInputAction: TextInputAction.next,
                    ),
                    SDTextField(
                      label: context.l10n.commonQuantity,
                      controller: _quantity,
                      isRequired: true,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                    ),
                  ],
                ),
                _MoreDetailsToggle(
                  open: _showMore(state),
                  onToggle: () =>
                      setState(() => _moreChosen = !_showMore(state)),
                ),
                AnimatedSize(
                  duration: SDMotion.of(context, SDMotion.base),
                  curve: Curves.easeInOutCubic,
                  alignment: Alignment.topCenter,
                  child: !_showMore(state)
                      ? const SizedBox(width: double.infinity)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            _FormSection(
                              title: context.l10n.itemFormDetails,
                              children: <Widget>[
                                _StatusField(state: state),
                                ItemConditionField(
                                  selected: state.condition,
                                  onSelected: ref
                                      .read(itemFormControllerProvider.notifier)
                                      .selectCondition,
                                ),
                                ItemCategoryField(
                                  selected: state.categoryId,
                                  onSelected: ref
                                      .read(itemFormControllerProvider.notifier)
                                      .selectCategory,
                                ),
                              ],
                            ),
                            SizedBox(height: AppPadding.sectionGap),
                            _FormSection(
                              title: context.l10n.itemPricing,
                              children: <Widget>[
                                MoneyField(
                                  label: context.l10n.itemCost,
                                  controller: _cost,
                                  currency: currency,
                                  helperText: context.l10n.itemCostHelp,
                                  textInputAction: TextInputAction.next,
                                ),
                                MoneyField(
                                  label: context.l10n.itemExpectedPrice,
                                  controller: _expected,
                                  currency: currency,
                                  helperText:
                                      context.l10n.itemExpectedPriceHelp,
                                  textInputAction: TextInputAction.next,
                                ),
                                MoneyField(
                                  label: context.l10n.itemMinimumPrice,
                                  controller: _minimum,
                                  currency: currency,
                                  helperText: context.l10n.itemMinimumPriceHelp,
                                  textInputAction: TextInputAction.next,
                                ),
                                // Only when editing: a create form has no listings to
                                // price yet, and no item id to find them by.
                                if (editingId != null)
                                  _MarketplacePrices(
                                    itemId: editingId,
                                    currency: currency,
                                  ),
                              ],
                            ),
                            SizedBox(height: AppPadding.sectionGap),
                            _FormSection(
                              title: context.l10n.itemFormWhereFrom,
                              children: <Widget>[
                                ItemPurchaseField(
                                  selected: state.purchaseId,
                                  onSelected: ref
                                      .read(itemFormControllerProvider.notifier)
                                      .selectPurchase,
                                ),
                                SizedBox(height: SDSpacingConstant.h16),
                                ItemSourceField(
                                  selected: state.sourceId,
                                  onSelected: ref
                                      .read(itemFormControllerProvider.notifier)
                                      .selectSource,
                                ),
                                ItemPurchaseDateField(
                                  selected: state.purchaseDate,
                                  onSelected: ref
                                      .read(itemFormControllerProvider.notifier)
                                      .selectPurchaseDate,
                                ),
                              ],
                            ),
                            SizedBox(height: AppPadding.sectionGap),
                            _FormSection(
                              title: context.l10n.itemFormWhereIs,
                              children: <Widget>[
                                ItemLocationField(
                                  selected: state.locationId,
                                  onSelected: ref
                                      .read(itemFormControllerProvider.notifier)
                                      .selectLocation,
                                ),
                              ],
                            ),
                            SizedBox(height: AppPadding.sectionGap),
                            _FormSection(
                              title: context.l10n.itemFormIdentifiers,
                              children: <Widget>[
                                SDTextField(
                                  label: context.l10n.commonSku,
                                  controller: _sku,
                                  textInputAction: TextInputAction.next,
                                ),
                                SDTextField(
                                  label: context.l10n.commonBarcode,
                                  controller: _barcode,
                                  textInputAction: TextInputAction.next,
                                ),
                              ],
                            ),
                            SizedBox(height: AppPadding.sectionGap),
                            _FormSection(
                              title: context.l10n.commonNotes,
                              children: <Widget>[
                                SDTextField(
                                  label: context.l10n.commonDescription,
                                  controller: _description,
                                  maxLines: 3,
                                ),
                                SDTextField(
                                  label: context.l10n.itemFormPrivateNotes,
                                  controller: _notes,
                                  maxLines: 3,
                                ),
                              ],
                            ),
                          ],
                        ),
                ),
                SizedBox(height: AppPadding.sectionGap),
              ],
            ),
          ),
          AppPinnedAction(
            label: context.l10n.actionSave,
            isBusy: state.isSaving,
            onPressed: state.isSaving ? null : _submit,
          ),
        ],
      ),
    );
  }
}

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/constants/app_icon_constant.dart';
import '../../../../../core/error/failure_presenter.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/state/form_seed.dart';
import '../../../../../core/theme/app_padding.dart';
import '../../../../../core/theme/app_tag_hue.dart';
import '../../../../../core/theme/app_theme_context.dart';
import '../../../../../core/widgets/app_dialog.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../../core/widgets/app_pinned_action.dart';
import '../../../domain/entities/marketplace.dart';
import '../../../providers.dart';
import '../../controllers/marketplace_form_controller.dart';
import '../../widgets/marketplace_hue_field.dart';

/// Adds a marketplace or edits one seller-owned marketplace record.
///
/// Name, estimated fee rate, and deletion live here together. The list only
/// opens this screen, so there is one editing surface for the record.
class MarketplaceDetailScreen extends ConsumerStatefulWidget {
  const MarketplaceDetailScreen({this.marketplaceId, super.key});

  /// Null to add, set to edit.
  final String? marketplaceId;

  @override
  ConsumerState<MarketplaceDetailScreen> createState() =>
      _MarketplaceDetailScreenState();
}

class _MarketplaceDetailScreenState
    extends ConsumerState<MarketplaceDetailScreen>
    with FormSeed<MarketplaceDetailScreen> {
  final TextEditingController _name = TextEditingController();

  @override
  void initState() {
    super.initState();

    if (widget.marketplaceId == null) {
      WidgetsBinding.instance.addPostFrameCallback((Duration _) {
        ref.read(marketplaceFormControllerProvider.notifier).startCreate();
      });
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _seed(Marketplace marketplace) {
    _name.text = marketplace.name;
    ref.read(marketplaceFormControllerProvider.notifier).seed(marketplace);
  }

  Future<void> _submit() async {
    final NavigatorState navigator = Navigator.of(context);

    if (_name.text.trim().isEmpty) {
      SDNotice(
        message: context.l10n.marketplaceNameRequired,
        kind: SDNoticeKind.error,
      ).show(context);

      return;
    }

    try {
      final String? id = await ref
          .read(marketplaceFormControllerProvider.notifier)
          .submit(name: _name.text, marketplaceId: widget.marketplaceId);

      if (id == null || !mounted) return;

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

  Future<void> _confirmDelete(String marketplaceId) async {
    await AppDialog.show(
      context,
      AppDialog(
        title: context.l10n.marketplaceDeleteTitle,
        message: context.l10n.marketplaceDeleteBody,
        icon: AppIconConstant.warning,
        actions: <AppDialogAction>[
          AppDialogAction(
            label: context.l10n.actionDelete,
            isDestructive: true,
            onPressed: () => _delete(marketplaceId),
          ),
          AppDialogAction(label: context.l10n.actionCancel, onPressed: () {}),
        ],
      ),
    );
  }

  Future<void> _delete(String marketplaceId) async {
    final NavigatorState navigator = Navigator.of(context);

    try {
      await ref
          .read(marketplaceFormControllerProvider.notifier)
          .delete(marketplaceId);

      if (!mounted) return;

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
    final MarketplaceFormState state = ref.watch(
      marketplaceFormControllerProvider,
    );
    final String? id = widget.marketplaceId;
    final AsyncValue<List<Marketplace>> source = ref.watch(
      marketplacesProvider,
    );
    final Marketplace? existing = id == null
        ? null
        : source.value
              ?.where((Marketplace row) => row.id == id && !row.isDeleted)
              .firstOrNull;

    if (id != null && !source.hasValue) return const SDLoading(page: true);
    if (existing != null) seedOnce(() => _seed(existing));

    return SDScaffold(
      header: AppHeader(
        title: id == null
            ? context.l10n.marketplaceAdd
            : context.l10n.marketplaceEditTitle,
        actions: <Widget>[
          if (id != null)
            SDRoundButton(
              icon: AppIconConstant.delete,
              label: context.l10n.actionDelete,
              onTap: state.isSaving ? null : () => _confirmDelete(id),
              iconColor: context.palette.danger,
            ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: AppPadding.horizontal),
              children: <Widget>[
                SizedBox(height: AppPadding.topGap),
                SDTextField(
                  label: context.l10n.marketplaceNameLabel,
                  controller: _name,
                  hint: context.l10n.marketplaceNameHint,
                  isRequired: true,
                  textInputAction: TextInputAction.next,
                  onChanged: (String _) => setState(() {}),
                ),
                SizedBox(height: SDSpacingConstant.h16),
                MarketplaceHueField(
                  label: context.l10n.marketplaceColorLabel,
                  helperText: context.l10n.marketplaceColorHelper,
                  selected: state.hue,
                  onSelected: (AppTagHue hue) => ref
                      .read(marketplaceFormControllerProvider.notifier)
                      .selectHue(hue),
                ),
              ],
            ),
          ),
          AppPinnedAction(
            label: context.l10n.actionSave,
            isBusy: state.isSaving,
            onPressed: state.canSubmit && _name.text.trim().isNotEmpty
                ? _submit
                : null,
          ),
        ],
      ),
    );
  }
}

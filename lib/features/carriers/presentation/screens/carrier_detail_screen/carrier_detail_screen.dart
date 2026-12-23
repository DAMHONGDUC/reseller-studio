import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/constants/app_icon_constant.dart';
import '../../../../../core/error/failure_presenter.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/state/form_seed.dart';
import '../../../../../core/theme/app_padding.dart';
import '../../../../../core/theme/app_theme_context.dart';
import '../../../../../core/widgets/app_dialog.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../../core/widgets/app_pinned_action.dart';
import '../../../domain/entities/carrier.dart';
import '../../../providers.dart';
import '../../controllers/carrier_form_controller.dart';

class CarrierDetailScreen extends ConsumerStatefulWidget {
  const CarrierDetailScreen({this.carrierId, super.key});

  final String? carrierId;

  @override
  ConsumerState<CarrierDetailScreen> createState() =>
      _CarrierDetailScreenState();
}

class _CarrierDetailScreenState extends ConsumerState<CarrierDetailScreen>
    with FormSeed<CarrierDetailScreen> {
  final TextEditingController _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final NavigatorState navigator = Navigator.of(context);
    if (_name.text.trim().isEmpty) return;

    try {
      final String? id = await ref
          .read(carrierFormControllerProvider.notifier)
          .submit(name: _name.text, carrierId: widget.carrierId);
      if (id == null || !mounted) return;
      navigator.pop();
    } catch (error) {
      if (!mounted) return;
      SDNotice(
        message: FailurePresenter.message(context, error),
        kind: SDNoticeKind.error,
      ).show(context);
    }
  }

  Future<void> _delete(String carrierId) async {
    final NavigatorState navigator = Navigator.of(context);
    try {
      await ref.read(carrierFormControllerProvider.notifier).delete(carrierId);
      if (!mounted) return;
      navigator.pop();
    } catch (error) {
      if (!mounted) return;
      SDNotice(
        message: FailurePresenter.message(context, error),
        kind: SDNoticeKind.error,
      ).show(context);
    }
  }

  Future<void> _confirmDelete(String carrierId) => AppDialog.show(
    context,
    AppDialog(
      title: context.l10n.carrierDeleteTitle,
      message: context.l10n.carrierDeleteBody,
      icon: AppIconConstant.warning,
      actions: <AppDialogAction>[
        AppDialogAction(
          label: context.l10n.actionDelete,
          isDestructive: true,
          onPressed: () => _delete(carrierId),
        ),
        AppDialogAction(label: context.l10n.actionCancel, onPressed: () {}),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final bool isSaving = ref.watch(carrierFormControllerProvider);
    final String? id = widget.carrierId;
    final AsyncValue<List<Carrier>> source = ref.watch(carriersProvider);
    final Carrier? existing = id == null
        ? null
        : source.value
              ?.where(
                (Carrier carrier) => carrier.id == id && !carrier.isDeleted,
              )
              .firstOrNull;

    if (id != null && !source.hasValue) return const SDLoading(page: true);
    if (existing != null) seedOnce(() => _name.text = existing.name);

    return SDScaffold(
      header: AppHeader(
        title: id == null
            ? context.l10n.carrierAdd
            : context.l10n.carrierEditTitle,
        actions: <Widget>[
          if (id != null)
            SDRoundButton(
              icon: AppIconConstant.delete,
              label: context.l10n.actionDelete,
              onTap: isSaving ? null : () => _confirmDelete(id),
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
                  label: context.l10n.carrierNameLabel,
                  controller: _name,
                  hint: context.l10n.carrierNameHint,
                  isRequired: true,
                  textInputAction: TextInputAction.done,
                  onChanged: (String _) => setState(() {}),
                  onSubmitted: (_) => _submit(),
                ),
              ],
            ),
          ),
          AppPinnedAction(
            label: context.l10n.actionSave,
            isBusy: isSaving,
            onPressed: !isSaving && _name.text.trim().isNotEmpty
                ? _submit
                : null,
          ),
        ],
      ),
    );
  }
}

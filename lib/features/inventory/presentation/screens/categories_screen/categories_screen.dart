import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/constants/app_icon_constant.dart';
import '../../../../../core/error/failure_presenter.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_padding.dart';
import '../../../../../core/widgets/app_add_fab_scaffold.dart';
import '../../../../../core/widgets/app_dialog.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../../core/widgets/app_list_row.dart';
import '../../../../../core/widgets/app_row_icon_button.dart';
import '../../../../../core/widgets/name_entry_sheet.dart';
import '../../../domain/entities/item.dart';
import '../../../domain/entities/item_category.dart';
import '../../../providers.dart';
import '../../controllers/catalog_controller.dart';

/// Categories — what kind of thing each item is (plan §10).
///
/// **Each row carries its item count**, because the only question a seller
/// asks on this screen is which categories are actually earning their keep,
/// and a list of bare names cannot answer it.
///
/// Deleting is a soft delete (hard rule 15): items point at these, and a hard
/// delete would leave them categorised as nothing with no way to tell that
/// from never having been categorised.
class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final String? name = await NameEntrySheet.show(
      context,
      title: context.l10n.categoryNew,
      label: context.l10n.commonName,
      hint: context.l10n.categoryNameHint,
    );

    if (name == null || !context.mounted) return;

    await _write(
      context,
      () =>
          ref.read(catalogControllerProvider.notifier).saveCategory(name: name),
      null,
    );
  }

  Future<void> _rename(
    BuildContext context,
    WidgetRef ref,
    ItemCategory category,
  ) async {
    final String? name = await NameEntrySheet.show(
      context,
      title: context.l10n.categoryRename,
      label: context.l10n.commonName,
      initialValue: category.name,
    );

    if (name == null || !context.mounted) return;

    await _write(
      context,
      () => ref
          .read(catalogControllerProvider.notifier)
          .saveCategory(
            name: name,
            id: category.id,
            parentId: category.parentId,
          ),
      context.l10n.commonRenamed,
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    ItemCategory category,
    int itemCount,
  ) async {
    await AppDialog.show(
      context,
      AppDialog(
        title: context.l10n.categoryDeleteConfirmTitle(category.name),
        message: itemCount == 0
            ? context.l10n.categoryDeleteUnused
            : context.l10n.categoryDeleteInUse(itemCount),
        icon: AppIconConstant.warning,
        actions: <AppDialogAction>[
          AppDialogAction(
            label: context.l10n.actionDelete,
            isDestructive: true,
            onPressed: () => _write(
              context,
              () => ref
                  .read(catalogControllerProvider.notifier)
                  .deleteCategory(category.id),
              context.l10n.commonDeleted,
            ),
          ),
          AppDialogAction(label: context.l10n.actionCancel, onPressed: () {}),
        ],
      ),
    );
  }

  /// The one place a write's outcome becomes a message.
  /// A [done] of null is an add: the new row appearing in the list behind is
  /// the confirmation, so nothing is said (owner's rule).
  Future<void> _write(
    BuildContext context,
    Future<void> Function() action,
    String? done,
  ) async {
    try {
      await action();

      if (!context.mounted || done == null) return;

      SDNotice(message: done).show(context);
    } catch (error) {
      // Already logged by the controller.
      if (!context.mounted) return;

      SDNotice(
        message: FailurePresenter.message(context, error),
        kind: SDNoticeKind.error,
      ).show(context);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<ItemCategory>> source = ref.watch(categoriesProvider);
    final List<ItemCategory> categories =
        source.value ?? const <ItemCategory>[];
    final List<Item> items = ref.watch(itemsProvider).value ?? const <Item>[];

    return AppAddFabScaffold(
      appBar: AppHeader(title: context.l10n.categoriesTitle),
      addLabel: context.l10n.categoryAdd,
      onAdd: () => _add(context, ref),
      body: switch (source) {
        AsyncLoading<List<ItemCategory>>() when !source.hasValue =>
          const SDLoading(page: true),
        _ when categories.isEmpty => SDEmptyState(
          icon: AppIconConstant.category,
          title: context.l10n.categoriesEmptyTitle,
          kind: SDEmptyKind.page,
          body: context.l10n.categoriesEmptyBody,
          actionLabel: context.l10n.categoryAdd,
          onAction: () => _add(context, ref),
        ),
        _ => ListView(
          padding: AppAddFabScaffold.listPadding(context),
          children: <Widget>[
            SizedBox(height: AppPadding.topGap),
            AppListCard(
              children: categories.map((ItemCategory category) {
                final int count = items
                    .where((Item item) => item.categoryId == category.id)
                    .length;

                return AppListRow(
                  title: category.name,
                  subtitle: context.l10n.categoryItemCount(count),
                  icon: AppIconConstant.category,
                  onTap: () => _rename(context, ref, category),
                  trailing: AppRowIconButton(
                    icon: AppIconConstant.delete,
                    tooltip: context.l10n.actionDelete,
                    onPressed: () =>
                        _confirmDelete(context, ref, category, count),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      },
    );
  }
}

import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/constants/app_icon_constant.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/router/app_routes.dart';
import '../../../../../core/theme/app_padding.dart';
import '../../../../../core/time/app_clock.dart';
import '../../../../../core/widgets/app_add_fab_scaffold.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../../core/widgets/app_list_row.dart';
import '../../../domain/entities/source.dart';
import '../../../domain/entities/supplier_product.dart';
import '../../../domain/services/supplier_cost.dart';
import '../../../providers.dart';
import '../../../supplier_product_constant.dart';

/// One supplier's products, each with what an order costs and whether it is
/// listed yet.
class SupplierDetailScreen extends ConsumerWidget {
  const SupplierDetailScreen({required this.sourceId, super.key});

  final String sourceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Source? supplier = ref
        .watch(suppliersProvider)
        .where((Source source) => source.id == sourceId)
        .firstOrNull;
    final List<SupplierProduct> products = ref.watch(
      supplierProductsForSourceProvider(sourceId),
    );

    return AppAddFabScaffold(
      appBar: AppHeader(title: supplier?.name ?? context.l10n.suppliersTitle),
      addLabel: context.l10n.supplierProductAdd,
      onAdd: () => context.push(AppRoutes.addSupplierProduct(sourceId)),
      body: products.isEmpty
          ? SDEmptyState(
              icon: AppIconConstant.addBox,
              title: context.l10n.supplierProductsEmptyTitle,
              kind: SDEmptyKind.page,
              body: context.l10n.supplierProductsEmptyBody,
              actionLabel: context.l10n.supplierProductAdd,
              onAction: () =>
                  context.push(AppRoutes.addSupplierProduct(sourceId)),
            )
          : ListView(
              padding: AppAddFabScaffold.listPadding(context),
              children: <Widget>[
                SizedBox(height: AppPadding.topGap),
                AppListCard(
                  children: <Widget>[
                    for (final SupplierProduct product in products)
                      _ProductRow(product: product),
                  ],
                ),
              ],
            ),
    );
  }
}

class _ProductRow extends ConsumerWidget {
  const _ProductRow({required this.product});

  final SupplierProduct product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int? stock = product.stock;
    final bool recheck = SupplierCost.needsRecheck(
      product,
      ref.watch(clockProvider).now(),
      afterDays: SupplierProductConstant.recheckAfterDays,
    );

    return AppListRow(
      title: product.title,
      subtitle: <String>[
        if (product.itemId == null)
          context.l10n.supplierProductNotListed
        else
          context.l10n.supplierProductListed,
        if (stock != null) context.l10n.supplierProductStockValue(stock),
        if (recheck) context.l10n.supplierProductRecheck,
      ].join(' · '),
      trailingText: context.money(SupplierCost.landed(product)),
      onTap: () =>
          context.push(AppRoutes.supplierProduct(product.sourceId, product.id)),
    );
  }
}

import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/constants/app_icon_constant.dart';
import '../../../../../core/error/failure_presenter.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/money/money.dart';
import '../../../../../core/router/app_routes.dart';
import '../../../../../core/theme/app_padding.dart';
import '../../../../../core/theme/app_theme_context.dart';
import '../../../../../core/time/app_clock.dart';
import '../../../../../core/utils/date_time_utils.dart';
import '../../../../../core/widgets/app_dialog.dart';
import '../../../../../core/widgets/app_filter_strip.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../../core/widgets/app_list_empty_state.dart';
import '../../../../../core/widgets/app_row_chevron.dart';
import '../../../../../core/widgets/app_sheet.dart';
import '../../../../../core/widgets/money_field.dart';
import '../../../../inventory/domain/entities/item.dart';
import '../../../../inventory/providers.dart';
import '../../../../listings/domain/entities/listing.dart';
import '../../../../listings/providers.dart';
import '../../../../subscription/domain/services/plan_gate.dart';
import '../../../../subscription/presentation/widgets/plan_block_sheet.dart';
import '../../../../subscription/providers.dart';
import '../../../../workspace/providers.dart';
import '../../../domain/entities/offer.dart';
import '../../../domain/services/offer_evaluation.dart';
import '../../../providers.dart';
import '../../controllers/offer_actions_controller.dart';
import '../../offer_filter_label.dart';

part 'offers_screen_card.dart';
part 'offers_screen_counter_sheet.dart';

/// Offers (plan §8) — `Pending | Accepted | Declined | Expired`.
///
/// **Pending opens first**, unlike every other filtered list in the app, which
/// opens on "All". An offer is the only thing here with a countdown attached:
/// the tab a seller wants is the one with a deadline, and there is no "all
/// offers" question worth asking.
///
/// Each card shows how far below the asking price the buyer came, because
/// that is the number the decision turns on and making the seller work it out
/// is the whole reason offers get ignored.
class OffersScreen extends ConsumerWidget {
  const OffersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Offer>> source = ref.watch(offersProvider);
    final List<Offer> offers = ref.watch(visibleOffersProvider);
    final Map<OfferFilter, int> counts = ref.watch(offerCountsProvider);
    final OfferFilter selected = ref.watch(offerFilterProvider);

    return SDScaffold(
      header: AppHeader(title: context.l10n.offersTitle),
      body: Column(
        children: <Widget>[
          SizedBox(height: AppPadding.topGap),
          AppFilterStrip(
            children: <Widget>[
              for (final OfferFilter filter in OfferFilter.values)
                SDChoiceChip(
                  label:
                      '${OfferFilterLabel.of(context, filter)} ${counts[filter] ?? 0}',
                  selected: filter == selected,
                  onTap: () =>
                      ref.read(offerFilterProvider.notifier).select(filter),
                ),
            ],
          ),
          SizedBox(height: AppPadding.topGap),
          Expanded(
            child: switch (source) {
              AsyncLoading<List<Offer>>() when !source.hasValue =>
                const SDLoading(page: true),
              AsyncError<List<Offer>>() => SDEmptyState(
                icon: AppIconConstant.error,
                title: context.l10n.offersLoadFailed,
                kind: SDEmptyKind.page,
                body: context.l10n.commonCouldNotLoad,
              ),
              _ when offers.isEmpty => AppListEmptyState(
                hasAny: (source.value ?? const <Offer>[]).isNotEmpty,
                noMatchMessage: context.l10n.offersNoMatch,
                emptyIcon: AppIconConstant.localOffer,
                emptyTitle: context.l10n.offersEmptyTitle,
                emptyMessage: context.l10n.offersEmptyBody,
                emptyActionLabel: context.l10n.commonViewListings,
                onEmptyAction: () => context.push(AppRoutes.listings),
              ),
              _ => ListView.separated(
                padding: AppPadding.screen(context),
                itemCount: offers.length,
                separatorBuilder: (BuildContext context, int index) {
                  return SizedBox(height: AppPadding.listItemGap);
                },
                itemBuilder: (BuildContext context, int index) {
                  return _OfferCard(offer: offers[index]);
                },
              ),
            },
          ),
        ],
      ),
    );
  }
}

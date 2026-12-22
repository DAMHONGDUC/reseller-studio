import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/account/account_kind.dart';
import '../../../../../core/constants/app_icon_constant.dart';
import '../../../../../core/constants/log_tag_constant.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/local/local_providers.dart';
import '../../../../../core/money/money.dart';
import '../../../../../core/router/app_routes.dart';
import '../../../../../core/theme/app_padding.dart';
import '../../../../../core/theme/app_radius.dart';
import '../../../../../core/theme/app_theme_context.dart';
import '../../../../../core/time/app_clock.dart';
import '../../../../../core/utils/date_time_utils.dart';
import '../../../../../core/widgets/add_stock_sheet.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../../core/widgets/app_list_row.dart';
import '../../../../../core/widgets/app_marketplace_tag.dart';
import '../../../../../core/widgets/app_profit_hero.dart';
import '../../../../../core/widgets/app_row_chevron.dart';
import '../../../../../core/widgets/app_section.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../../../core/widgets/app_status_card.dart';
import '../../../../../core/widgets/notification_bell.dart';
import '../../../../../core/widgets/workspace_switcher_sheet.dart';
import '../../../../analytics/domain/entities/analytics_summary.dart';
import '../../../../analytics/providers.dart';
import '../../../../inventory/domain/entities/item.dart';
import '../../../../offers/domain/entities/offer.dart';
import '../../../../offers/providers.dart';
import '../../../../orders/domain/entities/order.dart';
import '../../../../orders/domain/services/payout_reconciliation.dart';
import '../../../../orders/providers.dart';
import '../../../../subscription/domain/enums/seller_plan.dart';
import '../../../../subscription/providers.dart';
import '../../../../workspace/domain/entities/workspace.dart';
import '../../../../workspace/providers.dart';
import '../../../domain/enums/getting_started_step.dart';
import '../../../domain/enums/workspace_activity.dart';
import '../../../home_constant.dart';
import '../../../providers.dart';
import '../../widgets/flow_overview_sheet.dart';

part 'home_screen_activity_row.dart';
part 'home_screen_all_clear.dart';
part 'home_screen_attention_tile.dart';
part 'home_screen_flow_overview.dart';
part 'home_screen_getting_started.dart';
part 'home_screen_guest_banner.dart';
part 'home_screen_needs_attention.dart';
part 'home_screen_performance_block.dart';
part 'home_screen_premium_banner.dart';
part 'home_screen_quick_action.dart';
part 'home_screen_recent_activity.dart';
part 'home_screen_shortcuts.dart';
part 'home_screen_start_here.dart';

/// Home — "what do I need to do today?".
///
/// **Needs Attention opens the screen** — owner's rule, and the plan's own
/// core principle: *tell the seller what needs attention today, then make the
/// action fast*. It is a grid of tiles with the count set large, so the
/// number is the first thing read rather than the last.
///
/// **Three shortcuts sit directly under it** — Add stock filled, Quick Action
/// and Record sale outlined — the fast half of the same principle. See
/// [HomeShortcut].
///
/// **The body is built whole, not lazily**, so the Quick Action shortcut has
/// a section to scroll to: a lazy list has not built what is off screen.
///
/// Below that the hierarchy is deliberate and has exactly one loud element:
/// profit as a filled hero, then three quiet tiles. The whole order is in
/// `lib/features/home/CLAUDE.md`.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  /// The Quick Action section's header — what the shortcut scrolls to.
  final GlobalKey _quickActionKey = GlobalKey();

  void _scrollToQuickAction() {
    final BuildContext? section = _quickActionKey.currentContext;

    if (section == null) return;

    unawaited(
      Scrollable.ensureVisible(
        section,
        duration: SDMotion.of(context, SDMotion.slow),
        curve: Curves.easeInOutCubic,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Workspace? workspace = ref.watch(currentWorkspaceProvider);

    return SDScaffold(
      header: AppHeader(
        title: workspace?.name ?? context.l10n.appTitle,
        // No subtitle. "Your business today" was decoration, and it cost a
        // second row of chrome on the one screen whose content — what needs
        // attention — is the reason the app was opened.
        actions: <Widget>[
          // The inbox first, then search: one says something happened, the
          // other is a place to go looking.
          const NotificationBell(),
          SDRoundButton(
            icon: AppIconConstant.search,
            label: context.l10n.homeShortcutSearch,
            // Global search is reached from Home because Home is where a
            // seller starts (plan §5's global entry points). It sits outside
            // the shell so it can send them into any tab.
            // No account needed: search reads the store this seller already
            // has, whichever one that is.
            onTap: () => context.push(AppRoutes.search),
          ),
          // Moved here from the shortcut row: a way to find a thing as much
          // as to add one, and Add stock offers it too.
          SDRoundButton(
            icon: AppIconConstant.barcodeScanner,
            label: context.l10n.inventoryScan,
            onTap: () => context.push(AppRoutes.scanner),
          ),
          // About doubles as the guide to both loops, and a seller asking
          // "how does this work?" asks it here first.
          SDRoundButton(
            icon: AppIconConstant.info,
            label: context.l10n.homeAboutTooltip,
            onTap: () => context.push(AppRoutes.about),
          ),
        ],
        onTitle: workspace == null
            ? null
            : () => WorkspaceSwitcherSheet.show(context),
      ),
      // Not a lazy `ListView`: the Quick Action shortcut scrolls to a section
      // at the bottom, and a lazy list has not built it.
      body: SingleChildScrollView(
        padding: AppPadding.fullBleed(context, floatingNav: true),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SizedBox(height: AppPadding.topGap),
            // Above the upsell on purpose: one offers more, the other says what
            // is about to be lost.
            const _HomeGuestBanner(),
            if (_HomeGuestBanner.shows(ref))
              SizedBox(height: AppPadding.listItemGap),
            const _HomePremiumBanner(),
            if (_HomePremiumBanner.shows(ref))
              SizedBox(height: AppPadding.listItemGap),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppPadding.horizontal),
              child: AppSectionHeader(
                title: context.l10n.homeNeedsAttention,
                first: true,
              ),
            ),
            const _NeedsAttention(),
            SizedBox(height: AppPadding.listItemGap),
            _HomeShortcuts(onQuickAction: _scrollToQuickAction),
            const _GettingStarted(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppPadding.horizontal),
              child: AppSectionHeader(title: context.l10n.homePerformance),
            ),
            const _PerformanceBlock(),
            const _HomeFlowOverview(),
            const _RecentActivity(),
            Padding(
              key: _quickActionKey,
              padding: EdgeInsets.symmetric(horizontal: AppPadding.horizontal),
              child: AppSectionHeader(
                title: context.l10n.homeQuickAction,
                subtitle: context.l10n.homeQuickActionSubtitle,
              ),
            ),
            const _QuickAction(),
          ],
        ),
      ),
    );
  }
}

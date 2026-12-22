import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../features/notifications/providers.dart';
import '../constants/app_icon_constant.dart';
import '../extensions/context_extensions.dart';
import '../router/app_routes.dart';
import '../router/navigation_utils.dart';

/// The way into the inbox, and the only place unread is visible at a glance.
///
/// In `core/widgets/` rather than in the notifications feature: it is drawn by
/// Home, which may not reach into another feature's `presentation/`. Reading
/// that feature's `providers.dart` is the allowed direction.
///
/// **A dot, not a number.** The count is what the inbox is for; on the bell it
/// would be a figure the seller has to interpret before they can decide
/// whether to look. The tooltip carries it for anyone who wants it, and for a
/// screen reader.
class NotificationBell extends ConsumerWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int unread = ref.watch(unreadNotificationCountProvider);

    return SDRoundButton(
      icon: AppIconConstant.notifications,
      label: unread == 0
          ? context.l10n.notificationsTitle
          : context.l10n.notificationsUnread(unread),
      badge: unread,
      onTap: () {
        // A guest has an empty inbox by definition — the rows live under a
        // user document, written only by Cloud Functions, and there is no
        // account for one to belong to.
        if (!NavigationUtils.requireAccount(context, ref)) return;

        context.push(AppRoutes.notifications);
      },
    );
  }
}

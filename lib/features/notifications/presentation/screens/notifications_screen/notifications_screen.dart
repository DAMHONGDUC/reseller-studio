import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/constants/app_icon_constant.dart';
import '../../../../../core/error/failure_presenter.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/router/app_routes.dart';
import '../../../../../core/theme/app_padding.dart';
import '../../../../../core/theme/app_theme_context.dart';
import '../../../../../core/utils/date_time_utils.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../workspace/providers.dart';
import '../../../domain/entities/app_notification.dart';
import '../../../domain/enums/notification_type.dart';
import '../../../providers.dart';

part 'notifications_screen_row.dart';

/// The inbox (plan §22) — what the app told you while you were not looking.
///
/// **The push and this screen are the same notification, not two features.**
/// A push is best-effort: permission may be off, the phone may be in a field
/// with no signal, the seller may have swiped it away half-read. The Firestore
/// row is the durable half, and it is what this screen reads — which is why a
/// seller who never grants permission still has a working notification centre.
///
/// **Read-only apart from the tick.** Rows are written by Cloud Functions
/// (`firestore.rules` refuses a client create), and the only write the app
/// makes is `readAt`.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  Future<void> _markAllRead(
    BuildContext context,
    WidgetRef ref,
    List<AppNotification> notifications,
  ) async {
    try {
      await ref
          .read(notificationControllerProvider.notifier)
          .markAllRead(notifications);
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
    final List<AppNotification> notifications =
        ref.watch(notificationsProvider).value ?? const <AppNotification>[];
    final int unread = ref.watch(unreadNotificationCountProvider);

    return SDScaffold(
      header: AppHeader(
        title: context.l10n.notificationsTitle,
        actions: <Widget>[
          // Only while there is something to clear. A control that does
          // nothing is worse than no control.
          if (unread > 0)
            SDRoundButton(
              icon: AppIconConstant.markEmailRead,
              label: context.l10n.notificationsMarkAllRead,
              onTap: () => _markAllRead(context, ref, notifications),
            ),
          // Where a seller looks the moment a reminder annoys them, which is
          // the moment they would otherwise reach for the OS switch and lose
          // every other reminder with it.
          SDRoundButton(
            icon: AppIconConstant.tune,
            label: context.l10n.notificationSettingsTitle,
            onTap: () => context.push(AppRoutes.notificationSettings),
          ),
        ],
      ),
      body: notifications.isEmpty
          ? SDEmptyState(
              icon: AppIconConstant.notifications,
              title: context.l10n.notificationsEmptyTitle,
              kind: SDEmptyKind.page,
              body: context.l10n.notificationsEmptyMessage,
            )
          : ListView.separated(
              padding: AppPadding.fullBleed(context),
              itemCount: notifications.length,
              separatorBuilder: (BuildContext context, int _) {
                return const SDDivider();
              },
              itemBuilder: (BuildContext context, int index) {
                return _NotificationRow(notification: notifications[index]);
              },
            ),
    );
  }
}

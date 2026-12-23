import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../../core/constants/app_icon_constant.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_padding.dart';
import '../../../../../core/theme/app_theme_context.dart';
import '../../../../../core/utils/date_time_utils.dart';
import '../../../../../core/widgets/app_header.dart';
import '../../../../auth/providers.dart';
import '../../../domain/entities/activity_entry.dart';
import '../../../providers.dart';

part 'activity_screen_row.dart';

/// The audit log (plan §23) — who changed what, most recent first.
///
/// **Read-only, and there is no way to make it otherwise.** Entries come from
/// Cloud Functions triggers, which is what stops `actorId` being forged
/// (hard rule 12); the repository has no `save` and the screen has no create
/// action.
///
/// **It is empty until the functions are deployed**, in every environment
/// including a widget test. The empty state is written for the ordinary reason a
/// workspace has no history — it is new — rather than for the missing backend,
/// because a seller should never be shown the app's deployment state.
class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<ActivityEntry> entries =
        ref.watch(recentActivityProvider).value ?? const <ActivityEntry>[];

    return SDScaffold(
      header: AppHeader(title: context.l10n.activityTitle),
      body: entries.isEmpty
          ? SDEmptyState(
              icon: AppIconConstant.history,
              title: context.l10n.activityEmptyTitle,
              kind: SDEmptyKind.page,
              body: context.l10n.activityEmptyMessage,
            )
          : ListView.separated(
              padding: AppPadding.fullBleed(context),
              itemCount: entries.length,
              separatorBuilder: (BuildContext context, int _) {
                return const SDDivider();
              },
              itemBuilder: (BuildContext context, int index) {
                return _ActivityRow(entry: entries[index]);
              },
            ),
    );
  }
}

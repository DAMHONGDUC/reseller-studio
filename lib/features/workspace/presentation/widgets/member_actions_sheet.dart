import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/constants/app_icon_constant.dart';
import '../../../../core/error/failure_presenter.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/app_sheet_action_row.dart';
import '../../../../core/widgets/app_sheet_option_list.dart';
import '../../../../core/widgets/option_picker_sheet.dart';
import '../../../listings/domain/enums/listing_status.dart';
import '../../domain/entities/workspace.dart';
import '../controllers/team_controller.dart';
import '../screens/team_screen/team_screen.dart';

/// What an admin may do to one teammate: change what they can do, or let them
/// go (plan §24).
///
/// **Never opened on your own row** — hard rule 11: nobody edits their own
/// membership, and the rules refuse it whatever the UI offers. The Team screen
/// is what does not open this on yourself.
///
/// **The last owner is refused by the backend, not here.** That check is a
/// count of the owners in the collection, which a client cannot take and a
/// rule cannot express; the message the callable returns is what the seller
/// sees.
class MemberActionsSheet extends ConsumerWidget {
  const MemberActionsSheet({required this.member, super.key});

  final Member member;

  static Future<void> show(BuildContext context, Member member) =>
      showSDSheet<void>(context, sheet: MemberActionsSheet(member: member));

  Future<void> _changeRole(BuildContext context, WidgetRef ref) async {
    final MemberRole? picked = await OptionPickerSheet.show<MemberRole>(
      context,
      title: context.l10n.teamRole,
      selected: member.role,
      options: MemberRole.values
          .map(
            (MemberRole role) => PickerOption<MemberRole>(
              value: role,
              label: RoleLabel.of(context, role),
              caption: RoleLabel.description(context, role),
            ),
          )
          .toList(),
    );

    if (picked == null || picked == member.role || !context.mounted) return;

    await _run(
      context,
      ref,
      () => ref
          .read(teamControllerProvider.notifier)
          .changeRole(memberUid: member.uid, role: picked),
      context.l10n.teamRoleChanged,
    );
  }

  Future<void> _confirmRemove(BuildContext context, WidgetRef ref) async {
    await AppDialog.show(
      context,
      AppDialog(
        title: context.l10n.teamRemoveConfirmTitle,
        message: context.l10n.teamRemoveConfirmBody(_name(context)),
        icon: AppIconConstant.warning,
        actions: <AppDialogAction>[
          AppDialogAction(
            label: context.l10n.teamRemove,
            isDestructive: true,
            onPressed: () => _run(
              context,
              ref,
              () =>
                  ref.read(teamControllerProvider.notifier).remove(member.uid),
              context.l10n.teamRemoved,
            ),
          ),
          AppDialogAction(label: context.l10n.actionCancel, onPressed: () {}),
        ],
      ),
    );
  }

  /// Closes the sheet first, so the confirmation is not covered by the sheet
  /// that raised it — the same shape `ItemActionsSheet` uses.
  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function() action,
    String done,
  ) async {
    final NavigatorState navigator = Navigator.of(context);

    try {
      await action();

      if (!context.mounted) return;

      if (navigator.canPop()) navigator.pop();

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

  String _name(BuildContext context) =>
      member.displayName ?? member.email ?? context.l10n.teamMemberFallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Widget> actions = <Widget>[
      AppSheetActionRow(
        icon: AppIconConstant.badge,
        label: context.l10n.teamChangeRole,
        onTap: () => _changeRole(context, ref),
      ),
      AppSheetActionRow(
        icon: AppIconConstant.personRemove,
        label: context.l10n.teamRemove,
        isDestructive: true,
        onTap: () {
          Navigator.of(context).pop();
          _confirmRemove(context, ref);
        },
      ),
    ];

    return AppSheet(
      title: _name(context),
      child: AppSheetOptionList(
        itemCount: actions.length,
        itemBuilder: (BuildContext context, int index) {
          return actions[index];
        },
      ),
    );
  }
}

import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../constants/log_tag_constant.dart';
import '../extensions/context_extensions.dart';
import '../permissions/app_permission.dart';
import '../permissions/system_permissions.dart';
import '../providers/system_permissions_provider.dart';
import '../theme/app_theme_context.dart';
import 'app_sheet.dart';

/// What a seller sees once the system will no longer ask for a permission.
///
/// Without it a refused camera reads as "Something went wrong" and the seller
/// has no way back but to find the app's page in Settings themselves. The
/// sheet names what is off, why the app wants it, and opens that page.
///
/// Shown only when the system has stopped asking — a refusal it will still
/// ask about again is the seller changing their mind, not a dead end.
class PermissionSettingsSheet extends ConsumerWidget {
  const PermissionSettingsSheet._({required this.permission});

  final AppPermission permission;

  static Future<void> show(
    BuildContext context, {
    required AppPermission permission,
  }) {
    SDLogger.action(
      LogTagConstant.permission,
      'Permission settings sheet shown',
      <String, Object>{'permission': permission.name},
    );

    return showSDSheet<void>(
      context,
      sheet: PermissionSettingsSheet._(permission: permission),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppSheet(
      title: permission.blockedTitle(context),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SDRoundIcon(
                permission.blockedIcon,
                color: context.palette.warning,
              ),
              SizedBox(width: SDSpacingConstant.w12),
              Expanded(
                child: Text(
                  permission.blockedMessage(context),
                  style: context.textTheme.bodyMedium!.copyWith(
                    color: context.palette.muted,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: SDSpacingConstant.h20),
          SDButton(
            label: context.l10n.permissionOpenSettings,
            onPressed: () {
              final SystemPermissions permissions = ref.read(
                systemPermissionsProvider,
              );

              SDLogger.action(
                LogTagConstant.permission,
                'Open settings tapped',
                <String, Object>{'permission': permission.name},
              );
              // Pop first, so the seller comes back to their screen, not here.
              Navigator.of(context).pop();
              unawaited(permissions.openAppSettings());
            },
          ),
          SizedBox(height: SDSpacingConstant.h8),
          SDButton(
            label: context.l10n.permissionNotNow,
            variant: SDButtonVariant.secondary,
            size: SDButtonSize.small,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../theme/app_padding.dart';
import '../theme/app_theme_context.dart';

/// A whole screen that stands in for the app: startup failed, or the owner posted a notice.
class AppErrorView extends StatelessWidget {
  const AppErrorView({
    required this.icon,
    required this.title,
    required this.message,
    this.isWarning = false,
    this.detail,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;

  /// Amber for a pause that ends by itself; red for something broken.
  final bool isWarning;

  /// A second, quieter paragraph.
  final String? detail;

  static const int detailMaxLines = 6;

  @override
  Widget build(BuildContext context) {
    return SDScaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: AppPadding.horizontal),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SDIcon(
                  icon,
                  size: SDIconSize.hero,
                  color: isWarning
                      ? context.palette.warning
                      : context.palette.danger,
                ),
                SizedBox(height: SDSpacingConstant.h16),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: context.textTheme.titleLarge,
                ),
                SizedBox(height: SDSpacingConstant.h8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodyMedium!.muted(context),
                ),
                if (detail case final String text) ...<Widget>[
                  SizedBox(height: SDSpacingConstant.h24),
                  Text(
                    text,
                    textAlign: TextAlign.center,
                    maxLines: detailMaxLines,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

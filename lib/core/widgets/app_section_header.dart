import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../theme/app_padding.dart';

/// The title over a card, held off the section above it.
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    required this.title,
    this.subtitle,
    this.leading,
    this.action,
    this.first = false,
    super.key,
  });

  final String title;
  final String? subtitle;

  /// A mark before the title, such as a marketplace's colour.
  final Widget? leading;
  final Widget? action;

  /// The first section of a screen keeps no gap above it.
  final bool first;

  @override
  Widget build(BuildContext context) {
    final Widget header = SDSectionHeader(
      title,
      caption: subtitle,
      action: action,
    );

    return Padding(
      padding: AppPadding.sectionHeader(first: first),
      child: switch (leading) {
        final Widget mark => Row(
          children: <Widget>[
            SizedBox(width: SDSpacingConstant.w4),
            mark,
            SizedBox(width: SDSpacingConstant.w4),
            Expanded(child: header),
          ],
        ),
        null => header,
      },
    );
  }
}

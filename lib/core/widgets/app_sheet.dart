import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_padding.dart';

/// The body of every bottom sheet: the kit's, with the app's words and a body that scrolls when it is tall.
class AppSheet extends StatelessWidget {
  const AppSheet({
    required this.title,
    required this.child,
    this.action,
    this.heightFactor,
    this.canClose = true,
    super.key,
  });

  final String title;

  /// Scrolls by itself unless [heightFactor] is given; then the child fills the sheet and brings its own list.
  final Widget child;

  /// The sheet's one button, held under the scrolling body so it is always in view.
  final Widget? action;

  /// A fixed share of the screen, for a sheet that must not jump as its content changes.
  final double? heightFactor;

  /// False for a sheet that has to be answered: no close button, no handle.
  final bool canClose;

  /// What a sheet draws around itself when no `showSDSheet` does it, as a route page or an overlay.
  static ShapeBorder get shape => RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(
      top: Radius.circular(SDSpacingConstant.r24),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return SDSheet(
      title: title,
      closeLabel: canClose ? context.l10n.commonClose : null,
      heightFactor: heightFactor,
      child: heightFactor != null
          ? child
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Flexible(child: SingleChildScrollView(child: child)),
                if (action case final Widget button) ...<Widget>[
                  SizedBox(height: AppPadding.pinnedActionsGap),
                  button,
                ],
              ],
            ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../extensions/context_extensions.dart';
import 'app_header.dart';

/// The app bar a detail screen wears while one of its sections is open.
///
/// **It says a draft is waiting** (`docs/rules/SCREENS.md`): the title names
/// the open section, the record's title drops to the subtitle, the back arrow
/// becomes a close that cancels, and the actions control is gone.
///
/// The screen still owns the system back — it wraps itself in a `PopScope`
/// that cancels too, since this bar cannot see the route.
class AppEditingAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AppEditingAppBar({
    required this.section,
    required this.recordTitle,
    required this.onCancel,
    super.key,
  });

  /// The open section's own heading — "Pricing", "Shipping".
  final String section;

  final String recordTitle;

  /// Null while the save is in flight, matching the section's own Cancel.
  final VoidCallback? onCancel;

  @override
  Size get preferredSize => Size.fromHeight(AppHeader.height);

  @override
  Widget build(BuildContext context) {
    return SDHeaderBar(
      title: context.l10n.editingSectionTitle(section),
      subtitle: recordTitle,
      close: true,
      leadingLabel: context.l10n.actionCancel,
      // The button keeps its place while saving, so the title does not jump.
      onLeading: onCancel ?? () {},
    );
  }
}

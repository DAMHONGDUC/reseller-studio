import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

/// Top of every screen: the kit's bar, with a back button wherever there is something to go back to.
///
/// A tab screen starts its title at the edge; a pushed one centres it beside the button. The kit
/// adds the button that opens a closed tablet panel, so no screen asks for it.
class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppHeader({
    required this.title,
    this.subtitle,
    this.onTitle,
    this.canLeave = true,
    this.actions = const <Widget>[],
    super.key,
  });

  final String title;
  final String? subtitle;

  /// Given, the title opens something and says so with an arrow.
  final VoidCallback? onTitle;

  /// False on a step that has to be answered, whatever is under it.
  final bool canLeave;

  final List<Widget> actions;

  /// The bar's own height, for whatever has to line up with it.
  static double get height => const SDHeaderBar(title: '').preferredSize.height;

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final bool isPushed =
        canLeave && (ModalRoute.of(context)?.impliesAppBarDismissal ?? false);

    return SDHeaderBar(
      title: title,
      subtitle: subtitle,
      onTitle: onTitle,
      large: !isPushed,
      leadingLabel: MaterialLocalizations.of(context).backButtonTooltip,
      onLeading: isPushed ? () => Navigator.of(context).maybePop() : null,
      actions: actions,
    );
  }
}

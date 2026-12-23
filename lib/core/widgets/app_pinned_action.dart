import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../theme/app_padding.dart';

/// A screen's own action, holding the bottom edge.
///
/// **Owner's rule: a screen with content and an action button pins that
/// button.** Only the content scrolls, so a seller never scrolls to find out
/// how to finish and the way to finish is in the same place on every screen.
/// Three screens had written their own before this was extracted, which is
/// three chances for the gap above the button to be a different number.
///
/// The line between a screen's action and a row's is drawn in
/// `docs/rules/SCREENS.md`; a button that acts on one record stays on it.
///
/// It sits **below** the scroll view, never over it, so content can never pass
/// behind it — which is why it wears no surface and no blur:
/// `AppPadding.pinnedActionsGap` above is the whole separation and
/// `AppPadding.bottom` below it clears the home indicator.
///
/// Small on purpose: a screen rebuilds this on every keystroke to keep
/// [onPressed] honest, and rebuilding a button is cheap in a way rebuilding a
/// form is not.
class AppPinnedAction extends StatelessWidget {
  const AppPinnedAction({
    required this.label,
    required this.onPressed,
    this.variant = SDButtonVariant.primary,
    this.icon,
    this.isBusy = false,
    this.secondary,
    super.key,
  });

  final String label;

  /// The only thing a screen chooses here. The geometry is not negotiable —
  /// that is the whole reason this widget exists.
  final SDButtonVariant variant;

  final IconData? icon;

  /// Null disables the button — what a form with an unmet requirement passes.
  final VoidCallback? onPressed;

  final bool isBusy;

  /// A second action stacked **above** the main one, sharing this slot's one
  /// bottom inset — a destructive verb on the record the screen is about, or
  /// a quieter alternative to the primary the way Quick Add's is.
  ///
  /// - lowest is the primary, so the button under the resting thumb is always
  ///   the one the screen is for
  /// - a widget rather than a second set of label and variant props: a config
  ///   surface would outnumber the screens using it
  /// - **null when the action does not apply, never an empty widget**: the
  ///   gap below it belongs to this slot, so a `SizedBox.shrink()` here would
  ///   leave a hole above the primary
  final Widget? secondary;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppPadding.horizontal,
        AppPadding.pinnedActionsGap,
        AppPadding.horizontal,
        AppPadding.bottom(context),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ?secondary,
          // Drawn by the slot, not by the caller: two of the three screens with
          // a second action had no gap at all and their buttons touched
          // (`docs/rules/SCREENS.md`).
          if (secondary != null) SizedBox(height: AppPadding.stackedActionsGap),
          SDButton(
            label: label,
            icon: icon,
            busy: isBusy,
            variant: variant,
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }
}

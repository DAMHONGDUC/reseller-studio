import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../theme/app_theme_context.dart';

/// "Continue with Apple / Google": plain black or white, as both vendors ask, never the brand colour.
class AppVendorButton extends StatelessWidget {
  const AppVendorButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.leading,
    this.busy = false,
    super.key,
  }) : assert(
         icon == null || leading == null,
         'A vendor button carries one mark: a glyph or the artwork, never both.',
       );

  final String label;

  /// The vendor's mark from an icon font.
  final IconData? icon;

  /// The vendor's own artwork, for a mark that has to keep its colours.
  final Widget? leading;

  final bool busy;
  final VoidCallback? onPressed;

  /// Apple sizes its mark against the label, not against the button.
  static const double markRatio = 1.35;

  static double markSizeFor(double fontSize) => fontSize * markRatio;

  bool get _enabled => onPressed != null && !busy;

  @override
  Widget build(BuildContext context) {
    final Color background = context.isDark ? Colors.white : Colors.black;
    final Color foreground = context.isDark ? Colors.black : Colors.white;
    final TextStyle style = context.textTheme.labelLarge!.copyWith(
      color: foreground,
    );
    final double mark = markSizeFor(style.fontSize!);
    const StadiumBorder shape = StadiumBorder();

    return Semantics(
      button: true,
      enabled: _enabled,
      label: label,
      excludeSemantics: true,
      onTap: _enabled ? onPressed : null,
      child: Opacity(
        opacity: _enabled || busy ? 1 : SDTheme.disabledOpacity,
        child: Material(
          color: background,
          shape: shape,
          child: InkWell(
            onTap: _enabled ? onPressed : null,
            customBorder: shape,
            child: SizedBox(
              height: SDDimension.buttonHeight,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: SDSpacingConstant.w20,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    SizedBox.square(
                      dimension: mark,
                      child: busy
                          ? SDLoading(color: foreground)
                          : icon == null
                          ? leading
                          : FittedBox(child: SDIcon(icon!, color: foreground)),
                    ),
                    SizedBox(width: SDSpacingConstant.w12),
                    Flexible(
                      child: Text(
                        label,
                        style: style,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

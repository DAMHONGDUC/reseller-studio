import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../constants/app_icon_constant.dart';
import '../extensions/context_extensions.dart';
import '../theme/app_radius.dart';
import '../theme/app_theme_context.dart';
import 'app_field_label.dart';

/// A form row whose value is chosen from a sheet rather than typed.
///
/// Looks like `SDTextField` on purpose — a form where half the rows are
/// boxes and half are list tiles reads as two forms. It is not a text field,
/// though: there is nothing to type, so it takes a tap and shows what is
/// currently set.
///
/// [value] of null renders [placeholder] in `AppPalette.hint`,
/// fainter than any text meant to be read, which is how a seller tells "not
/// chosen" from "chosen and happens to be short".
class PickerField extends StatelessWidget {
  const PickerField({
    required this.label,
    required this.value,
    required this.onTap,
    this.placeholder,
    this.icon,
    this.isRequired = false,
    super.key,
  });

  final String label;
  final String? value;

  /// Null falls back to the shared "Not set" label. A parameter default
  /// cannot be a localized string — it is evaluated with no `BuildContext`.
  final String? placeholder;
  final IconData? icon;

  /// Draws the asterisk after [label] — the same marker `SDTextField` uses,
  /// through the same widget, so a form's typed rows and its picked rows
  /// cannot mark required differently.
  final bool isRequired;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool hasValue = value != null;
    final String empty = placeholder ?? context.l10n.actionNotSet;

    return Semantics(
      button: true,
      label: label,
      value: value ?? empty,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.inputAll,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AppFieldLabel(label: label, isRequired: isRequired),
            SizedBox(height: SDSpacingConstant.h6),
            Container(
              height: SDSpacingConstant.h48,
              padding: EdgeInsets.symmetric(horizontal: SDSpacingConstant.w16),
              decoration: BoxDecoration(
                color: context.palette.chip,
                borderRadius: AppRadius.inputAll,
              ),
              child: Row(
                children: <Widget>[
                  if (icon != null) ...<Widget>[
                    SDIcon(
                      icon!,
                      size: SDIconSize.small,
                      color: context.palette.muted,
                    ),
                    SizedBox(width: SDSpacingConstant.w8),
                  ],
                  Expanded(
                    child: Text(
                      value ?? empty,
                      overflow: TextOverflow.ellipsis,
                      style: hasValue
                          ? context.textTheme.bodyMedium!.copyWith(
                              color: context.palette.ink,
                            )
                          : context.textTheme.bodyMedium!.placeholder(context),
                    ),
                  ),
                  // The field's whole point is that it opens a picker, so
                  // its glyph is the end-glyph size rather than the small one
                  // the leading mark beside the text uses.
                  SDIcon(
                    AppIconConstant.expandMore,
                    color: context.palette.muted,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../../../../core/theme/app_tag_hue.dart';
import '../../../../core/theme/app_theme_context.dart';
import '../../../../core/widgets/app_colour_dot.dart';
import '../../../../core/widgets/app_field_label.dart';

/// The colour a marketplace is tagged with, as the whole palette laid out.
///
/// **Tags rather than a row that opens a sheet.** Eight values that are the
/// answer to one question, and the choices *are* the information here — a
/// picker would hide them behind two taps (`SDChoiceChip`).
///
/// Every tag spells its colour out. Colour is never the only signal, and a
/// grid of unlabelled swatches is exactly that.
class MarketplaceHueField extends StatelessWidget {
  const MarketplaceHueField({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.helperText,
    super.key,
  });

  final String label;
  final AppTagHue selected;
  final ValueChanged<AppTagHue> onSelected;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppFieldLabel(label: label),
        SizedBox(height: SDSpacingConstant.h6),
        Wrap(
          spacing: SDSpacingConstant.w8,
          runSpacing: SDSpacingConstant.h8,
          children: <Widget>[
            for (final AppTagHue hue in AppTagHue.values)
              SDChoiceChip(
                label: hue.label(context),
                selected: hue == selected,
                onTap: () => onSelected(hue),
                leading: AppColourDot(color: hue.of(context)),
              ),
          ],
        ),
        if (helperText != null) ...<Widget>[
          SizedBox(height: SDSpacingConstant.h6),
          Text(helperText!, style: context.textTheme.bodySmall!.faint(context)),
        ],
      ],
    );
  }
}

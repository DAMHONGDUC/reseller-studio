import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

/// The label over a field that is not typed in, drawn as [SDTextField] draws its own.
class AppFieldLabel extends StatelessWidget {
  const AppFieldLabel({
    required this.label,
    this.isRequired = false,
    super.key,
  });

  final String label;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    final SDTheme theme = context.sdTheme;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: SDSpacingConstant.w4),
      child: Text.rich(
        TextSpan(
          text: label,
          children: <InlineSpan>[
            if (isRequired)
              TextSpan(
                text: ' *',
                style: TextStyle(color: theme.danger),
              ),
          ],
        ),
        style: SDTextStyle.overline(theme),
      ),
    );
  }
}

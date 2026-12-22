import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

/// The colour a tag stands for. The label beside it carries the meaning, so a screen reader skips the dot.
class AppColourDot extends StatelessWidget {
  const AppColourDot({required this.color, super.key});

  final Color color;

  static double get diameter => SDSpacingConstant.r8;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

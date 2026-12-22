import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

/// Two stat cards that always share the taller card's height.
class AppStatTileRow extends StatelessWidget {
  const AppStatTileRow({required this.left, required this.right, super.key});

  final SDStatTile left;
  final SDStatTile right;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(child: left),
          SizedBox(width: SDSpacingConstant.w8),
          Expanded(child: right),
        ],
      ),
    );
  }
}

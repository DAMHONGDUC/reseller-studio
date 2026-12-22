import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../theme/app_padding.dart';
import '../theme/app_theme_context.dart';

/// One action in a bottom sheet: a glyph in a tile, a label, a tap target.
///
/// In `core/widgets/` because the item sheet and the member sheet had written
/// the same row twice, down to the same padding — and one of them had a corner
/// radius the other did not.
///
/// **The same shape as an `AppListRow`** — a tinted [SDRoundIcon] and a
/// semi-bold label — so a sheet of verbs reads like the lists on Home rather
/// than like a column of bare grey glyphs.
///
/// [isDestructive] tints the tile and the label, so the row that deletes
/// something is never told apart by colour alone at a glance: it is also the
/// last one in the sheet, by convention.
class AppSheetActionRow extends StatelessWidget {
  const AppSheetActionRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final bool isDestructive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color tint = isDestructive
        ? context.palette.danger
        : context.palette.primary;
    final Color labelColor = isDestructive
        ? context.palette.danger
        : context.palette.ink;

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        // The 44pt Apple asks for, whatever the label's line height.
        constraints: BoxConstraints(minHeight: SDSpacingConstant.h48),
        child: Padding(
          padding: AppPadding.row,
          child: Row(
            children: <Widget>[
              SDRoundIcon(icon, color: tint),
              SizedBox(width: SDSpacingConstant.w12),
              Expanded(
                child: Text(
                  label,
                  style: context.textTheme.bodyMedium!.semiBold.copyWith(
                    color: labelColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

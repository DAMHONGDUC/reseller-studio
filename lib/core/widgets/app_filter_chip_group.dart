import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../theme/app_theme_context.dart';

/// One choice inside an [AppFilterChipGroup].
///
/// [label] is a finished, localized string — the group does no formatting and
/// knows nothing about what it is filtering, the same contract
/// `PickerOption` has.
class AppFilterOption<T> {
  const AppFilterOption({required this.value, required this.label, this.count});

  final T value;
  final String label;

  /// How many rows choosing this would show, where the caller knows it.
  final int? count;

  /// The count reads as part of the name: "Listed 12".
  String get text => count == null ? label : '$label $count';
}

/// A titled block of filter chips inside a filter sheet.
///
/// **The chips wrap, they do not scroll sideways.** `AppFilterStrip` is the
/// horizontal one and belongs above a list, where a seller is choosing one
/// tab; a sheet is read top to bottom, and a category hidden off the right
/// edge of a group is a category nobody finds.
///
/// The group holds no selection logic on purpose: [selected] is whatever the
/// caller's criteria say, and [onSelected] decides whether a tap toggles one
/// of many or replaces one of three. A widget that assumed one of those would
/// be wrong for half the groups in either sheet.
class AppFilterChipGroup<T> extends StatelessWidget {
  const AppFilterChipGroup({
    required this.options,
    required this.selected,
    required this.onSelected,
    this.title,
    super.key,
  });

  /// Null in a sheet holding this group alone — the sheet's own title
  /// already names it.
  final String? title;
  final List<AppFilterOption<T>> options;

  /// The values currently chosen — one for a single-choice group, any number
  /// for a multi-select one.
  final Set<T> selected;

  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (title != null) ...<Widget>[
          Text(
            title!,
            style: context.textTheme.labelMedium!.semiBold.copyWith(
              color: context.palette.muted,
            ),
          ),
          SizedBox(height: SDSpacingConstant.h8),
        ],
        Wrap(
          spacing: SDSpacingConstant.w8,
          runSpacing: SDSpacingConstant.h8,
          children: <Widget>[
            for (final AppFilterOption<T> option in options)
              SDChoiceChip(
                label: option.text,
                selected: selected.contains(option.value),
                onTap: () => onSelected(option.value),
              ),
          ],
        ),
      ],
    );
  }
}

/// The rule between two groups of a filter sheet.
///
/// One widget so both sheets space it the same way. Between groups only —
/// never above the first or below the last (`docs/rules/SCREENS.md`).
class AppFilterGroupDivider extends StatelessWidget {
  const AppFilterGroupDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: SDSpacingConstant.h16),
      child: const SDDivider(),
    );
  }
}

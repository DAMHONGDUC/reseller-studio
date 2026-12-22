part of 'app_search_header.dart';

class _AppSearchHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _AppSearchHeaderDelegate({
    required this.topPadding,
    required this.title,
    required this.controller,
    required this.hint,
    required this.clearLabel,
    required this.onChanged,
    required this.actions,
  });

  final double topPadding;
  final String title;
  final TextEditingController controller;
  final String hint;
  final String clearLabel;
  final ValueChanged<String>? onChanged;
  final List<AppSearchHeaderAction> actions;

  static double get _field => SDDimension.touchTarget;

  /// The same row [SDHeaderBar] draws, so the title does not move between tabs.
  static double get _barTop => SDSpacingConstant.h12;
  static double get _barHeight => AppHeader.height - _barTop;

  @override
  double get maxExtent => minExtent + SDSpacingConstant.h8 + _field;

  @override
  double get minExtent => topPadding + AppHeader.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final double height = math.max(minExtent, maxExtent - shrinkOffset);
    final double t = ((maxExtent - height) / (maxExtent - minExtent)).clamp(
      0.0,
      1.0,
    );
    final bool isPanelClosed =
        !(SDNavPanelScope.of(context)?.isExpanded ?? true);
    final double start = isPanelClosed
        ? SDSpacingConstant.w16 + _field + SDSpacingConstant.w8
        : AppPadding.horizontal;
    final double end = actions.isEmpty
        ? AppPadding.horizontal
        : SDSpacingConstant.w16 +
              actions.length * _field +
              SDSpacingConstant.w8;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.palette.background,
        border: Border(
          bottom: BorderSide(
            color: context.palette.line.withValues(alpha: t),
            width: SDDimension.hairline,
          ),
        ),
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints box) {
          return Stack(
            children: <Widget>[
              _bar(
                left: start,
                right: end,
                child: _HeaderTitle(title: title, t: t),
              ),
              if (isPanelClosed)
                Positioned(
                  top: topPadding + _barTop,
                  left: SDSpacingConstant.w16,
                  height: _barHeight,
                  child: const Center(child: SDNavPanelToggle()),
                ),
              Positioned(
                top: topPadding + _barTop,
                right: SDSpacingConstant.w16,
                height: _barHeight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    for (final AppSearchHeaderAction action in actions)
                      SDRoundButton(
                        icon: action.icon,
                        label: action.label,
                        onTap: action.onTap,
                        iconColor: action.isActive
                            ? context.palette.primary
                            : null,
                      ),
                  ],
                ),
              ),
              Positioned.fromRect(
                rect: Rect.lerp(
                  Rect.fromLTWH(
                    AppPadding.horizontal,
                    minExtent + SDSpacingConstant.h8,
                    box.maxWidth - AppPadding.horizontal * 2,
                    _field,
                  ),
                  Rect.fromLTWH(
                    start,
                    topPadding + _barTop + (_barHeight - _field) / 2,
                    box.maxWidth - start - end,
                    _field,
                  ),
                  t,
                )!,
                child: SDSearchField(
                  controller: controller,
                  hint: hint,
                  clearLabel: clearLabel,
                  onChanged: onChanged,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _bar({
    required double left,
    required double right,
    required Widget child,
  }) {
    return Positioned(
      top: topPadding + _barTop,
      left: left,
      right: right,
      height: _barHeight,
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _AppSearchHeaderDelegate oldDelegate) =>
      oldDelegate.topPadding != topPadding ||
      oldDelegate.title != title ||
      oldDelegate.controller != controller ||
      oldDelegate.hint != hint ||
      oldDelegate.clearLabel != clearLabel ||
      !listEquals(oldDelegate.actions, actions);
}

/// Gone by the time the field reaches its place, so the two are never read on top of each other.
class _HeaderTitle extends StatelessWidget {
  const _HeaderTitle({required this.title, required this.t});

  final String title;

  /// 0 with the field under the bar, 1 with it docked.
  final double t;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: (1 - t * 2).clamp(0.0, 1.0),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            title,
            style: context.textTheme.titleLarge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}

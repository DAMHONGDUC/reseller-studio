import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../theme/app_padding.dart';

/// The phone's tabs: the kit's floating bar over the body, with two habits of this app.
///
/// The bar follows the list, away on the way down and back on the way up, and a sideways swipe
/// on the page opens the next tab. A tab change always brings the bar back.
class AppBottomNavigation extends StatefulWidget {
  const AppBottomNavigation({
    required this.body,
    required this.tabs,
    required this.selected,
    required this.onSelect,
    super.key,
  });

  final Widget body;
  final List<SDGlassTab> tabs;
  final int selected;
  final ValueChanged<int> onSelect;

  /// How far a sideways drag goes before it counts as a tab change.
  static double get swipeDistance => SDSpacingConstant.w48;

  @visibleForTesting
  static const Key swipeSurfaceKey = Key('app-bottom-navigation-swipe-surface');

  @override
  State<AppBottomNavigation> createState() => _AppBottomNavigationState();
}

class _AppBottomNavigationState extends State<AppBottomNavigation>
    with SingleTickerProviderStateMixin {
  double _dragDistance = 0;

  /// 0 with the bar up, 1 with it below the window.
  late final AnimationController _hidden = AnimationController(vsync: this);

  double _lastDelta = 0;

  @override
  void didUpdateWidget(AppBottomNavigation oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.selected != widget.selected) _settle(0);
  }

  @override
  void dispose() {
    _hidden.dispose();
    super.dispose();
  }

  void _settle(double target) {
    if (_hidden.value == target && !_hidden.isAnimating) return;

    final SchedulerBinding binding = SchedulerBinding.instance;

    // A metrics change arrives during layout, where starting an animation is not allowed.
    if (binding.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      binding.addPostFrameCallback((_) {
        if (mounted) _settle(target);
      });

      return;
    }

    _hidden.animateTo(
      target,
      duration: SDMotion.of(context, SDMotion.base),
      curve: SDMotion.enter,
    );
  }

  static bool _isMainList(ScrollMetrics metrics, int depth) =>
      depth == 0 && metrics.axis == Axis.vertical;

  bool _onScroll(ScrollNotification notification) {
    final ScrollMetrics metrics = notification.metrics;

    if (!_isMainList(metrics, notification.depth)) return false;

    if (notification is ScrollUpdateNotification) {
      _follow(metrics, notification.scrollDelta ?? 0);
    } else if (notification is ScrollEndNotification) {
      // The direction decides, never the nearer end: a short scroll up must bring the bar back.
      _settle(metrics.extentBefore <= 0 || _lastDelta < 0 ? 0 : 1);
    }

    return false;
  }

  void _follow(ScrollMetrics metrics, double delta) {
    final double before = metrics.pixels - delta;
    final bool fits = metrics.maxScrollExtent <= metrics.minScrollExtent;
    final bool pastEnd =
        metrics.pixels > metrics.maxScrollExtent ||
        before > metrics.maxScrollExtent;
    final bool pastStart =
        metrics.pixels < metrics.minScrollExtent ||
        before < metrics.minScrollExtent;

    // The bounce coming back at either end is not a scroll.
    if (fits ||
        delta == 0 ||
        (pastEnd && delta < 0) ||
        (pastStart && delta > 0)) {
      return;
    }

    _lastDelta = delta;
    _hidden.stop();
    _hidden.value =
        (_hidden.value + delta / AppPadding.floatingBarInset(context)).clamp(
          0.0,
          1.0,
        );
  }

  /// A filter can leave a list too short to scroll, with no way to bring the bar back.
  bool _onMetrics(ScrollMetricsNotification notification) {
    final ScrollMetrics metrics = notification.metrics;

    if (_isMainList(metrics, notification.depth) &&
        metrics.maxScrollExtent <= metrics.minScrollExtent) {
      _settle(0);
    }

    return false;
  }

  void _finishSwipe(DragEndDetails _) {
    final double distance = _dragDistance;
    _dragDistance = 0;

    if (distance.abs() < AppBottomNavigation.swipeDistance) return;

    final int next = widget.selected + (distance < 0 ? 1 : -1);

    if (next >= 0 && next < widget.tabs.length) widget.onSelect(next);
  }

  @override
  Widget build(BuildContext context) {
    return SDScaffold(
      extendBody: true,
      body: NotificationListener<ScrollMetricsNotification>(
        onNotification: _onMetrics,
        child: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: GestureDetector(
            key: AppBottomNavigation.swipeSurfaceKey,
            behavior: HitTestBehavior.translucent,
            excludeFromSemantics: true,
            onHorizontalDragStart: (_) => _dragDistance = 0,
            onHorizontalDragUpdate: (DragUpdateDetails drag) =>
                _dragDistance += drag.primaryDelta ?? 0,
            onHorizontalDragCancel: () => _dragDistance = 0,
            onHorizontalDragEnd: _finishSwipe,
            child: widget.body,
          ),
        ),
      ),
      bottom: AnimatedBuilder(
        animation: _hidden,
        builder: (BuildContext _, Widget? bar) {
          return FractionalTranslation(
            translation: Offset(0, _hidden.value),
            child: bar,
          );
        },
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: SDSpacingConstant.w16),
            child: SDGlassTabBar(
              tabs: widget.tabs,
              selected: widget.selected,
              onSelect: widget.onSelect,
            ),
          ),
        ),
      ),
    );
  }
}

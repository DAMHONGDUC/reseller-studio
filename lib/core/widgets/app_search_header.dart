import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import '../theme/app_padding.dart';
import '../theme/app_theme_context.dart';
import 'app_header.dart';

part 'app_search_header_delegate.dart';

/// A button at the end of an [AppSearchHeader].
class AppSearchHeaderAction {
  const AppSearchHeaderAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// In the accent while what it opens is applied to the list.
  final bool isActive;
}

/// A tab screen's title with its search under it. Scrolling docks the field into the bar, in the title's place.
class AppSearchHeader extends StatelessWidget {
  const AppSearchHeader({
    required this.title,
    required this.controller,
    required this.hint,
    required this.clearLabel,
    this.onChanged,
    this.actions = const <AppSearchHeaderAction>[],
    super.key,
  });

  final String title;
  final TextEditingController controller;
  final String hint;
  final String clearLabel;
  final ValueChanged<String>? onChanged;
  final List<AppSearchHeaderAction> actions;

  @override
  Widget build(BuildContext context) {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _AppSearchHeaderDelegate(
        topPadding: AppPadding.statusBarInset(context),
        title: title,
        controller: controller,
        hint: hint,
        clearLabel: clearLabel,
        onChanged: onChanged,
        actions: actions,
      ),
    );
  }
}

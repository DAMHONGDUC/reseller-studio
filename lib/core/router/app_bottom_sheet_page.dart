import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme_context.dart';
import '../widgets/app_sheet.dart';

/// A declarative route that keeps bottom sheets addressable by GoRouter.
class AppBottomSheetPage<T> extends Page<T> {
  const AppBottomSheetPage({required this.builder, super.key, super.name});

  final WidgetBuilder builder;

  @override
  Route<T> createRoute(BuildContext context) => ModalBottomSheetRoute<T>(
    settings: this,
    builder: builder,
    isScrollControlled: true,
    useSafeArea: false,
    backgroundColor: context.palette.surface,
    elevation: 0,
    clipBehavior: Clip.antiAlias,
    constraints: const BoxConstraints(maxWidth: double.infinity),
    shape: AppSheet.shape,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    modalBarrierColor: AppColors.barrier,
  );
}

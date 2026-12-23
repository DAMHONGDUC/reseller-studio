import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

/// One answer of an [AppDialog].
class AppDialogAction {
  const AppDialogAction({
    required this.label,
    required this.onPressed,
    this.isPrimary = false,
    this.isDestructive = false,
  });

  final String label;

  /// Runs after the dialog has closed, so what it raises is never covered by it.
  final VoidCallback onPressed;

  final bool isPrimary;
  final bool isDestructive;
}

/// A question the seller answers with one of [actions]; every answer closes it first.
class AppDialog extends StatelessWidget {
  const AppDialog({
    required this.title,
    required this.actions,
    this.message,
    this.icon,
    super.key,
  });

  final String title;
  final String? message;
  final IconData? icon;
  final List<AppDialogAction> actions;

  static Future<void> show(BuildContext context, AppDialog dialog) =>
      showSDDialog<void>(context, dialog: dialog);

  @override
  Widget build(BuildContext context) {
    return SDDialog(
      title: title,
      body: message,
      icon: icon,
      actions: <Widget>[
        for (final AppDialogAction action in actions)
          SDButton(
            label: action.label,
            variant: action.isDestructive
                ? SDButtonVariant.danger
                : action.isPrimary
                ? SDButtonVariant.primary
                : SDButtonVariant.secondary,
            onPressed: () {
              Navigator.of(context).pop();
              action.onPressed();
            },
          ),
      ],
    );
  }
}

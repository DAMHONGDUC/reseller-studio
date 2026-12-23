part of 'item_form_screen.dart';

/// A titled group of fields inside one card.
///
/// Grouping rather than one flat column: the form asks about five different
/// subjects, and a seller filling in only the pricing should be able to find
/// where it starts and stops.
class _FormSection extends StatelessWidget {
  const _FormSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: context.textTheme.titleSmall!.semiBold.copyWith(
            color: context.palette.ink,
          ),
        ),
        SizedBox(height: SDSpacingConstant.h8),
        SDCard(
          padding: AppPadding.card,
          child: Column(
            children: <Widget>[
              for (int i = 0; i < children.length; i++) ...<Widget>[
                children[i],
                if (i != children.length - 1)
                  SizedBox(height: SDSpacingConstant.h16),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// The item's state, editable.
///
/// **The same field the detail screen draws** — `ItemStatusField` holds the
/// tags and the rule; this is the form's wiring to it, so the two screens
/// cannot answer one question two ways.
class _StatusField extends ConsumerWidget {
  const _StatusField({required this.state});

  final ItemFormState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ItemStatusField(
      selected: state.status,
      onSelected: (ItemStatus status) =>
          ref.read(itemFormControllerProvider.notifier).selectStatus(status),
    );
  }
}

/// The switch between the two fields every item needs and everything else.
class _MoreDetailsToggle extends StatelessWidget {
  const _MoreDetailsToggle({required this.open, required this.onToggle});

  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: SDSpacingConstant.h8),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: SDButton(
          label: open
              ? context.l10n.itemFormFewerDetails
              : context.l10n.itemFormMoreDetails,
          icon: open ? AppIconConstant.expandLess : AppIconConstant.expandMore,
          variant: SDButtonVariant.secondary,
          size: SDButtonSize.small,
          onPressed: onToggle,
        ),
      ),
    );
  }
}

part of 'expenses_screen.dart';

/// The monthly costs that are owed, each one tap from being recorded.
///
/// **It proposes; nothing posts on its own** — `docs/rules/DECISIONS.md` § A
/// recurring expense is proposed, never posted on its own. Storage rent
/// cancelled in March that keeps posting in April is a wrong figure nobody
/// finds until it is on a tax return.
///
/// Absent entirely when nothing is due, rather than an empty card saying so:
/// a section that is usually empty trains a seller to scroll past it.
class _DueRecurring extends ConsumerWidget {
  const _DueRecurring();

  Future<void> _record(
    BuildContext context,
    WidgetRef ref,
    RecurringExpense series,
  ) async {
    try {
      await ref.read(expenseControllerProvider.notifier).recordNext(series);

      if (!context.mounted) return;

      SDNotice(message: context.l10n.expensesRecurringRecorded).show(context);
    } catch (error) {
      // Already logged by the controller.
      if (!context.mounted) return;

      SDNotice(
        message: FailurePresenter.message(context, error),
        kind: SDNoticeKind.error,
      ).show(context);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<RecurringExpense> due = ref.watch(dueRecurringExpensesProvider);
    final bool isBusy = ref.watch(expenseControllerProvider);

    if (due.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(height: AppPadding.sectionGap),
        AppSection.rows(
          title: context.l10n.expensesRecurringDue,
          subtitle: context.l10n.expensesRecurringDueNote,
          first: true,
          children: due.map((RecurringExpense series) {
            return AppListRow(
              title: ExpenseCategoryLabel.of(series.latest.category),
              subtitle: <String>[
                context.l10n.expensesRecurringDueOn(
                  DateTimeUtils.mediumDate(
                    series.due,
                    locale: context.localeTag,
                  ),
                ),
                if (series.latest.vendor != null) series.latest.vendor!,
              ].join(' · '),
              icon: AppIconConstant.autorenew,
              showChevron: false,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    context.money(series.latest.amount),
                    style: context.textTheme.bodyMedium!.tabular.copyWith(
                      color: context.palette.ink,
                    ),
                  ),
                  SizedBox(width: SDSpacingConstant.w8),
                  SDButton(
                    label: context.l10n.expensesRecurringRecord,
                    variant: SDButtonVariant.secondary,
                    size: SDButtonSize.small,
                    onPressed: isBusy
                        ? null
                        : () => _record(context, ref, series),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

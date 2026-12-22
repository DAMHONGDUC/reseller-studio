part of 'analytics_screen.dart';

class _StatementRow extends StatelessWidget {
  const _StatementRow({
    required this.label,
    required this.value,
    this.isDeduction = false,
    this.isTotal = false,
  });

  final String label;
  final String value;
  final bool isDeduction;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: SDSpacingConstant.h4),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              isDeduction ? '− $label' : label,
              style: isTotal
                  ? context.textTheme.bodyMedium!.semiBold.copyWith(
                      color: context.palette.ink,
                    )
                  : context.textTheme.bodyMedium!.muted(context),
            ),
          ),
          Text(
            value,
            style: context.textTheme.bodyMedium!.tabular.copyWith(
              color: isTotal ? context.palette.ink : context.palette.muted,
              fontWeight: isTotal ? FontWeight.w600 : null,
            ),
          ),
        ],
      ),
    );
  }
}

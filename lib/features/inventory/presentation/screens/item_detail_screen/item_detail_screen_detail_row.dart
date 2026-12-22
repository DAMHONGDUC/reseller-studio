part of 'item_detail_screen.dart';

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: SDSpacingConstant.h4),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: context.textTheme.bodyMedium!.muted(context),
            ),
          ),
          Text(
            value,
            style: context.textTheme.bodyMedium!.semiBold.tabular.copyWith(
              color: context.palette.ink,
            ),
          ),
        ],
      ),
    );
  }
}

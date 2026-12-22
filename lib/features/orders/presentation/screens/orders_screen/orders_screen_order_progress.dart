part of 'orders_screen.dart';

/// `Sold → Shipped → Paid out`, as three dots joined by two bars.
///
/// **A track rather than a status word** — a status says where the order is;
/// the track also says what is left, which is the question a seller scanning
/// the list is asking. Drawn in ink: reached stages filled, the next one
/// ringed, and in danger only when it is late.
class _OrderProgressTrack extends StatelessWidget {
  const _OrderProgressTrack({
    required this.reached,
    required this.next,
    required this.isOverdue,
  });

  final Set<OrderStage> reached;
  final OrderStage? next;
  final bool isOverdue;

  @override
  Widget build(BuildContext context) {
    final Color done = context.palette.ink;
    final Color pending = context.palette.line;
    final Color upcoming = isOverdue
        ? context.palette.danger
        : context.palette.ink;

    return Semantics(
      label: OrderStage.values
          .where(reached.contains)
          .map((OrderStage stage) => stage.label(context))
          .join(', '),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              for (final OrderStage stage in OrderStage.values) ...<Widget>[
                if (stage != OrderStage.values.first)
                  Expanded(
                    child: Container(
                      height: SDSpacingConstant.h2,
                      color: reached.contains(stage) ? done : pending,
                    ),
                  ),
                _StageDot(
                  fill: reached.contains(stage) ? done : null,
                  ring: stage == next ? upcoming : pending,
                ),
              ],
            ],
          ),
          SizedBox(height: SDSpacingConstant.h4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              for (final OrderStage stage in OrderStage.values)
                Text(
                  stage.label(context),
                  style: stage == next
                      ? context.textTheme.bodySmall!.semiBold.copyWith(
                          color: upcoming,
                        )
                      : context.textTheme.bodySmall!.faint(context),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One stage: filled when reached, an empty ring otherwise.
class _StageDot extends StatelessWidget {
  const _StageDot({required this.fill, required this.ring});

  final Color? fill;
  final Color ring;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: SDSpacingConstant.w12,
      height: SDSpacingConstant.w12,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fill ?? context.palette.surface,
        border: fill == null
            ? Border.all(color: ring, width: SDSpacingConstant.w2)
            : null,
      ),
    );
  }
}

part of 'analytics_screen.dart';

/// Revenue and profit, a pair of bars per day, week or month.
///
/// **A bucket with an unknown profit draws revenue alone** — a profit bar
/// summed over half the sales would look like the whole of them (hard
/// rule 5). The caption says the bars are before overheads, so they are not
/// read as pieces of the net profit above.
class _ProfitTrend extends ConsumerWidget {
  const _ProfitTrend();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<TrendBucket> buckets = ref.watch(profitTrendProvider);
    final TrendGrain grain = AnalyticsPeriodWindow.grainOf(
      ref.watch(analyticsPeriodProvider),
      custom: ref.watch(analyticsCustomRangeProvider),
    );

    return AppSection(
      title: context.l10n.analyticsTrend,
      subtitle: context.l10n.analyticsTrendCaption,
      child: buckets.isEmpty
          ? SDEmptyState(
              icon: AppIconConstant.barChart,
              title: context.l10n.analyticsTrendEmpty,
              kind: SDEmptyKind.section,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _TrendChart(buckets: buckets, grain: grain),
                SizedBox(height: SDSpacingConstant.h12),
                const _TrendLegend(),
              ],
            ),
    );
  }
}

/// The bars themselves, drawn by `fl_chart`.
///
/// **They grow in from the axis the first time they are drawn, and move to
/// a new period rather than jumping** (`docs/plans/UI_POLISH_PLAN.md`) — the
/// chart's own tween, on `SDMotion` timing, and none under reduced motion.
class _TrendChart extends StatefulWidget {
  const _TrendChart({required this.buckets, required this.grain});

  /// Revenue is the brand colour washed out, profit the brand colour itself:
  /// one hue reads as one subject, and the wash holds up on a dark page where
  /// the tonal container colour all but disappeared.
  static Color revenueColor(BuildContext context) =>
      context.palette.primary.withValues(alpha: 0.32);

  /// The chart's own height — what it is, not configuration about it.
  static double get height => SDSpacingConstant.h160;

  final List<TrendBucket> buckets;
  final TrendGrain grain;

  @override
  State<_TrendChart> createState() => _TrendChartState();
}

class _TrendChartState extends State<_TrendChart> {
  /// False for the first frame, so the bars have a zero to grow from.
  bool _drawn = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      if (mounted) setState(() => _drawn = true);
    });
  }

  /// The axis label for a bucket: a weekday, a date or a month.
  static String _label(DateTime start, TrendGrain grain, String locale) =>
      switch (grain) {
        TrendGrain.day => DateTimeUtils.weekdayShort(start, locale: locale),
        TrendGrain.week => DateTimeUtils.shortDate(start, locale: locale),
        TrendGrain.month => DateTimeUtils.monthShort(start, locale: locale),
      };

  @override
  Widget build(BuildContext context) {
    final List<TrendBucket> buckets = widget.buckets;
    final TrendGrain grain = widget.grain;
    final double grow = _drawn ? 1 : 0;
    final Color revenue = _TrendChart.revenueColor(context);
    final Color profit = context.palette.primary;
    final Color loss = context.palette.loss;
    final String locale = context.localeTag;
    final double barWidth = SDSpacingConstant.w8;
    final double lowest = buckets
        .map((TrendBucket b) => b.profit?.major ?? 0)
        .fold(0, (double low, double v) => v < low ? v : low);

    return Semantics(
      label: context.l10n.analyticsTrendSemantics,
      excludeSemantics: true,
      child: SizedBox(
        height: _TrendChart.height,
        child: BarChart(
          duration: SDMotion.of(context, SDMotion.slow),
          curve: SDMotion.enter,
          BarChartData(
            minY: lowest * grow,
            barTouchData: const BarTouchData(enabled: false),
            borderData: FlBorderData(show: false),
            gridData: FlGridData(
              drawVerticalLine: false,
              getDrawingHorizontalLine: (double value) => FlLine(
                color: context.palette.chartGrid,
                strokeWidth: SDSpacingConstant.w2 / 2,
              ),
            ),
            titlesData: FlTitlesData(
              leftTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              topTitles: const AxisTitles(),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: SDSpacingConstant.h24,
                  getTitlesWidget: (double value, TitleMeta meta) {
                    return SideTitleWidget(
                      meta: meta,
                      child: Text(
                        _label(buckets[value.toInt()].start, grain, locale),
                        style: context.textTheme.labelSmall!.faint(context),
                      ),
                    );
                  },
                ),
              ),
            ),
            barGroups: <BarChartGroupData>[
              for (int i = 0; i < buckets.length; i++)
                BarChartGroupData(
                  x: i,
                  barsSpace: SDSpacingConstant.w2,
                  barRods: <BarChartRodData>[
                    BarChartRodData(
                      toY: buckets[i].revenue.major * grow,
                      color: revenue,
                      width: barWidth,
                      borderRadius: AppRadius.chipAll,
                    ),
                    BarChartRodData(
                      toY: (buckets[i].profit?.major ?? 0) * grow,
                      color: (buckets[i].profit?.isNegative ?? false)
                          ? loss
                          : profit,
                      width: barWidth,
                      borderRadius: AppRadius.chipAll,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Which bar is which — a swatch is never the only way to tell.
class _TrendLegend extends StatelessWidget {
  const _TrendLegend();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: SDSpacingConstant.w16,
      runSpacing: SDSpacingConstant.h4,
      children: <Widget>[
        _LegendKey(
          color: _TrendChart.revenueColor(context),
          label: context.l10n.commonRevenue,
        ),
        _LegendKey(
          color: context.palette.primary,
          label: context.l10n.itemProfit,
        ),
      ],
    );
  }
}

class _LegendKey extends StatelessWidget {
  const _LegendKey({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: SDSpacingConstant.w12,
          height: SDSpacingConstant.w12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: AppRadius.chipAll,
          ),
        ),
        SizedBox(width: SDSpacingConstant.w6),
        Text(label, style: context.textTheme.bodySmall!.muted(context)),
      ],
    );
  }
}
